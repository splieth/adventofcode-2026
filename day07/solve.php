<?php

declare(strict_types=1);

require __DIR__ . '/Shovel.php';

$path = $argv[1] ?? 'input.txt';
$text = file_get_contents($path);
if ($text === false) {
    fwrite(STDERR, "cannot read $path\n");
    exit(1);
}

$known = solveLocations(parseInstructions($text));
echo 'Part 1: ', implode(',', locate($known, 'SHOVEL')), "\n";
echo 'Part 2: ', implode(',', locate($known, 'X')), "\n";
