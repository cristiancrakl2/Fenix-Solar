# FÉNIX SOLAR

Panel web de monitoreo ambiental para el prototipo académico Arduino + DHT11, MQ-4 y sensor infrarrojo. El sistema muestra mediciones almacenadas en PostgreSQL, historial, gráficas, alertas, dispositivos y reportes CSV.

> Este prototipo no es un sistema certificado de protección contra incendios ni de fugas de gas. El MQ-4 no entrega ppm calibradas y está orientado principalmente a metano/gas natural; el sensor infrarrojo señala una posible llama. Los sensores y umbrales demostrativos no sustituyen detectores ni sistemas certificados.

## Requisitos

- PHP 8.2 o superior y Composer.
- Node.js y npm para compilar los recursos web.
- PostgreSQL y el `.env` local existente del proyecto Laravel.
- Arduino conectado al puerto COM8 y Python con las dependencias del puente instaladas.

No reemplaces el `.env` existente ni ejecutes `migrate:fresh`. La conexión PostgreSQL del proyecto utiliza el esquema `"fenix-solar"`; las migraciones conservan la configuración y las mediciones existentes y añaden las columnas de sensores nuevas.

## Inicio

Desde PowerShell:

```powershell
Set-Location 'C:\Proyecto\Fenix-Solar\Web\fenix-solar'
npm.cmd install
npm.cmd run build
php artisan serve --host=127.0.0.1 --port=8000
```

En otra terminal, desde la raíz del proyecto:

```powershell
Set-Location 'C:\Proyecto\Fenix-Solar'
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe conectar_arduino.py
```

El puente conserva COM8, 9600 baudios y `http://127.0.0.1:8000/api/mediciones`. Deja el Arduino encendido y conectado para que aparezcan mediciones reales.

Conexiones del sketch `Zumbador-SensorHumedad-Json.ino` (Arduino Uno):

- DHT11 DATA → D2; zumbador → D8.
- MQ-4 AO → A0 y DO → D4.
- Sensor infrarrojo AO → A1 y DO → D5.
- Alimentación y tierra según las etiquetas de cada módulo; comparte GND con el Arduino.

Instala el sketch, ejecuta `php artisan migrate` una sola vez desde `Web\fenix-solar` y luego inicia el puente. Las salidas digitales se interpretan como detección activa en LOW. El historial y el panel muestran los valores analógicos brutos (0–1023), no concentraciones de gas ni una confirmación certificada de incendio.

## Primer acceso

El panel no ofrece registro público. Si no hay una cuenta en la tabla `users`, crea una desde la consola local; la contraseña se solicita de forma oculta y debe tener al menos 12 caracteres:

```powershell
Set-Location 'C:\Proyecto\Fenix-Solar\Web\fenix-solar'
php artisan fenix:admin
```

Abre `http://127.0.0.1:8000/login` e inicia sesión con esa cuenta. Las secciones web y sus operaciones de escritura requieren autenticación; el endpoint de ingestión conserva compatibilidad con el programa Python.

## Datos y configuración

- El endpoint de ingestión es `POST /api/mediciones`; recibe `codigo`, temperatura/humedad y las lecturas analógicas, digitales y los indicadores de detección de MQ-4 e infrarrojo. Temperatura y humedad pueden ser nulas si falla el DHT11, siempre que se reciba al menos una lectura válida de otro sensor. Devuelve HTTP 201 cuando guarda una lectura.
- El dispositivo `FENIX-001` debe existir y estar `activo` en `dispositivos`; el SQL inicial lo inserta si no existe.
- Las consultas de la aplicación usan el esquema `"fenix-solar"` explícitamente en PostgreSQL.
- Laravel usa `APP_TIMEZONE=America/Bogota` por defecto, alineado con la zona horaria de la sesión PostgreSQL para guardar las marcas de tiempo locales correctamente.
- Las alertas se crean a partir de las lecturas, se deduplican por dispositivo y tipo mientras sigan abiertas, y se resuelven cuando la condición deja de cumplirse.
- Las alertas MQ-4 e infrarrojas se generan según la salida digital de cada módulo; sus umbrales físicos se ajustan en los módulos y no equivalen a límites certificados.
- Los umbrales y el intervalo de actualización se guardan en `configuraciones`; se pueden cambiar desde **Configuración**.
- La disponibilidad se calcula usando la última medición reciente y no sustituye el estado administrativo del dispositivo.
- Las exportaciones disponibles son CSV. PDF no está incluido porque el proyecto no tenía una dependencia de generación PDF.

## Verificación

```powershell
Set-Location 'C:\Proyecto\Fenix-Solar\Web\fenix-solar'
php artisan test
php artisan route:list
```

Comprueba también `/up`, revisa que el panel muestre una hora reciente y confirma que nuevas filas aparezcan en `"fenix-solar".mediciones`. No se generan mediciones ficticias.

- Tener en cuenta para ingresar 
correo: emilypicon@gmail.com
contraseña: 123456789101112