#!/usr/bin/env perl
use strict;
use warnings;

use FindBin;
use lib $FindBin::Bin;
use Lights qw(parse_manual middle_light grid_coordinates place);

my $path = shift // 'input.txt';
open my $fh, '<', $path or die "$path: $!\n";
my $text = do { local $/; <$fh> };
close $fh;

my $graph = parse_manual($text);
print 'Part 1: ', middle_light($graph), "\n";

my %anchors = (1 => [47, 30], 2 => [29, 59], 3 => [56, 35]);
my $position = place(grid_coordinates($graph), \%anchors, 2026);
print 'Part 2: ', join(',', @$position), "\n";
