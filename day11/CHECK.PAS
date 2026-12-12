unit Check;

{ Turbo Pascal 5.5 ships without a test framework, so here is one. }

interface

procedure Test(Name: string);
procedure ExpectLong(Expected, Actual: LongInt);
procedure ExpectStr(Expected, Actual: string);
procedure Summary;

implementation

var
  Current: string;
  Tests, Failures: Integer;

procedure Test(Name: string);
begin
  Current := Name;
  Inc(Tests);
end;

procedure Fail(Expected, Actual: string);
begin
  Inc(Failures);
  Writeln('FAIL ', Current, ': expected ', Expected, ', got ', Actual);
end;

procedure ExpectLong(Expected, Actual: LongInt);
var
  E, A: string;
begin
  if Expected <> Actual then
  begin
    Str(Expected, E);
    Str(Actual, A);
    Fail(E, A);
  end;
end;

procedure ExpectStr(Expected, Actual: string);
begin
  if Expected <> Actual then Fail(Expected, Actual);
end;

procedure Summary;
begin
  Writeln(Tests, ' tests, ', Failures, ' failures');
  if Failures > 0 then Halt(1);
end;

begin
  { DOS hands over memory as it finds it. }
  Tests := 0;
  Failures := 0;
end.
