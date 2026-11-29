@extends('layouts.app')

@section('title', 'Panel principal')
@section('eyebrow', 'VISTA GENERAL')

@section('content')
    <div
        class="dashboard-root"
        data-dashboard-root
        data-summary-url="{{ route('dashboard.summary', ['device_id' => $deviceId], false) }}"
        data-chart-url="{{ route('dashboard.chart', [], false) }}"
        data-device-id="{{ $deviceId }}"
        data-refresh-interval="{{ $settings['refresh_interval'] }}"
    >
        <div class="section-heading">
            <div>
                <h2>Monitoreo ambiental</h2>
                <p>Lecturas reales recibidas desde el dispositivo.</p>
            </div>
            <form method="GET" action="{{ route('dashboard') }}" class="inline-filter">
                <label for="device-select">Dispositivo</label>
                <select id="device-select" name="device_id" onchange="this.form.submit()">
                    @forelse($devices as $device)
                        <option value="{{ $device->id }}" @selected((int) $device->id === (int) $deviceId)>{{ $device->nombre }} · {{ $device->codigo }}</option>
                    @empty
                        <option value="">No hay dispositivos</option>
                    @endforelse
                </select>
            </form>
        </div>

        <div class="metric-grid">
            <article class="metric-card accent-orange">
                <div class="metric-top"><span class="metric-icon">°</span><span class="metric-label">TEMPERATURA ACTUAL</span><span class="status-dot {{ ($summary['environment'] ?? '') === 'normal' ? 'green' : 'amber' }}"></span></div>
                <div class="metric-value"><strong data-temperature>{{ $summary['latest']->temperatura_c ?? '—' }}</strong><small>°C</small></div>
                <div class="metric-foot"><span data-temperature-trend>@if($summary['temperature_trend'] !== null){{ $summary['temperature_trend'] > 0 ? '+' : '' }}{{ $summary['temperature_trend'] }} °C vs. lectura anterior @else Sin tendencia disponible @endif</span><span data-last-reading>{{ $summary['latest']->registrada_en ?? 'Sin mediciones' }}</span></div>
            </article>
            <article class="metric-card accent-blue">
                <div class="metric-top"><span class="metric-icon">%</span><span class="metric-label">HUMEDAD RELATIVA</span><span class="status-dot blue"></span></div>
                <div class="metric-value"><strong data-humidity>{{ $summary['latest']->humedad_pct ?? '—' }}</strong><small>%</small></div>
                <div class="metric-foot"><span>Sensor ambiental DHT11</span><span data-humidity-time>{{ $summary['latest']->registrada_en ?? 'Esperando medición' }}</span></div>
            </article>
            <article class="metric-card accent-alert">
                <div class="metric-top"><span class="metric-icon">G</span><span class="metric-label">MQ-4 · GAS</span><span class="status-dot amber"></span></div>
                <div class="metric-value"><strong data-mq4-value>{{ $summary['latest']->mq4_analogico ?? '—' }}</strong><small>/ 1023</small></div>
                <div class="metric-foot"><span>Lectura analógica</span><b data-gas-status>@if(($summary['latest']->gas_detectado ?? null) === null)Sin dato @elseif((bool) $summary['latest']->gas_detectado)Detectado @else Sin detección @endif</b></div>
            </article>
            <article class="metric-card accent-alert">
                <div class="metric-top"><span class="metric-icon">IR</span><span class="metric-label">SENSOR INFRARROJO</span><span class="status-dot amber"></span></div>
                <div class="metric-value"><strong data-fire-value>{{ $summary['latest']->fuego_analogico ?? '—' }}</strong><small>/ 1023</small></div>
                <div class="metric-foot"><span>Lectura analógica</span><b data-fire-status>@if(($summary['latest']->fuego_detectado ?? null) === null)Sin dato @elseif((bool) $summary['latest']->fuego_detectado)Detectado @else Sin detección @endif</b></div>
            </article>
            <article class="metric-card accent-green">
                <div class="metric-top"><span class="metric-icon">⌘</span><span class="metric-label">DISPOSITIVO</span><span class="status-dot {{ ($summary['device']->estado ?? '') === 'activo' ? 'green' : 'amber' }}"></span></div>
                <div class="device-card-name" data-device-name>{{ $summary['device']->nombre ?? 'Sin dispositivo configurado' }}</div>
                <div class="device-details"><span>{{ $summary['device']->codigo ?? '—' }}</span><span>{{ $summary['device']->ubicacion ?? 'Sin ubicación' }}</span></div>
                <div class="metric-foot"><span>Estado administrativo: <b data-admin-device-state>{{ $summary['device']->estado ?? '—' }}</b></span><span>Conexión: <b data-connection>{{ str_replace('_', ' ', $summary['connection']) }}</b></span></div>
            </article>
            <article class="metric-card accent-alert">
                <div class="metric-top"><span class="metric-icon">◇</span><span class="metric-label">ESTADO AMBIENTAL</span></div>
                <div class="environment-state state-{{ $summary['environment'] }}" data-environment>{{ ucfirst(str_replace('_', ' ', $summary['environment'])) }}</div>
                <div class="metric-foot"><span>Alertas abiertas</span><a href="{{ route('alerts.index', ['estado' => 'activa']) }}"><b data-alert-count>{{ $summary['active_alerts'] }}</b> consultar →</a></div>
            </article>
        </div>

        <div class="disclaimer">
            <span>ⓘ</span>
            <p>Lecturas y umbrales de demostración académica, no certificados para seguridad. El MQ-4 no mide ppm sin calibración y está orientado a metano; el sensor IR indica una posible llama. <strong>No sustituyen detectores ni sistemas de alarma certificados.</strong></p>
        </div>

        <div class="section-heading chart-heading" id="grafica-temperatura">
            <div><h2>Tendencia de mediciones</h2><p>Datos históricos consultados desde PostgreSQL.</p></div>
            <div class="chart-filters">
                <select data-period aria-label="Período de la gráfica">
                    <option value="15m">Últimos 15 minutos</option>
                    <option value="1h">Última hora</option>
                    <option value="24h" @selected(($period ?? '24h') === '24h')>Últimas 24 horas</option>
                    <option value="7d">Últimos 7 días</option>
                    <option value="custom">Rango personalizado</option>
                </select>
                <span class="custom-range" data-custom-range hidden>
                    <input type="datetime-local" data-from aria-label="Desde">
                    <input type="datetime-local" data-to aria-label="Hasta">
                    <button class="button small" type="button" data-apply-range>Aplicar</button>
                </span>
            </div>
        </div>
        <div class="chart-grid">
            <article class="panel chart-panel">
                <div class="panel-heading"><div><h3>Temperatura</h3><span class="chart-unit">°C</span></div><span class="legend"><i class="legend-orange"></i> Temperatura</span></div>
                <div class="chart-wrap"><canvas data-temperature-chart aria-label="Gráfica de temperatura"></canvas><div class="chart-empty" data-chart-empty hidden>No hay mediciones para este período.</div></div>
            </article>
            <article class="panel chart-panel">
                <div class="panel-heading"><div><h3>Humedad</h3><span class="chart-unit">%</span></div><span class="legend"><i class="legend-blue"></i> Humedad</span></div>
                <div class="chart-wrap"><canvas data-humidity-chart aria-label="Gráfica de humedad"></canvas><div class="chart-empty" data-chart-empty hidden>No hay mediciones para este período.</div></div>
            </article>
        </div>
        <div class="refresh-note"><span class="pulse-dot"></span> Actualización automática cada {{ $settings['refresh_interval'] }} segundos <span data-updated-at></span></div>
    </div>
@endsection
