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
    $known = resolveLocations($rules);

    // then
    expect('B', $known['B'], [10623, 13546]);
    expect('D', $known['D'], [10501, 13717]);
    expect('C', $known['C'], [10410, 13777]);
    expect('SHOVEL', $known['SHOVEL'], [10185, 13797]);
    expect('G stays unknown', isset($known['G']), false);
}

function testLocateExample(): void
{
    // given
    $text = EXAMPLE;

    // when
    $shovel = locate($text, 'SHOVEL');

    // then
    expect('locate SHOVEL', $shovel, [10185, 13797]);
}

function testSecondDefinitionHelpsWhenFirstIsStuck(): void
{
    // given
    $text = "X is +1,+1 from NOWHERE\nX is +1,+1 from Y\nY is at 5,5";

    // when
    $x = locate($text, 'X');

    // then
    expect('X via Y', $x, [6, 6]);
}

function testConflictingDefinitionsFail(): void
{
    // given
    $text = "X is at 1,1\nX is at 2,2";

    // when
    try {
        locate($text, 'X');
        $message = null;
    } catch (RuntimeException $e) {
        $message = $e->getMessage();
    }

    // then
    expect('conflict detected', $message, 'X has conflicting definitions');
}

function testOddHalfwayFails(): void
{
    // given
    $text = "A is at 0,0\nB is at 1,0\nM is between A and B";

    // when
    try {
        locate($text, 'M');
        $failed = false;
    } catch (RuntimeException) {
        $failed = true;
    }

    // then
    expect('odd halfway detected', $failed, true);
}

testExampleWalkthrough();
testLocateExample();
testSecondDefinitionHelpsWhenFirstIsStuck();
testConflictingDefinitionsFail();
testOddHalfwayFails();

if ($failures === 0) {
    echo "ok\n";
}
exit($failures === 0 ? 0 : 1);
