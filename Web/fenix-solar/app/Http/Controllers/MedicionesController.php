<?php

namespace App\Http\Controllers;

use App\Support\FenixTables;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;
use Symfony\Component\HttpFoundation\StreamedResponse;

class MedicionesController extends Controller
{
    public function index(Request $request): View
    {
        $validated = $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'device_id' => ['nullable', 'integer', 'min:1'],
            'from' => ['nullable', 'date'],
            'to' => ['nullable', 'date', 'after_or_equal:from'],
            'sort' => ['nullable', 'in:id,dispositivo,temperatura_c,humedad_pct,mq4_analogico,fuego_analogico,origen,registrada_en'],
            'direction' => ['nullable', 'in:asc,desc'],
        ]);

        $query = $this->query($validated);
        $measurements = $query->paginate(20)->withQueryString();
        $devices = DB::table(FenixTables::expression('dispositivos'))
            ->orderBy('nombre')
            ->get(['id', 'nombre', 'codigo']);

        return view('measurements.index', compact('measurements', 'devices'));
    }

    public function export(Request $request): StreamedResponse
    {
        $validated = $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'device_id' => ['nullable', 'integer', 'min:1'],
            'from' => ['nullable', 'date'],
            'to' => ['nullable', 'date', 'after_or_equal:from'],
            'sort' => ['nullable', 'in:id,dispositivo,temperatura_c,humedad_pct,mq4_analogico,fuego_analogico,origen,registrada_en'],
            'direction' => ['nullable', 'in:asc,desc'],
        ]);

        $query = $this->query($validated);

        return response()->streamDownload(function () use ($query): void {
            $output = fopen('php://output', 'w');
            fwrite($output, "\xEF\xBB\xBF");
            fputcsv($output, [
                'ID',
                'Dispositivo',
                'Código',
                'Temperatura °C',
                'Humedad %',
                'MQ-4 analógico',
                'Gas detectado',
                'IR analógico',
                'Fuego detectado',
                'Origen',
                'Fecha y hora',
            ]);

            foreach ($query->cursor() as $row) {
                fputcsv($output, [
                    $row->id,
                    $this->safeCsvText($row->dispositivo),
                    $this->safeCsvText($row->codigo),
                    $row->temperatura_c,
                    $row->humedad_pct,
                    $row->mq4_analogico,
                    $row->gas_detectado,
                    $row->fuego_analogico,
                    $row->fuego_detectado,
                    $this->safeCsvText($row->origen),
                    $row->registrada_en,
                ]);
            }

            fclose($output);
        }, 'fenix-mediciones.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    private function query(array $filters)
    {
        $query = DB::table(FenixTables::expression('mediciones', 'm'))
            ->join(FenixTables::expression('dispositivos', 'd'), 'd.id', '=', 'm.dispositivo_id')
            ->select([
                'm.id',
                'd.nombre as dispositivo',
                'd.codigo',
                'm.temperatura_c',
                'm.humedad_pct',
                'm.mq4_analogico',
                'm.mq4_digital',
                'm.gas_detectado',
                'm.fuego_analogico',
                'm.fuego_digital',
                'm.fuego_detectado',
                'm.origen',
                'm.registrada_en',
            ]);
        if (! empty($filters['device_id'])) {
            $query->where('m.dispositivo_id', $filters['device_id']);
        }

        if (! empty($filters['from'])) {
            $query->where('m.registrada_en', '>=', $filters['from']);
        }

        if (! empty($filters['to'])) {
            $query->where('m.registrada_en', '<=', $filters['to']);
        }

        if (! empty($filters['q'])) {
            $search = mb_strtolower($filters['q']);
            $query->where(function ($builder) use ($search): void {
                $builder->whereRaw('LOWER(d.nombre) LIKE ?', ['%'.$search.'%'])
                    ->orWhereRaw('LOWER(d.codigo) LIKE ?', ['%'.$search.'%'])
                    ->orWhereRaw('LOWER(m.origen) LIKE ?', ['%'.$search.'%'])
                    ->orWhereRaw('CAST(m.id AS TEXT) LIKE ?', ['%'.$search.'%']);
            });
        }

        $sortColumn = match ($filters['sort'] ?? 'registrada_en') {
            'dispositivo' => 'd.nombre',
            'id' => 'm.id',
            'temperatura_c' => 'm.temperatura_c',
            'humedad_pct' => 'm.humedad_pct',
            'mq4_analogico' => 'm.mq4_analogico',
            'fuego_analogico' => 'm.fuego_analogico',
            'origen' => 'm.origen',
            default => 'm.registrada_en',
        };

        return $query->orderBy($sortColumn, $filters['direction'] ?? 'desc');
    }

    private function safeCsvText(string $value): string
    {
        return preg_match('/^\s*[=+\-@]/u', $value) === 1 ? "'".$value : $value;
    }
}
