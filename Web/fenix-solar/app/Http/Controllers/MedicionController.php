<?php

namespace App\Http\Controllers;

use App\Services\AlertaAmbiental;
use App\Services\FenixSettings;
use App\Support\FenixTables;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class MedicionController extends Controller
{
    public function guardar(Request $request, FenixSettings $settings, AlertaAmbiental $alertas)
    {
        $validator = Validator::make($request->all(), [
            'codigo' => 'required|string|max:50',
            'temperatura' => 'nullable|numeric|between:-50,150',
            'humedad' => 'nullable|numeric|between:0,100',
            'mq4_analogico' => 'nullable|integer|between:0,1023',
            'mq4_digital' => 'nullable|integer|in:0,1',
            'gas_detectado' => 'nullable|boolean',
            'fuego_analogico' => 'nullable|integer|between:0,1023',
            'fuego_digital' => 'nullable|integer|in:0,1',
            'fuego_detectado' => 'nullable|boolean',
        ]);

        $validator->after(function ($validator) use ($request): void {
            foreach ([
                'temperatura',
                'humedad',
                'mq4_analogico',
                'mq4_digital',
                'gas_detectado',
                'fuego_analogico',
                'fuego_digital',
                'fuego_detectado',
            ] as $field) {
                if ($request->input($field) !== null) {
                    return;
                }
            }

            $validator->errors()->add('medicion', 'Se requiere al menos una lectura válida de los sensores.');
        });

        if ($validator->fails()) {
            return response()->json([
                'error' => 'Datos incorrectos',
                'detalles' => $validator->errors(),
            ], 422);
        }

        $data = $validator->validated();
        $medicionId = DB::transaction(function () use ($data, $settings, $alertas): ?int {
            $dispositivo = DB::table(FenixTables::expression('dispositivos'))
                ->where('codigo', $data['codigo'])
                ->where('estado', 'activo')
                ->lockForUpdate()
                ->first(['id']);

            if (! $dispositivo) {
                return null;
            }

            $temperatura = isset($data['temperatura']) ? (float) $data['temperatura'] : null;
            $humedad = isset($data['humedad']) ? (float) $data['humedad'] : null;
            $gasDetectado = array_key_exists('gas_detectado', $data) && $data['gas_detectado'] !== null
                ? filter_var($data['gas_detectado'], FILTER_VALIDATE_BOOLEAN)
                : (isset($data['mq4_digital']) ? (int) $data['mq4_digital'] === 0 : null);
            $fuegoDetectado = array_key_exists('fuego_detectado', $data) && $data['fuego_detectado'] !== null
                ? filter_var($data['fuego_detectado'], FILTER_VALIDATE_BOOLEAN)
                : (isset($data['fuego_digital']) ? (int) $data['fuego_digital'] === 0 : null);
            $medicionId = DB::table(FenixTables::expression('mediciones'))->insertGetId([
                'dispositivo_id' => $dispositivo->id,
                'temperatura_c' => $temperatura,
                'humedad_pct' => $humedad,
                'mq4_analogico' => $data['mq4_analogico'] ?? null,
                'mq4_digital' => $data['mq4_digital'] ?? null,
                'gas_detectado' => $gasDetectado,
                'fuego_analogico' => $data['fuego_analogico'] ?? null,
                'fuego_digital' => $data['fuego_digital'] ?? null,
                'fuego_detectado' => $fuegoDetectado,
                'origen' => 'arduino',
                'registrada_en' => now(),
            ]);

            $alertas->actualizar(
                (int) $dispositivo->id,
                $medicionId,
                $temperatura,
                $humedad,
                $gasDetectado,
                $fuegoDetectado,
                $settings->all()
            );

            return $medicionId;
        });

        if ($medicionId === null) {
            return response()->json([
                'error' => 'Dispositivo no encontrado o inactivo',
            ], 404);
        }

        return response()->json([
            'mensaje' => 'Medicion guardada correctamente',
        ], 201);
    }
}