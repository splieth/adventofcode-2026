unit Puzzle;

interface

function LineCount(FileName: string): LongInt;

implementation

function LineCount(FileName: string): LongInt;
var
  F: Text;
  Line: string;
  Count: LongInt;
begin
  Assign(F, FileName);
  Reset(F);
  Count := 0;
  while not Eof(F) do
  begin
    Readln(F, Line);
    Inc(Count);
  end;
  Close(F);
  LineCount := Count;
end;

end.
