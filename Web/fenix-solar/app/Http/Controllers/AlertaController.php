<?php

namespace App\Http\Controllers;

use App\Support\FenixTables;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class AlertaController extends Controller
{
    public function index(Request $request): View
    {
        $request->validate([
            'estado' => ['nullable', Rule::in(['activa', 'revisada', 'resuelta'])],
            'nivel' => ['nullable', Rule::in(['informativa', 'advertencia', 'critica'])],
        ]);

        $query = DB::table(FenixTables::expression('alertas', 'a'))
            ->join(FenixTables::expression('dispositivos', 'd'), 'd.id', '=', 'a.dispositivo_id')
            ->select([
                'a.id',
                'a.tipo',
                'a.nivel',
                'a.mensaje',
                'a.estado',
                'a.creada_en',
                'a.resuelta_en',
                'd.nombre as dispositivo',
                'd.codigo as codigo_dispositivo',
            ])
            ->orderByDesc('a.creada_en');

        if ($request->filled('estado')) {
            $query->where('a.estado', $request->query('estado'));
        }

        if ($request->filled('nivel')) {
            $query->where('a.nivel', $request->query('nivel'));
        }

        $alerts = $query->paginate(15)->withQueryString();

        return view('alerts.index', compact('alerts'));
    }

    public function update(Request $request, int $id): RedirectResponse
    {
        $data = $request->validate([
            'estado' => ['required', Rule::in(['revisada', 'resuelta'])],
        ]);

        $attributes = ['estado' => $data['estado']];

        if ($data['estado'] === 'resuelta') {
            $attributes['resuelta_en'] = now();
        }

        $updated = DB::table(FenixTables::expression('alertas'))
            ->where('id', $id)
            ->update($attributes);

        abort_unless($updated, 404);

        return back()->with('success', 'Estado de alerta actualizado.');
    }
}
