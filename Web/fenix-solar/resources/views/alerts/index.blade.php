@extends('layouts.app')

@section('title', 'Centro de alertas')
@section('eyebrow', 'EVENTOS AMBIENTALES')

@section('content')
    <div class="section-heading"><div><h2>Alertas y revisiones</h2><p>Las alertas se crean a partir de reglas académicas configuradas.</p></div></div>
    <form method="GET" class="panel filter-panel compact-filter">
        <label>Estado<select name="estado"><option value="">Todos</option>@foreach(['activa' => 'Activa', 'revisada' => 'Revisada', 'resuelta' => 'Resuelta'] as $value => $label)<option value="{{ $value }}" @selected(request('estado') === $value)>{{ $label }}</option>@endforeach</select></label>
        <label>Nivel<select name="nivel"><option value="">Todos</option>@foreach(['informativa' => 'Informativa', 'advertencia' => 'Advertencia', 'critica' => 'Crítica'] as $value => $label)<option value="{{ $value }}" @selected(request('nivel') === $value)>{{ $label }}</option>@endforeach</select></label>
        <button class="button primary" type="submit">Aplicar filtros</button>
    </form>
    <div class="panel table-panel" data-live-table>
        <div class="table-responsive"><table>
            <thead><tr><th>Nivel</th><th>Evento</th><th>Dispositivo</th><th>Fecha</th><th>Estado</th><th>Acción</th></tr></thead>
            <tbody>
                @forelse($alerts as $alert)
                    <tr>
                        <td><span class="severity severity-{{ $alert->nivel }}">{{ ucfirst($alert->nivel) }}</span></td>
                        <td><strong>{{ ucfirst($alert->tipo) }}</strong><small class="table-sub">{{ $alert->mensaje }}</small></td>
                        <td>{{ $alert->dispositivo }}<small class="table-sub">{{ $alert->codigo_dispositivo }}</small></td>
                        <td>{{ $alert->creada_en }}@if($alert->resuelta_en)<small class="table-sub">Resuelta: {{ $alert->resuelta_en }}</small>@endif</td>
                        <td><span class="tag">{{ ucfirst($alert->estado) }}</span></td>
                        <td>
                            @if($alert->estado === 'activa')
                                <form method="POST" action="{{ route('alerts.update', $alert->id, false) }}">@csrf @method('PATCH')<input type="hidden" name="estado" value="revisada"><button class="button small" type="submit">Marcar revisada</button></form>
                            @endif
                            @if(in_array($alert->estado, ['activa', 'revisada'], true))
                                <form method="POST" action="{{ route('alerts.update', $alert->id, false) }}">@csrf @method('PATCH')<input type="hidden" name="estado" value="resuelta"><button class="button text-button" type="submit">Resolver</button></form>
                            @endif
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="6" class="empty-row">No hay alertas que coincidan con el filtro.</td></tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="pagination-wrap">{{ $alerts->links() }}</div>
    </div>
@endsection
