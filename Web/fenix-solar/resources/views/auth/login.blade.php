<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Iniciar sesión · FÉNIX SOLAR</title>
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="login-page">
    <main class="login-card">
        <a class="brand login-brand" href="{{ route('login') }}">
            <span class="brand-mark">F</span>
            <span><strong>FÉNIX</strong><small>SOLAR · MONITOREO</small></span>
        </a>
        <p class="eyebrow">ACCESO AUTORIZADO</p>
        <h1>Bienvenido</h1>
        <p class="muted">Ingresa con una cuenta existente del sistema.</p>
        @if($errors->any())
            <div class="flash error" role="alert">{{ $errors->first() }}</div>
        @endif
        <form method="POST" action="{{ route('login.store') }}" class="form-stack">
            @csrf
            <label>Correo electrónico<input type="email" name="email" value="{{ old('email') }}" autocomplete="username" required></label>
            <label>Contraseña<input type="password" name="password" autocomplete="current-password" required></label>
            <label class="checkbox-label"><input type="checkbox" name="remember" value="1"> Mantener sesión iniciada</label>
            <button class="button primary full-width" type="submit">Iniciar sesión <span>→</span></button>
        </form>
        <p class="login-foot">Si aún no existe una cuenta, un administrador puede crearla con <code>php artisan fenix:admin</code>.</p>
        <p class="login-foot">FÉNIX SOLAR · Plataforma académica de monitoreo ambiental</p>
    </main>
</body>
</html>
