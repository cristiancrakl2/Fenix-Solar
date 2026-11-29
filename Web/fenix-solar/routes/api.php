<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\MedicionController;

Route::post('/mediciones', [MedicionController::class, 'guardar']);