<?php

namespace App\Services;

use App\Support\FenixTables;
use Illuminate\Support\Facades\DB;

class FenixSettings
{
    public const DEFAULTS = [
        'temp_caution' => 30,
        'temp_warning' => 35,
        'temp_critical' => 40,
        'humidity_min' => 20,
        'humidity_max' => 80,
        'refresh_interval' => 10,
    ];

    public function all(): array
    {
        $values = DB::table(FenixTables::expression('configuraciones'))
            ->pluck('valor', 'clave')
            ->all();

        return array_replace(self::DEFAULTS, array_map(
            static fn ($value) => is_numeric($value) ? (float) $value : $value,
            $values
        ));
    }

    public function update(array $values): void
    {
        DB::transaction(function () use ($values): void {
            foreach ($values as $key => $value) {
                $table = DB::table(FenixTables::expression('configuraciones'));
                $existing = (clone $table)->where('clave', $key)->exists();

                if ($existing) {
                    $table->where('clave', $key)->update([
                        'valor' => (string) $value,
                        'updated_at' => now(),
                    ]);
                } else {
                    $table->insert([
                        'clave' => $key,
                        'valor' => (string) $value,
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);
                }
            }
        });
    }
}
