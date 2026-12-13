{$N+,E+}
unit Manual;

{ Part 2 runs the program backwards. Starting from the item number, each step
  turns the set of possible values into the set of values that lead there.
  That set is a sorted list of ranges, and for the real input it grows to
  122880 of them. At 16 bytes each that is about 2 MB, and DOS hands a
  program 640 KB at best. So the ranges live in files, and every step
  streams one file into the next, the way people sorted tapes in 1975. }

interface

uses Puzzle;

procedure Locate(Listing: PListing; Target: Comp;
  var Locations: Comp; var Ranges: LongInt);

implementation

const
  BufSize = 256; { ranges per disk read, 4 KB }

type
  TRange = record
    Lo, Hi: Comp;
  end;
  TBuffer = array[1..BufSize] of TRange;

  { An untyped "file" reads raw records with BlockRead. One record per read
    would mean one DOS call per range, so readers fetch whole blocks. }
  TReader = record
    F: file;
    Buf: TBuffer;
    Count, Next: Integer;
    Size, Pos: LongInt; { Pos counts records already read, from whichever end }
    Backward: Boolean;
  end;

  { The writer keeps the last range back so that touching neighbours can
    still be glued onto it. }
  TWriter = record
    F: file;
    Buf: TBuffer;
    Count: Integer;
    Pending: TRange;
    HasPending: Boolean;
  end;

  { For a guarded step, a value can get through two ways. Either the guard
    held and the step ran, or the guard failed and the value passed through
    unchanged. Each way gets its own stream over the same file. }
  TPart = (Executed, Skipped);
  TStream = record
    Reader: TReader;
    Part: TPart;
    Head: TRange;
    Alive: Boolean;
  end;

{ Three 4 KB buffers would eat most of the 16 KB stack, so they are globals. }
var
  Ran, Passed: TStream;
  Output: TWriter;

procedure OpenReader(var R: TReader; Name: string; Backward: Boolean);
begin
  Assign(R.F, Name);
  { The second argument sets the record size. Without it DOS counts in
    128 byte blocks, a leftover from CP/M. }
  Reset(R.F, SizeOf(TRange));
  R.Size := FileSize(R.F);
  R.Pos := 0;
  R.Backward := Backward;
  R.Count := 0;
  R.Next := 1;
end;

function Take(var R: TReader; var Range: TRange): Boolean;
var
  Left: LongInt;
  N: Integer;
begin
  Take := False;
  if R.Next > R.Count then
  begin
    Left := R.Size - R.Pos;
    if Left = 0 then Exit;
    if Left > BufSize then N := BufSize else N := Left;
    { Reading backwards means jumping to the block in front of the last one. }
    if R.Backward then Seek(R.F, R.Size - R.Pos - N) else Seek(R.F, R.Pos);
    BlockRead(R.F, R.Buf, N);
    R.Pos := R.Pos + N;
    R.Count := N;
    R.Next := 1;
  end;
  if R.Backward then Range := R.Buf[R.Count - R.Next + 1] else Range := R.Buf[R.Next];
  Inc(R.Next);
  Take := True;
end;

procedure OpenWriter(var W: TWriter; Name: string);
begin
  Assign(W.F, Name);
  Rewrite(W.F, SizeOf(TRange));
  W.Count := 0;
  W.HasPending := False;
end;

procedure Flush(var W: TWriter);
begin
  if W.Count > 0 then BlockWrite(W.F, W.Buf, W.Count);
  W.Count := 0;
end;

procedure Emit(var W: TWriter; Range: TRange);
begin
  Inc(W.Count);
  W.Buf[W.Count] := Range;
  if W.Count = BufSize then Flush(W);
end;

{ Ranges arrive sorted by Lo. One that touches or overlaps the pending range
  is merged into it, anything else pushes the pending one out. }
procedure Put(var W: TWriter; Range: TRange);
begin
  if W.HasPending and (Range.Lo <= W.Pending.Hi + 1) then
  begin
    if Range.Hi > W.Pending.Hi then W.Pending.Hi := Range.Hi;
  end
  else
  begin
    if W.HasPending then Emit(W, W.Pending);
    W.Pending := Range;
    W.HasPending := True;
  end;
end;

procedure CloseWriter(var W: TWriter);
begin
  if W.HasPending then Emit(W, W.Pending);
  Flush(W);
  Close(W.F);
end;

{ Moves the stream to its next non-empty range. The guard is always a half
  line, so clipping keeps the ranges sorted. }
