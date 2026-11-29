<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>@yield('title', 'Fénix Solar') · FÉNIX SOLAR</title>
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body>
    <div class="app-shell">
        <aside class="sidebar">
            <a class="brand" href="{{ route('dashboard') }}">
                <span class="brand-mark">F</span>
                <span><strong>FÉNIX</strong><small>SOLAR · MONITOREO</small></span>
            </a>
            <div class="nav-label">SISTEMA</div>
            <nav class="main-nav" aria-label="Navegación principal">
                <a class="{{ request()->routeIs('dashboard') ? 'active' : '' }}" href="{{ route('dashboard') }}"><span>◫</span> Panel principal</a>
                <a href="{{ route('dashboard') }}#grafica-temperatura"><span>⌁</span> Tiempo real</a>
                <a class="{{ request()->routeIs('devices.*') ? 'active' : '' }}" href="{{ route('devices.index') }}"><span>⌘</span> Dispositivos</a>
                <a class="{{ request()->routeIs('measurements.*') ? 'active' : '' }}" href="{{ route('measurements.index') }}"><span>▤</span> Mediciones</a>
                <a class="{{ request()->routeIs('alerts.*') ? 'active' : '' }}" href="{{ route('alerts.index') }}"><span>◇</span> Centro de alertas</a>
                <a class="{{ request()->routeIs('reports.*') ? 'active' : '' }}" href="{{ route('reports.index') }}"><span>▥</span> Reportes</a>
                <a class="{{ request()->routeIs('settings.*') ? 'active' : '' }}" href="{{ route('settings.index') }}"><span>⚙</span> Configuración</a>
            </nav>
            <div class="sidebar-bottom">
                <div class="prototype-note"><span class="note-icon">i</span><span>Prototipo académico.<br>No es un sistema certificado de protección contra incendios.</span></div>
                <div class="user-row">
                    <span class="avatar">{{ mb_strtoupper(mb_substr(auth()->user()->name, 0, 1)) }}</span>
                    <span class="user-meta"><strong>{{ auth()->user()->name }}</strong><small>Sesión autorizada</small></span>
                    <form method="POST" action="{{ route('logout') }}">@csrf<button class="logout-button" type="submit" title="Cerrar sesión" aria-label="Cerrar sesión">↗</button></form>
                </div>
            </div>
        </aside>
        <main class="main-area">
            <header class="topbar">
                <div>
                    <div class="eyebrow">FÉNIX SOLAR <span>/</span> {{ mb_strtoupper($__env->yieldContent('eyebrow', 'MONITOREO')) }}</div>
                    <h1>@yield('title', 'Panel principal')</h1>
                </div>
                <div class="topbar-meta">
                    @if(isset($summary))
                        <span class="connection-pill {{ ($summary['connection'] ?? '') === 'conectado' ? 'online' : 'offline' }}" data-header-connection><i></i>{{ ($summary['connection'] ?? '') === 'conectado' ? 'En línea' : 'Sin datos recientes' }}</span>
                    @endif
                    <span class="clock" data-clock></span>
                </div>
            </header>
            <section class="page-content">
                @if(session('success'))
                    <div class="flash success" role="status">{{ session('success') }}</div>
                @endif
                @if($errors->any())
                    <div class="flash error" role="alert">
                        <strong>Revisa los datos ingresados.</strong>
                        <ul>@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
                    </div>
                @endif
                @yield('content')
            </section>
        </main>
    </div>
</body>
</html>
