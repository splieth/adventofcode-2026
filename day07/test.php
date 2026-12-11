<?php

declare(strict_types=1);

require __DIR__ . '/Shovel.php';

$failures = 0;

function expect(string $name, mixed $got, mixed $want): void
{
    global $failures;
    if ($got !== $want) {
        echo "FAIL $name: got ", json_encode($got), ', want ', json_encode($want), "\n";
        $failures++;
    }
}

function fails(callable $action): bool
{
    try {
        $action();
        return false;
    } catch (RuntimeException) {
        return true;
    }
}

const EXAMPLE = <<<TXT
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
TXT;

function testExampleWalkthrough(): void
{
    // given
    $rules = parseInstructions(EXAMPLE);

    // when
    $known = solveLocations($rules);

    // then
    expect('B', locate($known, 'B'), [10623, 13546]);
    expect('D', locate($known, 'D'), [10501, 13717]);
    expect('C', locate($known, 'C'), [10410, 13777]);
    expect('SHOVEL', locate($known, 'SHOVEL'), [10185, 13797]);
    expect('G stays unknown', isset($known['G']), false);
}

function testSecondDefinitionHelpsWhenFirstIsStuck(): void
{
    // given
    $rules = parseInstructions("X is +1,+1 from NOWHERE\nX is +1,+1 from Y\nY is at 5,5");

    // when
    $known = solveLocations($rules);

    // then
    expect('X via Y', locate($known, 'X'), [6, 6]);
}

function testWorksBackwards(): void
{
    // given
    $rules = parseInstructions("Y is +1,+2 from X\nY is at 5,5");

    // when
    $known = solveLocations($rules);

    // then
    expect('X behind Y', locate($known, 'X'), [4, 3]);
}

function testCombinesInstructions(): void
{
    // given: neither A nor B is known on its own, only together
    $rules = parseInstructions("M is at 4,4\nM is between A and B\nA is +2,-2 from B");

    // when
    $known = solveLocations($rules);

    // then
    expect('A', locate($known, 'A'), [5, 3]);
    expect('B', locate($known, 'B'), [3, 5]);
}

function testRejectsConflictingDefinitions(): void
{
    // given
    $rules = parseInstructions("X is at 1,1\nX is at 2,2");

    // when
    $failed = fails(fn () => solveLocations($rules));

    // then
    expect('direct conflict detected', $failed, true);
}

function testRejectsIndirectContradictions(): void
{
    // given
    $rules = parseInstructions("A is at 0,0\nB is +1,+1 from A\nB is at 9,9");

    // when
    $failed = fails(fn () => solveLocations($rules));

    // then
    expect('indirect contradiction detected', $failed, true);
}

function testHalfPositionsAreFineUntilAskedFor(): void
{
    // given
    $rules = parseInstructions("A is at 0,0\nB is at 1,0\nM is between A and B");

    // when
    $known = solveLocations($rules);

    // then
    expect('A still located', locate($known, 'A'), [0, 0]);
    expect('M is not a whole number', fails(fn () => locate($known, 'M')), true);
}

function testUnknownNameFails(): void
{
    // given
    $known = solveLocations(parseInstructions(EXAMPLE));

    // when
    $failed = fails(fn () => locate($known, 'G'));

    // then
    expect('G cannot be located', $failed, true);
}

testExampleWalkthrough();
testSecondDefinitionHelpsWhenFirstIsStuck();
testWorksBackwards();
testCombinesInstructions();
testRejectsConflictingDefinitions();
testRejectsIndirectContradictions();
testHalfPositionsAreFineUntilAskedFor();
testUnknownNameFails();

if ($failures === 0) {
    echo "ok\n";
}
exit($failures === 0 ? 0 : 1);
