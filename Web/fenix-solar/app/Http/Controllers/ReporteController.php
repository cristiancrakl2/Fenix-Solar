<?php

namespace App\Http\Controllers;

use App\Support\FenixTables;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ReporteController extends Controller
{
    public function index(Request $request): View
    {
        [$start, $end, $deviceId] = $this->filters($request);
        $stats = $this->statistics($start, $end, $deviceId);
        $alertCount = DB::table(FenixTables::expression('alertas'))
            ->whereBetween('creada_en', [$start, $end])
            ->when($deviceId, fn ($query) => $query->where('dispositivo_id', $deviceId))
            ->count();

        return view('reports.index', [
            'start' => $start,
            'end' => $end,
            'deviceId' => $deviceId,
            'stats' => $stats,
            'alertCount' => $alertCount,
            'devices' => DB::table(FenixTables::expression('dispositivos'))->orderBy('nombre')->get(['id', 'nombre']),
        ]);
    }

    public function export(Request $request): StreamedResponse
    {
        [$start, $end, $deviceId] = $this->filters($request);
        $stats = $this->statistics($start, $end, $deviceId);
        $alertCount = DB::table(FenixTables::expression('alertas'))
            ->whereBetween('creada_en', [$start, $end])
            ->when($deviceId, fn ($query) => $query->where('dispositivo_id', $deviceId))
            ->count();

        return response()->streamDownload(function () use ($start, $end, $stats, $alertCount): void {
            $output = fopen('php://output', 'w');
            fputcsv($output, ['Reporte Fénix Solar']);
            fputcsv($output, ['Desde', $start->toDateTimeString()]);
            fputcsv($output, ['Hasta', $end->toDateTimeString()]);
            fputcsv($output, ['Temperatura promedio °C', $stats->temperatura_promedio]);
            fputcsv($output, ['Temperatura máxima °C', $stats->temperatura_maxima]);
            fputcsv($output, ['Temperatura mínima °C', $stats->temperatura_minima]);
            fputcsv($output, ['Humedad promedio %', $stats->humedad_promedio]);
            fputcsv($output, ['Mediciones', $stats->cantidad_mediciones]);
            fputcsv($output, ['Alertas', $alertCount]);
            fclose($output);
        }, 'fenix-reporte.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    private function filters(Request $request): array
    {
        $validated = $request->validate([
            'from' => ['nullable', 'date'],
            'to' => ['nullable', 'date', 'after_or_equal:from'],
            'device_id' => ['nullable', 'integer', 'min:1'],
        ]);

        $end = isset($validated['to']) ? Carbon::parse($validated['to']) : now();
        $start = isset($validated['from']) ? Carbon::parse($validated['from']) : $end->copy()->subDay();

        return [$start, $end, $validated['device_id'] ?? null];
    }

    private function statistics(Carbon $start, Carbon $end, ?int $deviceId): object
    {
        return DB::table(FenixTables::expression('mediciones'))
            ->whereBetween('registrada_en', [$start, $end])
            ->when($deviceId, fn ($query) => $query->where('dispositivo_id', $deviceId))
            ->selectRaw('AVG(temperatura_c) as temperatura_promedio')
            ->selectRaw('MAX(temperatura_c) as temperatura_maxima')
            ->selectRaw('MIN(temperatura_c) as temperatura_minima')
            ->selectRaw('AVG(humedad_pct) as humedad_promedio')
            ->selectRaw('COUNT(*) as cantidad_mediciones')
            ->first();
    }
}
