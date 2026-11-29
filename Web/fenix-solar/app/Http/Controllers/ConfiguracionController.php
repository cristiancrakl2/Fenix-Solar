<?php

namespace App\Http\Controllers;

use App\Services\FenixSettings;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class ConfiguracionController extends Controller
{
    public function index(FenixSettings $settings): View
    {
        return view('settings.index', ['settings' => $settings->all()]);
    }

    public function update(Request $request, FenixSettings $settings): RedirectResponse
    {
        $data = $request->validate([
            'temp_caution' => ['required', 'numeric', 'between:-50,150'],
            'temp_warning' => ['required', 'numeric', 'between:-50,150', 'gte:temp_caution'],
            'temp_critical' => ['required', 'numeric', 'between:-50,150', 'gt:temp_warning'],
            'humidity_min' => ['required', 'numeric', 'between:0,100'],
            'humidity_max' => ['required', 'numeric', 'between:0,100', 'gt:humidity_min'],
            'refresh_interval' => ['required', 'integer', 'between:3,300'],
        ]);

        $settings->update($data);

        return back()->with('success', 'Configuración guardada.');
    }
}
