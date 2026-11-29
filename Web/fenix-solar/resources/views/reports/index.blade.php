@extends('layouts.app')

@section('title', 'Reportes')
@section('eyebrow', 'ANÁLISIS DE DATOS')

@section('content')
    <div class="section-heading"><div><h2>Resumen del período</h2><p>Estadísticas calculadas a partir de mediciones almacenadas.</p></div><a class="button secondary" href="{{ route('reports.export', request()->query()) }}">↓ Descargar CSV</a></div>
    <form method="GET" action="{{ route('reports.index') }}" class="panel filter-panel">
        <label>Desde<input type="datetime-local" name="from" value="{{ request('from', $start->format('Y-m-d\TH:i')) }}"></label>
        <label>Hasta<input type="datetime-local" name="to" value="{{ request('to', $end->format('Y-m-d\TH:i')) }}"></label>
        <label>Dispositivo<select name="device_id"><option value="">Todos</option>@foreach($devices as $device)<option value="{{ $device->id }}" @selected((string) $deviceId === (string) $device->id)>{{ $device->nombre }}</option>@endforeach</select></label>
        <button class="button primary" type="submit">Generar reporte</button>
    </form>
    <div class="report-period"><span>PERÍODO CONSULTADO</span><strong>{{ $start->format('d/m/Y H:i') }} — {{ $end->format('d/m/Y H:i') }}</strong></div>
    <div class="metric-grid report-grid">
        <article class="metric-card accent-orange"><span class="metric-label">TEMPERATURA PROMEDIO</span><div class="metric-value"><strong>{{ $stats->temperatura_promedio !== null ? number_format((float) $stats->temperatura_promedio, 1) : '—' }}</strong><small>°C</small></div></article>
        <article class="metric-card accent-alert"><span class="metric-label">TEMPERATURA MÁXIMA</span><div class="metric-value"><strong>{{ $stats->temperatura_maxima ?? '—' }}</strong><small>°C</small></div></article>
        <article class="metric-card accent-blue"><span class="metric-label">TEMPERATURA MÍNIMA</span><div class="metric-value"><strong>{{ $stats->temperatura_minima ?? '—' }}</strong><small>°C</small></div></article>
        <article class="metric-card accent-blue"><span class="metric-label">HUMEDAD PROMEDIO</span><div class="metric-value"><strong>{{ $stats->humedad_promedio !== null ? number_format((float) $stats->humedad_promedio, 1) : '—' }}</strong><small>%</small></div></article>
        <article class="metric-card accent-green"><span class="metric-label">MEDICIONES</span><div class="metric-value"><strong>{{ $stats->cantidad_mediciones }}</strong></div></article>
        <article class="metric-card accent-alert"><span class="metric-label">ALERTAS CREADAS</span><div class="metric-value"><strong>{{ $alertCount }}</strong></div></article>
    </div>
    @if((int) $stats->cantidad_mediciones === 0)
        <div class="empty-notice">No hay mediciones en este período; el reporte se actualizará cuando se reciban lecturas.</div>
    @endif
@endsection
