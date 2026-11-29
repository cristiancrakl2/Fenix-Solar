<?php

namespace App\Support;

use Illuminate\Database\Query\Expression;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;

final class FenixTables
{
    private const TABLES = [
        'dispositivos',
        'mediciones',
        'alertas',
        'configuraciones',
    ];

    public static function expression(string $table, ?string $alias = null): Expression
    {
        if (! in_array($table, self::TABLES, true)) {
            throw new InvalidArgumentException('Tabla Fénix no permitida.');
        }

        $name = DB::connection()->getDriverName() === 'pgsql'
            ? '"fenix-solar".'.$table
            : $table;

        if ($alias !== null) {
            if (! preg_match('/^[a-z][a-z0-9_]*$/i', $alias)) {
                throw new InvalidArgumentException('Alias de tabla no válido.');
            }

            $name .= ' as '.$alias;
        }

        return DB::raw($name);
    }
}
