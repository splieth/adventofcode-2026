program TestDay11;

uses Check, Puzzle;

procedure CountsTheExampleLines;
var
  Lines: LongInt;
begin
  Test('counts the example lines');
  { given: EXAMPLE.TXT }
  { when }
  Lines := LineCount('EXAMPLE.TXT');
  { then }
  ExpectLong(3, Lines);
end;

begin
  CountsTheExampleLines;
  Summary;
end.
