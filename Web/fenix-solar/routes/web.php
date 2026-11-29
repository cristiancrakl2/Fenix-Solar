<?php

use App\Http\Controllers\AlertaController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\ConfiguracionController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\DispositivoController;
use App\Http\Controllers\MedicionesController;
use App\Http\Controllers\ReporteController;
use Illuminate\Support\Facades\Route;

Route::middleware('guest')->group(function (): void {
    Route::get('/login', [AuthController::class, 'create'])->name('login');
    Route::post('/login', [AuthController::class, 'store'])->middleware('throttle:5,1')->name('login.store');
});

Route::middleware('auth')->group(function (): void {
    Route::post('/logout', [AuthController::class, 'destroy'])->name('logout');

    Route::get('/', [DashboardController::class, 'index'])->name('dashboard');
    Route::get('/dashboard/summary', [DashboardController::class, 'summaryJson'])->name('dashboard.summary');
    Route::get('/dashboard/chart', [DashboardController::class, 'chartData'])->name('dashboard.chart');

    Route::get('/mediciones', [MedicionesController::class, 'index'])->name('measurements.index');
    Route::get('/mediciones/exportar', [MedicionesController::class, 'export'])->name('measurements.export');

    Route::get('/dispositivos', [DispositivoController::class, 'index'])->name('devices.index');
    Route::post('/dispositivos', [DispositivoController::class, 'store'])->name('devices.store');
    Route::put('/dispositivos/{id}', [DispositivoController::class, 'update'])->whereNumber('id')->name('devices.update');

    Route::get('/alertas', [AlertaController::class, 'index'])->name('alerts.index');
    Route::patch('/alertas/{id}', [AlertaController::class, 'update'])->whereNumber('id')->name('alerts.update');

    Route::get('/reportes', [ReporteController::class, 'index'])->name('reports.index');
    Route::get('/reportes/exportar', [ReporteController::class, 'export'])->name('reports.export');

    Route::get('/configuracion', [ConfiguracionController::class, 'index'])->name('settings.index');
    Route::put('/configuracion', [ConfiguracionController::class, 'update'])->name('settings.update');
});
