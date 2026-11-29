@extends('layouts.app')

@section('title', 'Configuración')
@section('eyebrow', 'REGLAS DEL PROTOTIPO')

@section('content')
    <div class="section-heading"><div><h2>Umbrales e intervalo</h2><p>Los valores se guardan en PostgreSQL y rigen las alertas del prototipo.</p></div></div>
    <div class="disclaimer"><span>ⓘ</span><p>Estas reglas son configuraciones académicas ajustables; <strong>no representan límites oficiales ni certificación de seguridad contra incendios.</strong></p></div>
    <form method="POST" action="{{ route('settings.update') }}" class="panel settings-form">
        @csrf @method('PUT')
        <h3>Temperatura · °C</h3>
        <div class="form-grid three-columns">
            <label>Precaución<input type="number" step="0.1" min="-50" max="150" name="temp_caution" value="{{ old('temp_caution', $settings['temp_caution']) }}" required></label>
            <label>Advertencia<input type="number" step="0.1" min="-50" max="150" name="temp_warning" value="{{ old('temp_warning', $settings['temp_warning']) }}" required></label>
            <label>Crítico<input type="number" step="0.1" min="-50" max="150" name="temp_critical" value="{{ old('temp_critical', $settings['temp_critical']) }}" required></label>
        </div>
        <h3>Humedad relativa · %</h3>
        <div class="form-grid three-columns">
            <label>Humedad mínima<input type="number" step="0.1" min="0" max="100" name="humidity_min" value="{{ old('humidity_min', $settings['humidity_min']) }}" required></label>
            <label>Humedad máxima<input type="number" step="0.1" min="0" max="100" name="humidity_max" value="{{ old('humidity_max', $settings['humidity_max']) }}" required></label>
            <label>Actualización automática (segundos)<input type="number" min="3" max="300" name="refresh_interval" value="{{ old('refresh_interval', $settings['refresh_interval']) }}" required></label>
        </div>
        <div class="settings-actions"><span class="muted">La configuración se aplicará a las próximas mediciones.</span><button class="button primary" type="submit">Guardar configuración</button></div>
    </form>
@endsection
