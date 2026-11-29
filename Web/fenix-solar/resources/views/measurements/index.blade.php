@extends('layouts.app')

@section('title', 'Historial de mediciones')
@section('eyebrow', 'DATOS HISTÓRICOS')

@section('content')
    <div class="section-heading">
        <div><h2>Mediciones registradas</h2><p>Historial recibido desde los dispositivos conectados.</p></div>
        <a class="button secondary" href="{{ route('measurements.export', request()->query()) }}">↓ Exportar CSV</a>
    </div>
    <form method="GET" action="{{ route('measurements.index') }}" class="panel filter-panel">
        <label>Buscar<input type="search" name="q" value="{{ request('q') }}" placeholder="Nombre, código, origen o ID"></label>
        <label>Dispositivo<select name="device_id"><option value="">Todos</option>@foreach($devices as $device)<option value="{{ $device->id }}" @selected((string) request('device_id') === (string) $device->id)>{{ $device->nombre }}</option>@endforeach</select></label>
        <label>Desde<input type="datetime-local" name="from" value="{{ request('from') }}"></label>
        <label>Hasta<input type="datetime-local" name="to" value="{{ request('to') }}"></label>
        <label>Ordenar por<select name="sort"><option value="registrada_en" @selected(request('sort', 'registrada_en') === 'registrada_en')>Fecha</option><option value="id" @selected(request('sort') === 'id')>ID</option><option value="dispositivo" @selected(request('sort') === 'dispositivo')>Dispositivo</option><option value="temperatura_c" @selected(request('sort') === 'temperatura_c')>Temperatura</option><option value="humedad_pct" @selected(request('sort') === 'humedad_pct')>Humedad</option><option value="mq4_analogico" @selected(request('sort') === 'mq4_analogico')>MQ-4</option><option value="fuego_analogico" @selected(request('sort') === 'fuego_analogico')>Infrarrojo</option><option value="origen" @selected(request('sort') === 'origen')>Origen</option></select></label>
        <label>Dirección<select name="direction"><option value="desc" @selected(request('direction', 'desc') === 'desc')>Descendente</option><option value="asc" @selected(request('direction') === 'asc')>Ascendente</option></select></label>
        <button class="button primary" type="submit">Filtrar</button>
    </form>
    <div class="panel table-panel" data-measurements-table>
        <div class="table-responsive">
            <table>
                <thead><tr><th>ID</th><th>Dispositivo</th><th>Temperatura</th><th>Humedad</th><th>MQ-4 analógico</th><th>Gas</th><th>IR analógico</th><th>Posible fuego</th><th>Origen</th><th>Fecha y hora</th></tr></thead>
                <tbody>
                    @forelse($measurements as $measurement)
                        <tr>
                            <td class="muted">#{{ $measurement->id }}</td>
                            <td><strong>{{ $measurement->dispositivo }}</strong><small class="table-sub">{{ $measurement->codigo }}</small></td>
                            <td>{{ $measurement->temperatura_c !== null ? $measurement->temperatura_c.' °C' : 'Sin dato' }}</td>
                            <td>{{ $measurement->humedad_pct !== null ? $measurement->humedad_pct.' %' : 'Sin dato' }}</td>
                            <td>{{ $measurement->mq4_analogico ?? 'Sin dato' }}</td>
                            <td>{{ $measurement->gas_detectado === null ? 'Sin dato' : ((bool) $measurement->gas_detectado ? 'Detectado' : 'No detectado') }}</td>
                            <td>{{ $measurement->fuego_analogico ?? 'Sin dato' }}</td>
                            <td>{{ $measurement->fuego_detectado === null ? 'Sin dato' : ((bool) $measurement->fuego_detectado ? 'Detectado' : 'No detectado') }}</td>
                            <td><span class="tag">{{ $measurement->origen }}</span></td>
                            <td>{{ $measurement->registrada_en }}</td>
                        </tr>
                    @empty
                        <tr><td colspan="10" class="empty-row">Aún no hay mediciones para mostrar.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
        <div class="pagination-wrap">{{ $measurements->links() }}</div>
    </div>
@endsection
