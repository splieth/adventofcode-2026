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

final class Fraction
{
    public readonly GMP $num;
    public readonly GMP $den;

    public function __construct(GMP|int $num, GMP|int $den = 1)
    {
        $num = $num instanceof GMP ? $num : gmp_init($num);
        $den = $den instanceof GMP ? $den : gmp_init($den);
        if (gmp_sign($den) < 0) {
            $num = -$num;
            $den = -$den;
        }
        $gcd = gmp_gcd($num, $den);
        $this->num = gmp_div_q($num, $gcd);
        $this->den = gmp_div_q($den, $gcd);
    }

    public function sub(Fraction $o): Fraction
    {
        return new Fraction($this->num * $o->den - $o->num * $this->den, $this->den * $o->den);
    }

    public function mul(Fraction $o): Fraction
    {
        return new Fraction($this->num * $o->num, $this->den * $o->den);
    }

    public function div(Fraction $o): Fraction
    {
        return new Fraction($this->num * $o->den, $this->den * $o->num);
    }

    public function isZero(): bool
    {
        return gmp_sign($this->num) === 0;
    }

    public function toInt(): int
    {
        if (gmp_cmp($this->den, 1) !== 0) {
            throw new RuntimeException("{$this->num}/{$this->den} is not a whole number");
        }
        return gmp_intval($this->num);
    }
}

// One linear equation per rule and axis: sum(coef * position) = constant.
function equations(array $rules, int $axis): array
{
    $key = $axis === 0 ? 'x' : 'y';
    $equations = [];
    foreach ($rules as $rule) {
        $terms = match ($rule['kind']) {
            'at' => [[$rule['name'], 1]],
            'from' => [[$rule['name'], 1], [$rule['deps'][0], -1]],
            'between' => [[$rule['name'], 2], [$rule['deps'][0], -1], [$rule['deps'][1], -1]],
        };
        $coefs = [];
        foreach ($terms as [$name, $coef]) {
            $coefs[$name] = ($coefs[$name] ?? 0) + $coef;
        }
        $row = [];
        foreach (array_filter($coefs) as $name => $coef) {
            $row[$name] = new Fraction($coef);
        }
        $equations[] = [$row, new Fraction($rule['kind'] === 'between' ? 0 : $rule[$key])];
    }
    return $equations;
}

// $row -= $factor * $pivotRow, and the same for the constants.
function eliminate(array &$row, Fraction &$const, string $var, array $pivotRow, Fraction $pivotConst): void
{
    $factor = $row[$var];
    foreach ($pivotRow as $name => $coef) {
        $value = ($row[$name] ?? new Fraction(0))->sub($factor->mul($coef));
        if ($value->isZero()) {
            unset($row[$name]);
        } else {
            $row[$name] = $value;
        }
    }
    $const = $const->sub($factor->mul($pivotConst));
}

// Gauss-Jordan; returns every position the equations pin down to a single value.
// Duplicate definitions and references to places nobody defined are just more equations.
function solveAxis(array $equations): array
{
    $pivots = [];
    foreach ($equations as [$row, $const]) {
        foreach (array_keys($row) as $var) {
            if (isset($row[$var], $pivots[$var])) {
                eliminate($row, $const, $var, ...$pivots[$var]);
            }
        }
        if ($row === []) {
            if (!$const->isZero()) {
                throw new RuntimeException('instructions contradict each other');
            }
            continue;
        }
        $var = array_key_first($row);
        $lead = $row[$var];
        $row = array_map(fn (Fraction $c) => $c->div($lead), $row);
        $const = $const->div($lead);
        foreach ($pivots as $name => [$pivotRow, $pivotConst]) {
            if (isset($pivotRow[$var])) {
                eliminate($pivotRow, $pivotConst, $var, $row, $const);
                $pivots[$name] = [$pivotRow, $pivotConst];
            }
        }
        $pivots[$var] = [$row, $const];
    }

    $known = [];
    foreach ($pivots as $var => [$row, $const]) {
        if (count($row) === 1) {
            $known[$var] = $const;
        }
    }
    return $known;
}

function solveLocations(array $rules): array
{
    $xs = solveAxis(equations($rules, 0));
    $ys = solveAxis(equations($rules, 1));
    $known = [];
    foreach (array_intersect_key($xs, $ys) as $name => $x) {
        $known[$name] = [$x, $ys[$name]];
    }
    return $known;
}

function locate(array $known, string $name): array
{
    if (!isset($known[$name])) {
        throw new RuntimeException("$name cannot be located");
    }
    return array_map(fn (Fraction $f) => $f->toInt(), $known[$name]);
}
