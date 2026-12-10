package Lights;

use strict;
use warnings;

use Exporter 'import';
our @EXPORT_OK = qw(parse_manual middle_light grid_coordinates place);

sub parse_manual {
    my $text = shift;
    my %graph;
    for my $line (split /\n/, $text) {
        $line =~ s/^\s+|\s+$//g;
        next if $line eq '';
        my ($light, $list) = $line =~ /^(\d+)-([\d,]+)$/
            or die "bad line: $line\n";
        for my $other (split /,/, $list) {
            $graph{$light}{$other} = 1;
            $graph{$other}{$light} = 1;
        }
    }
    return \%graph;
}

# Peel the grid like an onion: the outer ring is every light with fewer than four neighbours.
sub middle_light {
    my $graph = shift;
    my %neighbours = map { $_ => { %{ $graph->{$_} } } } keys %$graph;
    while (keys %neighbours > 1) {
        my @ring = grep { keys %{ $neighbours{$_} } < 4 } keys %neighbours;
        die "no middle light: grid has an even size\n" if @ring == keys %neighbours;
        for my $light (@ring) {
            delete $neighbours{$_}{$light} for keys %{ $neighbours{$light} };
            delete $neighbours{$light};
        }
    }
    my ($middle) = keys %neighbours;
    return $middle;
}

sub distances {
    my $graph = shift;
    my $start = shift;
    my %dist = ($start => 0);
    my @queue = ($start);
    while (@queue) {
        my $light = shift @queue;
        for my $next (keys %{ $graph->{$light} }) {
            next if exists $dist{$next};
            $dist{$next} = $dist{$light} + 1;
            push @queue, $next;
        }
    }
    return \%dist;
}

# With corner A at (0,0) and corner B at (0,n-1): dA = r + c and dB = r + (n-1-c).
sub grid_coordinates {
    my $graph = shift;
    my $count = keys %$graph;
    my $n = int(sqrt($count) + 0.5);
    die "not a square grid: $count lights\n" unless $n * $n == $count;

    my @corners = sort { $a <=> $b } grep { keys %{ $graph->{$_} } == 2 } keys %$graph;
    my $from_a = distances($graph, $corners[0]);
    my ($b) = grep { $from_a->{$_} == $n - 1 } @corners;
    my $from_b = distances($graph, $b);

    my %coords;
    for my $light (keys %$graph) {
        my $row = ($from_a->{$light} + $from_b->{$light} - ($n - 1)) / 2;
        my $col = ($from_a->{$light} - $from_b->{$light} + ($n - 1)) / 2;
        $coords{$light} = [$row, $col];
    }
    return \%coords;
}

# Solve the affine map grid -> world from three anchors, then apply it to $light.
sub place {
    my $coords = shift;
    my $anchors = shift;
    my $light = shift;

    my ($o, $p, $q) = sort { $a <=> $b } keys %$anchors;
    my @g1 = map { $coords->{$p}[$_] - $coords->{$o}[$_] } 0, 1;
    my @g2 = map { $coords->{$q}[$_] - $coords->{$o}[$_] } 0, 1;
    my @w1 = map { $anchors->{$p}[$_] - $anchors->{$o}[$_] } 0, 1;
    my @w2 = map { $anchors->{$q}[$_] - $anchors->{$o}[$_] } 0, 1;
    my $det = $g1[0] * $g2[1] - $g1[1] * $g2[0];
    die "anchors $o, $p and $q are in a line\n" if $det == 0;

    # Cramer's rule: express the target's offset from $o in terms of g1 and g2.
    my @g = map { $coords->{$light}[$_] - $coords->{$o}[$_] } 0, 1;
    my $s = ($g[0] * $g2[1] - $g[1] * $g2[0]) / $det;
    my $t = ($g1[0] * $g[1] - $g1[1] * $g[0]) / $det;
    return [map { $anchors->{$o}[$_] + $s * $w1[$_] + $t * $w2[$_] } 0, 1];
}

1;
