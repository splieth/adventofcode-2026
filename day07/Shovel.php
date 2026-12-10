<?php

declare(strict_types=1);

function parseInstructions(string $text): array
{
    $rules = [];
    foreach (preg_split('/\R/', trim($text)) as $line) {
        $line = trim($line);
        if ($line === '') {
            continue;
        }
        if (preg_match('/^([A-Z]+) is at (-?\d+),(-?\d+)$/', $line, $m)) {
            $rules[] = ['name' => $m[1], 'kind' => 'at', 'deps' => [], 'x' => (int) $m[2], 'y' => (int) $m[3]];
        } elseif (preg_match('/^([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)$/', $line, $m)) {
            $rules[] = ['name' => $m[1], 'kind' => 'from', 'deps' => [$m[4]], 'x' => (int) $m[2], 'y' => (int) $m[3]];
        } elseif (preg_match('/^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$/', $line, $m)) {
            $rules[] = ['name' => $m[1], 'kind' => 'between', 'deps' => [$m[2], $m[3]]];
        } else {
            throw new InvalidArgumentException("bad line: $line");
        }
    }
    return $rules;
}

function halfway(int $a, int $b): int
{
    if (($a + $b) % 2 !== 0) {
        throw new RuntimeException("halfway between $a and $b is not a whole number");
    }
    return intdiv($a + $b, 2);
}

// Names can have several definitions, and some point at places nobody defined.
// Keep applying whatever rule is resolvable until nothing new turns up.
function resolveLocations(array $rules): array
{
    $known = [];
    do {
        $changed = false;
        foreach ($rules as $rule) {
            foreach ($rule['deps'] as $dep) {
                if (!isset($known[$dep])) {
                    continue 2;
                }
            }
            $position = match ($rule['kind']) {
                'at' => [$rule['x'], $rule['y']],
                'from' => [$known[$rule['deps'][0]][0] + $rule['x'], $known[$rule['deps'][0]][1] + $rule['y']],
                'between' => [
                    halfway($known[$rule['deps'][0]][0], $known[$rule['deps'][1]][0]),
                    halfway($known[$rule['deps'][0]][1], $known[$rule['deps'][1]][1]),
                ],
            };
            $name = $rule['name'];
            if (!isset($known[$name])) {
                $known[$name] = $position;
                $changed = true;
            } elseif ($known[$name] !== $position) {
                throw new RuntimeException("$name has conflicting definitions");
            }
        }
    } while ($changed);
    return $known;
}

function locate(string $text, string $name): array
{
    $known = resolveLocations(parseInstructions($text));
    if (!isset($known[$name])) {
        throw new RuntimeException("$name cannot be located");
    }
    return $known[$name];
}