procedure Advance(var S: TStream; var Step: TStep);
var
  R: TRange;
begin
  S.Alive := False;
  while Take(S.Reader, R) do
  begin
    if S.Part = Executed then
    begin
      { Undo the step: acc + X came from value - X, and X - acc from X - value.
        The second one mirrors the range, hence Hi and Lo swap. }
      case Step.Kind of
        Add:
          begin
            S.Head.Lo := R.Lo - Step.X;
            S.Head.Hi := R.Hi - Step.X;
          end;
        Subtract:
          begin
            S.Head.Lo := Step.X - R.Hi;
            S.Head.Hi := Step.X - R.Lo;
          end;
      end;
      case Step.Guard of
        '<': if S.Head.Hi > Step.Y - 1 then S.Head.Hi := Step.Y - 1;
        '>': if S.Head.Lo < Step.Y + 1 then S.Head.Lo := Step.Y + 1;
      end;
    end
    else
    begin
      S.Head := R;
      case Step.Guard of
        '<': if S.Head.Lo < Step.Y then S.Head.Lo := Step.Y;
        '>': if S.Head.Hi > Step.Y then S.Head.Hi := Step.Y;
      end;
    end;
    if S.Head.Lo <= S.Head.Hi then
    begin
      S.Alive := True;
      Exit;
    end;
  end;
end;

procedure StartStream(var S: TStream; Part: TPart; Name: string;
  Backward: Boolean; var Step: TStep);
begin
  S.Part := Part;
  OpenReader(S.Reader, Name, Backward);
  Advance(S, Step);
end;

procedure StepBack(var Step: TStep; Source, Target: string);
begin
  { A mirrored range list comes out in reverse, so that reader runs backwards. }
  StartStream(Ran, Executed, Source, Step.Kind = Subtract, Step);
  if Step.Guard <> ' ' then
    StartStream(Passed, Skipped, Source, False, Step)
  else
    Passed.Alive := False;
  OpenWriter(Output, Target);
  { Both streams are sorted and can't overlap (one is inside the guard, the
    other outside), so merging them is a zip by Lo. Booleans short circuit
    in TP, which keeps Passed.Head out of it once Passed is done. }
  while Ran.Alive or Passed.Alive do
    if Ran.Alive and (not Passed.Alive or (Ran.Head.Lo < Passed.Head.Lo)) then
    begin
      Put(Output, Ran.Head);
      Advance(Ran, Step);
    end
    else
    begin
      Put(Output, Passed.Head);
      Advance(Passed, Step);
    end;
  CloseWriter(Output);
  Close(Ran.Reader.F);
  if Step.Guard <> ' ' then Close(Passed.Reader.F);
end;

{ Every step moves a range by at most |X|, so no endpoint can get further
  from the target than the sum of all of them. Below 2^52 that stays exact
  on the double precision FPU (see Exact in Puzzle). }
procedure CheckReach(Listing: PListing; Target: Comp);
var
  Reach: Comp;
  I: Integer;
begin
  Reach := Abs(Target);
  for I := 1 to Listing^.Count do Reach := Reach + Abs(Listing^.Steps[I].X);
  if Reach >= 4503599627370496.0 then
  begin
    Writeln('Ranges could outgrow the FPU: ', Reach:0:0);
    Halt(1);
  end;
end;

procedure Locate(Listing: PListing; Target: Comp;
  var Locations: Comp; var Ranges: LongInt);
const
  { Two files take turns: each step reads one and writes the other. }
  Names: array[0..1] of string[12] = ('RANGES0.TMP', 'RANGES1.TMP');
var
  Start, Range: TRange;
  Current, I: Integer;
  F: file;
begin
  CheckReach(Listing, Target);
  Start.Lo := Target;
  Start.Hi := Target;
  OpenWriter(Output, Names[0]);
  Put(Output, Start);
  CloseWriter(Output);
  Current := 0;
  for I := Listing^.Count downto 1 do
  begin
    StepBack(Listing^.Steps[I], Names[Current], Names[1 - Current]);
    Current := 1 - Current;
  end;

  Locations := 0;
  Ranges := 0;
  OpenReader(Ran.Reader, Names[Current], False);
  while Take(Ran.Reader, Range) do
  begin
    Locations := Locations + (Range.Hi - Range.Lo + 1);
    Inc(Ranges);
  end;
  Close(Ran.Reader.F);
  for I := 0 to 1 do
  begin
    Assign(F, Names[I]);
    Erase(F);
  end;
end;

end.
