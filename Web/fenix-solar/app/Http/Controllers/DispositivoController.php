<?php

namespace App\Http\Controllers;

use App\Support\FenixTables;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class DispositivoController extends Controller
{
    public function index(): View
    {
        $devices = DB::table(FenixTables::expression('dispositivos', 'd'))
            ->leftJoin(FenixTables::expression('mediciones', 'm'), 'm.dispositivo_id', '=', 'd.id')
            ->select([
                'd.id',
                'd.nombre',
                'd.codigo',
                'd.ubicacion',
                'd.estado',
                DB::raw('MAX(m.registrada_en) as ultima_comunicacion'),
            ])
            ->groupBy('d.id', 'd.nombre', 'd.codigo', 'd.ubicacion', 'd.estado')
            ->orderBy('d.nombre')
            ->get();

        return view('devices.index', compact('devices'));
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'nombre' => ['required', 'string', 'max:100'],
            'codigo' => ['required', 'string', 'max:50'],
            'ubicacion' => ['required', 'string', 'max:150'],
        ]);

        if (DB::table(FenixTables::expression('dispositivos'))->where('codigo', $data['codigo'])->exists()) {
            return back()
                ->withErrors(['codigo' => 'Ese código ya está registrado.'])
                ->withInput();
        }

        DB::table(FenixTables::expression('dispositivos'))->insert($data + [
            'estado' => 'activo',
            'creado_en' => now(),
        ]);

        return back()->with('success', 'Dispositivo creado.');
    }

    public function update(Request $request, int $id): RedirectResponse
    {
        $data = $request->validate([
            'nombre' => ['required', 'string', 'max:100'],
            'ubicacion' => ['required', 'string', 'max:150'],
            'estado' => ['required', Rule::in(['activo', 'inactivo', 'mantenimiento'])],
        ]);

        $updated = DB::table(FenixTables::expression('dispositivos'))
            ->where('id', $id)
            ->update($data);

        abort_unless($updated, 404);

        return back()->with('success', 'Dispositivo actualizado.');
    }
}
