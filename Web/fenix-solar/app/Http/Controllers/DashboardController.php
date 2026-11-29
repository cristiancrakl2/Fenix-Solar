<?php

namespace App\Http\Controllers;

use App\Services\FenixSettings;
use App\Support\FenixTables;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function index(Request $request, FenixSettings $settings): View
    {
        $devices = DB::table(FenixTables::expression('dispositivos'))
            ->orderBy('nombre')
            ->get(['id', 'nombre', 'codigo', 'ubicacion', 'estado']);

        $deviceId = $request->integer('device_id') ?: $devices->first()?->id;
        $config = $settings->all();

        return view('dashboard.index', [
            'devices' => $devices,
            'deviceId' => $deviceId,
            'settings' => $config,
            'summary' => $this->summary($deviceId, $config),
            'period' => $request->query('period', '24h'),
        ]);
    }

    public function summaryJson(Request $request, FenixSettings $settings): JsonResponse
    {
        return response()->json(
            $this->summary($request->integer('device_id') ?: null, $settings->all())
        );
    }

    public function chartData(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'period' => ['nullable', 'in:15m,1h,24h,7d,custom'],
            'from' => ['required_if:period,custom', 'nullable', 'date'],
            'to' => ['required_if:period,custom', 'nullable', 'date', 'after_or_equal:from'],
            'device_id' => ['nullable', 'integer', 'min:1'],
        ]);

        $validated = $validator->validate();
        $period = $validated['period'] ?? '24h';
        $now = now();

        [$start, $end] = match ($period) {
            '15m' => [$now->copy()->subMinutes(15), $now],
            '1h' => [$now->copy()->subHour(), $now],
            '7d' => [$now->copy()->subDays(7), $now],
            'custom' => [Carbon::parse($validated['from']), Carbon::parse($validated['to'])],
            default => [$now->copy()->subDay(), $now],
        };

        $query = DB::table(FenixTables::expression('mediciones'))
            ->whereBetween('registrada_en', [$start, $end]);

        if (! empty($validated['device_id'])) {
            $query->where('dispositivo_id', $validated['device_id']);
        }

        if (DB::connection()->getDriverName() === 'pgsql') {
            $bucketSeconds = max(1, (int) ceil($start->diffInSeconds($end) / 500));
            $query->selectRaw(
                'to_timestamp(floor(extract(epoch from registrada_en) / ?) * ?) as registrada_en',
                [$bucketSeconds, $bucketSeconds]
            )
                ->selectRaw('AVG(temperatura_c) as temperatura_c')
                ->selectRaw('AVG(humedad_pct) as humedad_pct')
                ->groupByRaw('1')
                ->orderBy('registrada_en');
        } else {
            $query->orderBy('registrada_en')->limit(1000);
        }

        return response()->json([
            'from' => $start->toIso8601String(),
            'to' => $end->toIso8601String(),
            'measurements' => $query->get([
                'registrada_en',
                'temperatura_c',
                'humedad_pct',
            ]),
        ]);
    }

    private function summary(int|string|null $deviceId, array $settings): array
    {
        $deviceQuery = DB::table(FenixTables::expression('dispositivos'))
            ->select(['id', 'nombre', 'codigo', 'ubicacion', 'estado'])
            ->orderBy('id');

        if ($deviceId !== null) {
            $deviceQuery->where('id', $deviceId);
        }

        $device = $deviceQuery->first();

        if (! $device && $deviceId !== null) {
            $device = DB::table(FenixTables::expression('dispositivos'))
                ->select(['id', 'nombre', 'codigo', 'ubicacion', 'estado'])
                ->orderBy('id')
                ->first();
        }

        if (! $device) {
            return [
                'device' => null,
                'latest' => null,
                'connection' => 'sin_dispositivo',
                'environment' => 'sin_datos',
                'temperature_trend' => null,
                'active_alerts' => 0,
            ];
        }

        $latest = DB::table(FenixTables::expression('mediciones'))
            ->where('dispositivo_id', $device->id)
            ->orderByDesc('registrada_en')
            ->orderByDesc('id')
            ->first([
                'id',
                'dispositivo_id',
                'temperatura_c',
                'humedad_pct',
                'mq4_analogico',
                'mq4_digital',
                'gas_detectado',
                'fuego_analogico',
                'fuego_digital',
                'fuego_detectado',
                'origen',
                'registrada_en',
            ]);

        if ($latest) {
            $latest->gas_detectado = $latest->gas_detectado === null ? null : (bool) $latest->gas_detectado;
            $latest->fuego_detectado = $latest->fuego_detectado === null ? null : (bool) $latest->fuego_detectado;
        }

        $previous = $latest
            ? DB::table(FenixTables::expression('mediciones'))
                ->where('dispositivo_id', $device->id)
                ->where('registrada_en', '<', $latest->registrada_en)
                ->orderByDesc('registrada_en')
                ->orderByDesc('id')
                ->value('temperatura_c')
            : null;

        $connection = 'sin_datos';
        $environment = 'sin_datos';
        $trend = null;

        if ($latest) {
            $freshnessSeconds = max(60, (int) $settings['refresh_interval'] * 3);
            $connection = Carbon::parse($latest->registrada_en)->greaterThan(now()->subSeconds($freshnessSeconds))
                ? 'conectado'
                : 'sin_datos_recientes';
            $temperature = $latest->temperatura_c === null ? null : (float) $latest->temperatura_c;
            $humidity = $latest->humedad_pct === null ? null : (float) $latest->humedad_pct;
            $gasDetected = $latest->gas_detectado !== null && (bool) $latest->gas_detectado;
            $fireDetected = $latest->fuego_detectado !== null && (bool) $latest->fuego_detectado;

            $environment = match (true) {
                $gasDetected, $fireDetected => 'critico',
                $temperature !== null && $temperature >= $settings['temp_critical'] => 'critico',
                ($temperature !== null && $temperature >= $settings['temp_warning'])
                    || ($humidity !== null && ($humidity < $settings['humidity_min'] || $humidity > $settings['humidity_max'])) => 'advertencia',
                $temperature !== null && $temperature >= $settings['temp_caution'] => 'precaucion',
                default => 'normal',
            };

            $trend = $temperature === null || $previous === null
                ? null
                : round($temperature - (float) $previous, 2);
        }

        $activeAlerts = DB::table(FenixTables::expression('alertas'))
            ->where('dispositivo_id', $device->id)
            ->whereIn('estado', ['activa', 'revisada'])
            ->count();

        return [
            'device' => $device,
            'latest' => $latest,
            'connection' => $connection,
            'environment' => $environment,
            'temperature_trend' => $trend,
            'active_alerts' => $activeAlerts,
            'settings' => $settings,
        ];
    }
}
