use strict;
use warnings;

use FindBin;
use lib $FindBin::Bin;
use Test::More;
use Lights qw(parse_manual middle_light grid_coordinates place);

my $example = <<'END';
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
END

subtest 'connections go both ways' => sub {
    # given
    my $text = "1-2\n";

    # when
    my $graph = parse_manual($text);

    # then
    ok($graph->{1}{2}, '1 knows 2');
    ok($graph->{2}{1}, '2 knows 1');
};

subtest 'example graph' => sub {
    # given
    my $text = $example;

    # when
    my $graph = parse_manual($text);

    # then
    is(scalar keys %$graph, 9, 'nine lights');
    is_deeply([sort keys %{ $graph->{6} }], [1, 5, 8, 9], 'light 6 has four neighbours');
};

subtest 'example middle light' => sub {
    # given
    my $graph = parse_manual($example);

    # when
    my $middle = middle_light($graph);

    # then
    is($middle, 6, 'middle is 6');
};

subtest 'middle of a 5x5 grid' => sub {
    # given: lights numbered row by row, 1..25
    my $text = '';
    for my $id (1 .. 25) {
        my @next;
        push @next, $id + 1 if $id % 5 != 0;
        push @next, $id + 5 if $id <= 20;
        $text .= "$id-" . join(',', @next) . "\n" if @next;
    }
    my $graph = parse_manual($text);

    # when
    my $middle = middle_light($graph);

    # then
    is($middle, 13, 'middle is 13');
};

subtest 'even grid has no middle' => sub {
    # given
    my $graph = parse_manual("1-2,3\n4-2,3\n");

    # when
    my $middle = eval { middle_light($graph) };

    # then
    like($@, qr/even size/, 'dies');
};

subtest 'example coordinates form a grid' => sub {
    # given
    my $graph = parse_manual($example);

    # when
    my $coords = grid_coordinates($graph);

    # then
    for my $light (keys %$graph) {
        for my $other (keys %{ $graph->{$light} }) {
            my $steps = abs($coords->{$light}[0] - $coords->{$other}[0])
                + abs($coords->{$light}[1] - $coords->{$other}[1]);
            is($steps, 1, "$light and $other are one step apart");
        }
    }
    is_deeply($coords->{6}, [1, 1], 'light 6 sits in the middle');
};

subtest 'example placement of light 7' => sub {
    # given
    my $coords = grid_coordinates(parse_manual($example));
    my %anchors = (1 => [11, 20], 2 => [10, 22], 3 => [12, 20]);

    # when
    my $position = place($coords, \%anchors, 7);

    # then
    is_deeply($position, [12, 22], 'light 7 lands on 12,22');
};

subtest 'anchors themselves stay put' => sub {
    # given
    my $coords = grid_coordinates(parse_manual($example));
    my %anchors = (1 => [11, 20], 2 => [10, 22], 3 => [12, 20]);

    # when
    my @positions = map { place($coords, \%anchors, $_) } 1, 2, 3;

    # then
    is_deeply(\@positions, [[11, 20], [10, 22], [12, 20]], 'anchors map onto themselves');
};

done_testing;
