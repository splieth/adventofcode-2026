{$N+,E+}
program Day11;

uses Puzzle, Manual;

const
  { This hides the built-in Pi function. Nobody here needs the real one. }
  Pi = 2026;

var
  Listing: PListing;
  Locations: Comp;
  Ranges: LongInt;

{ The main program is the begin...end. block at the bottom of the file.
  Everything above it only declares things. }
begin
  Listing := Load(ParamStr(1)); { ParamStr(1) is the first command line argument }
  { :0:0 means minimum width 0 and no decimals. Without it a Comp comes out
    as 5.47712700000000E+0006, because Pascal thinks it is a real number. }
  Writeln('Part 1: ', Run(Listing, Pi):0:0);
  Locate(Listing, Pi, Locations, Ranges);
  Writeln('Part 2: ', Locations:0:0);
end.
