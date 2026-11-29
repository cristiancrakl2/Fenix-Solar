<?php

namespace App\Services;

use App\Support\FenixTables;
use Illuminate\Support\Facades\DB;

class AlertaAmbiental
{
    public function actualizar(
        int $deviceId,
        int $measurementId,
        ?float $temperature,
        ?float $humidity,
        ?bool $gasDetected,
        ?bool $fireDetected,
        array $settings
    ): void {
        $conditions = [];

        if ($temperature !== null && $temperature >= $settings['temp_critical']) {
            $conditions['temperatura'] = [
                'nivel' => 'critica',
                'mensaje' => "Temperatura de {$temperature} °C: condición crítica según el umbral académico configurado.",
            ];
        } elseif ($temperature !== null && $temperature >= $settings['temp_warning']) {
            $conditions['temperatura'] = [
                'nivel' => 'advertencia',
                'mensaje' => "Temperatura de {$temperature} °C: requiere revisión según el umbral académico configurado.",
            ];
        } elseif ($temperature !== null && $temperature >= $settings['temp_caution']) {
            $conditions['temperatura'] = [
                'nivel' => 'informativa',
                'mensaje' => "Temperatura de {$temperature} °C: nivel de precaución académico.",
            ];
        }

        if ($humidity !== null && ($humidity < $settings['humidity_min'] || $humidity > $settings['humidity_max'])) {
            $conditions['humedad'] = [
                'nivel' => 'advertencia',
                'mensaje' => "Humedad de {$humidity} % fuera del rango académico configurado.",
            ];
        }

        if ($gasDetected) {
            $conditions['gas_metano'] = [
                'nivel' => 'critica',
                'mensaje' => 'El módulo MQ-4 indicó detección de gas; verifica el entorno y el módulo.',
            ];
        }

        if ($fireDetected) {
            $conditions['fuego_infrarrojo'] = [
                'nivel' => 'critica',
                'mensaje' => 'El sensor infrarrojo indicó una posible llama; verifica el entorno y el módulo.',
            ];
        }

        $alerts = DB::table(FenixTables::expression('alertas'));

        foreach ($conditions as $type => $condition) {
            $existing = (clone $alerts)
                ->where('dispositivo_id', $deviceId)
                ->where('tipo', $type)
                ->whereIn('estado', ['activa', 'revisada'])
                ->lockForUpdate()
                ->first();

            $attributes = [
                'medicion_id' => $measurementId,
                'nivel' => $condition['nivel'],
                'mensaje' => $condition['mensaje'],
                'estado' => $existing?->estado ?? 'activa',
            ];

            if ($existing) {
                (clone $alerts)->where('id', $existing->id)->update($attributes);
            } else {
                (clone $alerts)->insert($attributes + [
                    'dispositivo_id' => $deviceId,
                    'tipo' => $type,
                    'creada_en' => now(),
                ]);
            }
        }

        $recoveredTypes = [];

        if ($temperature !== null && ! array_key_exists('temperatura', $conditions)) {
            $recoveredTypes[] = 'temperatura';
        }

        if ($humidity !== null && ! array_key_exists('humedad', $conditions)) {
            $recoveredTypes[] = 'humedad';
        }

        if ($gasDetected === false) {
            $recoveredTypes[] = 'gas_metano';
        }

        if ($fireDetected === false) {
            $recoveredTypes[] = 'fuego_infrarrojo';
        }

        if ($recoveredTypes !== []) {
            $alerts
                ->where('dispositivo_id', $deviceId)
                ->whereIn('tipo', $recoveredTypes)
                ->whereIn('estado', ['activa', 'revisada'])
                ->update(['estado' => 'resuelta', 'resuelta_en' => now()]);
        }
    }
}
