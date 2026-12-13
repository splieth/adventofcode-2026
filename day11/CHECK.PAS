{$N+,E+}
unit Check;

{ Turbo Pascal 5.5 ships without a test framework, so here is one. It counts
  tests and failures and prints a line for every broken expectation. }

interface

procedure Test(Name: string);
procedure ExpectLong(Expected, Actual: LongInt);
procedure ExpectComp(Expected, Actual: Comp);
procedure ExpectStr(Expected, Actual: string);
procedure Summary;

implementation

{ Globals declared in the implementation part are private to this unit. }
var
  Current: string;
  Tests, Failures: Integer;

procedure Test(Name: string);
begin
  Current := Name;
  Inc(Tests);
end;

{ Fail isn't in the interface, so only this unit can call it. Pascal wants
  things declared before use, which is why it sits above its callers. }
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
    { Str is the reverse of Val: a number goes in, a string comes out. }
    Str(Expected, E);
    Str(Actual, A);
    Fail(E, A);
  end;
end;

procedure ExpectComp(Expected, Actual: Comp);
var
  E, A: string;
begin
  if Expected <> Actual then
  begin
    Str(Expected:0:0, E);
    Str(Actual:0:0, A);
    Fail(E, A);
  end;
end;

{ A Char passed in here quietly turns into a one-character string. }
procedure ExpectStr(Expected, Actual: string);
begin
  if Expected <> Actual then Fail(Expected, Actual);
end;

procedure Summary;
begin
  Writeln(Tests, ' tests, ', Failures, ' failures');
  if Failures > 0 then Halt(1);
end;

{ This block runs once at startup, before the program's own code. It has to
  exist: TP doesn't zero globals, and the first run reported
  "1724 tests, -29440 failures". }
begin
  Tests := 0;
  Failures := 0;
end.
