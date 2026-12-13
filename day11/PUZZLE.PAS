{$N+,E+}
{ That first line is a compiler switch dressed up as a comment. N+ allows the
  floating point types, E+ emulates the maths coprocessor on machines that
  didn't pay extra for one. Every file using Comp needs it. }
unit Puzzle;

{ A unit is Pascal's module. The interface part is what other files get to
  see; everything below "implementation" stays private. }
interface

const
  MaxSteps = 3000;

type
  { An enum. Borland convention: types start with T, pointers with P. }
  TKind = (Add, Subtract);

  { The input needs 47 bits. LongInt stops at 31, and Comp is the only 64-bit
    integer around. It lives in the FPU, so it counts as floating point. }
  TStep = record
    Kind: TKind;
    X: Comp;
    Guard: Char; { ' ' runs always, otherwise '<' or '>' }
    Y: Comp;
  end;

  { DOS memory comes in 64 KB segments, and no variable may be bigger than
    one. 3000 steps of 18 bytes squeeze in. The listing goes on the heap
    because all globals of a program share one segment too. }
  PListing = ^TListing;
  TListing = record
    Count: Integer; { Integer is 16 bits, so this tops out at 32767 }
    Steps: array[1..MaxSteps] of TStep;
  end;

procedure ParseStep(Line: string; var Step: TStep);
function Exact(Step: TStep): Boolean;
function Apply(Step: TStep; Acc: Comp): Comp;
function Load(FileName: string): PListing;
function Run(Listing: PListing; Acc: Comp): Comp;

implementation

{ "var" passes by reference. Without it Pascal copies the argument, and a
  string is always 256 bytes: a length byte plus room for 255 characters.
  Indexing starts at 1, because Line[0] is that length byte. }
function NextWord(var Line: string; var Pos: Integer): string;
var
  Start: Integer;
begin
  while (Pos <= Length(Line)) and (Line[Pos] = ' ') do Inc(Pos);
  Start := Pos;
  while (Pos <= Length(Line)) and (Line[Pos] <> ' ') do Inc(Pos);
  { Pascal has no return; the result is whatever gets assigned to the name. }
  NextWord := Copy(Line, Start, Pos - Start);
end;

{ TP 5.5 won't let you call a function and drop its result (TP 6 finally
  allowed that), so skipping words needs a procedure of its own. }
procedure Skip(var Line: string; var Pos: Integer; Words: Integer);
var
  Ignored: string;
begin
  for Words := Words downto 1 do Ignored := NextWord(Line, Pos);
end;

function Number(Word: string): Comp;
var
  Value: Comp;
  Code: Integer;
begin
  { Val sets Code to the position of the first bad character, 0 means fine. }
  Val(Word, Value, Code);
  if Code <> 0 then
  begin
    Writeln('Not a number: ', Word);
    Halt(1); { ends the program and sets DOS's ERRORLEVEL, which dos.sh reads }
  end;
  Number := Value;
end;

{ Lines come in two shapes, each with an optional guard:
    acc = acc + X [if acc < Y]
    acc = X - acc [if acc > Y]
  TP 5.5 functions can't return records, hence the var parameter. }
procedure ParseStep(Line: string; var Step: TStep);
var
  Pos: Integer;
  Word: string;
begin
  Pos := 1;
  Skip(Line, Pos, 2);  { "acc" and "=" }
  Word := NextWord(Line, Pos);
  if Word = 'acc' then { = compares, := assigns }
  begin
    Step.Kind := Add;
    Skip(Line, Pos, 1); { "+" }
    Step.X := Number(NextWord(Line, Pos));
  end  { semicolons separate statements, so none may come before an else }
  else
  begin
    Step.Kind := Subtract;
    Step.X := Number(Word);
    Skip(Line, Pos, 2); { "-" and "acc" }
  end;
  Step.Guard := ' ';
  Step.Y := 0;
  if NextWord(Line, Pos) = 'if' then
  begin
    Skip(Line, Pos, 1); { "acc" }
    { NextWord(...)[1] won't compile either, so the guard takes a detour. }
    Word := NextWord(Line, Pos);
    Step.Guard := Word[1];
    Step.Y := Number(NextWord(Line, Pos));
  end;
end;

{ Measured in the container: DOSBox on arm64 emulates the FPU with plain
  doubles, so Comp is exact only up to 2^53. Constants below 2^52 leave some
  headroom; the accumulator itself goes unchecked. }
function Exact(Step: TStep): Boolean;
const
  Limit = 4503599627370496.0;
begin
  { The brackets are needed: "and" binds tighter than "<". }
  Exact := (Abs(Step.X) < Limit) and (Abs(Step.Y) < Limit);
end;

function Apply(Step: TStep; Acc: Comp): Comp;
begin
  Apply := Acc;
  { Exit leaves the function and keeps whatever was assigned so far. }
  case Step.Guard of
    '<': if not (Acc < Step.Y) then Exit;
    '>': if not (Acc > Step.Y) then Exit;
  end;
  case Step.Kind of
    Add: Apply := Acc + Step.X;
    Subtract: Apply := Step.X - Acc;
  end;
end;

function Load(FileName: string): PListing;
var
  F: Text;
  Line: string;
  Listing: PListing;
begin
  { New allocates on the heap. Nobody ever calls Dispose, because DOS takes
    the memory back when the program ends. }
  New(Listing);
  Listing^.Count := 0; { ^ dereferences, the same job as -> in C }
  { Assign only binds the name to F. Reset opens it for reading.
    Rewrite would open it for writing and wipe it, so don't mix them up. }
  Assign(F, FileName);
  Reset(F);
  while not Eof(F) do
  begin
    Readln(F, Line); { anything past 255 characters is silently cut off }
    if Line <> '' then
    begin
      if Listing^.Count = MaxSteps then
      begin
        Writeln('More than ', MaxSteps, ' steps');
        Halt(1);
      end;
      Inc(Listing^.Count);
      ParseStep(Line, Listing^.Steps[Listing^.Count]);
      if not Exact(Listing^.Steps[Listing^.Count]) then
      begin
        Writeln('Too big for the FPU: ', Line);
        Halt(1);
      end;
    end;
  end;
  Close(F);
  Load := Listing;
end;

function Run(Listing: PListing; Acc: Comp): Comp;
var
  I: Integer;
begin
  for I := 1 to Listing^.Count do
    Acc := Apply(Listing^.Steps[I], Acc);
  Run := Acc;
end;

{ A unit ends with "end." including the full stop. Code between a "begin" and
  this end would run once at startup, as Check does. }
end.
