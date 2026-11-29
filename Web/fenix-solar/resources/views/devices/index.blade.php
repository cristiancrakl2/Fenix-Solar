@extends('layouts.app')

@section('title', 'Dispositivos')
@section('eyebrow', 'INVENTARIO IOT')

@section('content')
    <div class="section-heading"><div><h2>Dispositivos registrados</h2><p>Estado administrativo y última comunicación observada.</p></div></div>
    <div class="device-grid">
        @forelse($devices as $device)
            <article class="panel device-panel">
                <div class="panel-heading"><div><span class="device-code">{{ $device->codigo }}</span><h3>{{ $device->nombre }}</h3></div><span class="tag state-tag">{{ ucfirst($device->estado) }}</span></div>
                <p class="muted">{{ $device->ubicacion }}</p>
                <div class="device-last"><span>Última medición</span><strong>{{ $device->ultima_comunicacion ?? 'Sin mediciones' }}</strong></div>
                <form method="POST" action="{{ route('devices.update', $device->id) }}" class="form-grid device-edit">
                    @csrf @method('PUT')
                    <label>Nombre<input name="nombre" value="{{ $device->nombre }}" maxlength="100" required></label>
                    <label>Ubicación<input name="ubicacion" value="{{ $device->ubicacion }}" maxlength="150" required></label>
                    <label>Estado<select name="estado"><option value="activo" @selected($device->estado === 'activo')>Activo</option><option value="inactivo" @selected($device->estado === 'inactivo')>Inactivo</option><option value="mantenimiento" @selected($device->estado === 'mantenimiento')>Mantenimiento</option></select></label>
                    <button class="button small" type="submit">Guardar cambios</button>
                </form>
                <a class="text-link" href="{{ route('measurements.index', ['device_id' => $device->id]) }}">Ver historial del dispositivo →</a>
            </article>
        @empty
            <div class="panel empty-row">No hay dispositivos registrados.</div>
        @endforelse
    </div>
    <article class="panel form-panel">
        <div class="panel-heading"><div><h3>Agregar dispositivo</h3><p>El código debe coincidir con el enviado por la API IoT.</p></div></div>
        <form method="POST" action="{{ route('devices.store') }}" class="form-grid">
            @csrf
            <label>Nombre<input name="nombre" maxlength="100" required></label>
            <label>Código único<input name="codigo" maxlength="50" required></label>
            <label>Ubicación<input name="ubicacion" maxlength="150" required></label>
            <button class="button primary" type="submit">Crear dispositivo</button>
        </form>
    </article>
@endsection
