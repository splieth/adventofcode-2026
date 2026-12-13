{$N+,E+}
program TestDay11;

uses Check, Puzzle;

{ Each test is a procedure; the main block at the bottom calls them in turn.
  Check has no ExpectBool, and Str refuses Booleans (Writeln prints them
  happily, go figure), hence this helper. }

function BoolStr(Value: Boolean): string;
begin
  if Value then BoolStr := 'TRUE' else BoolStr := 'FALSE';
end;

procedure ParsesAnAdditionWithGuard;
var
  Step: TStep;
begin
  Test('parses an addition with a guard');
  { given }
  { when }
  ParseStep('acc = acc + -8 if acc > 1554', Step);
  { then }
  ExpectLong(Ord(Add), Ord(Step.Kind)); { Ord turns an enum into its number }
  ExpectComp(-8, Step.X);
  ExpectStr('>', Step.Guard);
  ExpectComp(1554, Step.Y);
end;

procedure ParsesASubtractionWithoutGuard;
var
  Step: TStep;
begin
  Test('parses a subtraction without a guard');
  { given }
  { when }
  ParseStep('acc = 1538 - acc', Step);
  { then }
  ExpectLong(Ord(Subtract), Ord(Step.Kind));
  ExpectComp(1538, Step.X);
  ExpectStr(' ', Step.Guard);
end;

procedure SurvivesFortySevenBits;
var
  Step: TStep;
  Acc: Comp;
begin
  Test('survives 47 bits');
  { given }
  ParseStep('acc = 93583607298017 - acc if acc > 46904038941465', Step);
  { Integer literals stop at 32 bits, so big constants get a .0 and go in as reals. }
  Acc := 46904038941466.0;
  { when }
  Acc := Apply(Step, Acc);
  { then }
  ExpectComp(93583607298017.0, Step.X);
  ExpectComp(46904038941465.0, Step.Y);
  ExpectComp(46679568356551.0, Acc);
end;

procedure RefusesWhatTheFpuCannotHold;
var
  Small, Big: TStep;
begin
  Test('refuses what the FPU cannot hold');
  { given }
  ParseStep('acc = acc + 4503599627370495', Small);
  ParseStep('acc = acc + 1 if acc > 4503599627370496', Big);
  { when }
  { then }
  ExpectStr('TRUE', BoolStr(Exact(Small)));
  ExpectStr('FALSE', BoolStr(Exact(Big)));
end;

procedure AddsThenSubtractsFrom;
var
  Plus, Minus: TStep;
  Acc: Comp;
begin
  Test('adds, then subtracts from');
  { given }
  ParseStep('acc = acc + -3', Plus);
  ParseStep('acc = 93 - acc', Minus);
  Acc := 11;
  { when }
  Acc := Apply(Plus, Acc);
  Acc := Apply(Minus, Acc);
  { then }
  ExpectComp(85, Acc);
end;

procedure GuardStopsTheSecondRun;
var
  Step: TStep;
  Acc: Comp;
begin
  Test('guard stops the second run');
  { given }
  ParseStep('acc = acc + 10 if acc < 100', Step);
  Acc := 90;
  { when }
  Acc := Apply(Step, Acc);
  ExpectComp(100, Acc);
  Acc := Apply(Step, Acc);
  { then }
  ExpectComp(100, Acc);
end;

procedure LocatesPiInTheExample;
var
  Listing: PListing;
  Location: Comp;
begin
  Test('locates pi in the example');
  { given }
  Listing := Load('EXAMPLE.TXT');
  { when }
  Location := Run(Listing, 2026);
  { then }
  ExpectLong(12, Listing^.Count); { no Dispose: the heap dies with the program }
  ExpectComp(3545, Location);
end;

begin
  ParsesAnAdditionWithGuard;
  ParsesASubtractionWithoutGuard;
  SurvivesFortySevenBits;
  RefusesWhatTheFpuCannotHold;
  AddsThenSubtractsFrom;
  GuardStopsTheSecondRun;
  LocatesPiInTheExample;
  Summary;
end.
