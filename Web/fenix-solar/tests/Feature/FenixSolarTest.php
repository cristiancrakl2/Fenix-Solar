<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class FenixSolarTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->withoutVite();

        Schema::create('dispositivos', function ($table): void {
            $table->bigIncrements('id');
            $table->string('nombre', 100);
            $table->string('codigo', 50)->unique();
            $table->string('ubicacion', 150);
            $table->string('estado', 20);
            $table->timestamp('creado_en')->useCurrent();
        });

        Schema::create('mediciones', function ($table): void {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('dispositivo_id');
            $table->decimal('temperatura_c', 5, 2)->nullable();
            $table->decimal('humedad_pct', 5, 2)->nullable();
            $table->integer('humo_valor')->nullable();
            $table->unsignedSmallInteger('mq4_analogico')->nullable();
            $table->unsignedTinyInteger('mq4_digital')->nullable();
            $table->boolean('gas_detectado')->nullable();
            $table->unsignedSmallInteger('fuego_analogico')->nullable();
            $table->unsignedTinyInteger('fuego_digital')->nullable();
            $table->boolean('fuego_detectado')->nullable();
            $table->string('origen', 30)->default('arduino');
            $table->timestamp('registrada_en')->useCurrent();
        });

        Schema::create('alertas', function ($table): void {
            $table->bigIncrements('id');
            $table->unsignedBigInteger('dispositivo_id');
            $table->unsignedBigInteger('medicion_id')->nullable();
            $table->string('tipo', 40);
            $table->string('nivel', 20);
            $table->text('mensaje');
            $table->string('estado', 20);
            $table->timestamp('creada_en')->useCurrent();
            $table->timestamp('resuelta_en')->nullable();
        });
    }

    public function test_sensor_api_saves_a_measurement_and_creates_an_alert_once(): void
    {
        $deviceId = $this->createDevice();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => 36,
            'humedad' => 50,
        ])->assertCreated();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => 37,
            'humedad' => 50,
        ])->assertCreated();

        $this->assertSame(2, DB::table('mediciones')->count());
        $this->assertSame(1, DB::table('alertas')
            ->where('dispositivo_id', $deviceId)
            ->where('tipo', 'temperatura')
            ->where('estado', 'activa')
            ->count());
    }

    public function test_a_safe_measurement_recovers_an_open_temperature_alert(): void
    {
        $this->createDevice();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => 36,
            'humedad' => 50,
            'gas_detectado' => true,
            'fuego_detectado' => true,
        ])->assertCreated();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => 24,
            'humedad' => 50,
        ])->assertCreated();

        $this->assertDatabaseHas('alertas', [
            'tipo' => 'temperatura',
            'estado' => 'resuelta',
        ]);
        $this->assertDatabaseHas('alertas', ['tipo' => 'gas_metano', 'estado' => 'activa']);
        $this->assertDatabaseHas('alertas', ['tipo' => 'fuego_infrarrojo', 'estado' => 'activa']);
    }

    public function test_missing_dht_readings_do_not_resolve_temperature_or_humidity_alerts(): void
    {
        $this->createDevice();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => 36,
            'humedad' => 10,
        ])->assertCreated();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => null,
            'humedad' => null,
            'mq4_analogico' => 200,
            'fuego_analogico' => 800,
            'gas_detectado' => false,
            'fuego_detectado' => false,
        ])->assertCreated();

        $this->assertDatabaseHas('alertas', ['tipo' => 'temperatura', 'estado' => 'activa']);
        $this->assertDatabaseHas('alertas', ['tipo' => 'humedad', 'estado' => 'activa']);
    }

    public function test_gas_and_fire_readings_are_saved_and_open_critical_alerts_without_dht_data(): void
    {
        $this->createDevice();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => null,
            'humedad' => null,
            'mq4_analogico' => 730,
            'mq4_digital' => 0,
            'gas_detectado' => true,
            'fuego_analogico' => 180,
            'fuego_digital' => 0,
            'fuego_detectado' => true,
        ])->assertCreated();

        $this->assertDatabaseHas('mediciones', [
            'temperatura_c' => null,
            'humedad_pct' => null,
            'mq4_analogico' => 730,
            'mq4_digital' => 0,
            'gas_detectado' => true,
            'fuego_analogico' => 180,
            'fuego_digital' => 0,
            'fuego_detectado' => true,
        ]);
        $this->assertSame(1, DB::table('alertas')->where('tipo', 'gas_metano')->where('nivel', 'critica')->count());
        $this->assertSame(1, DB::table('alertas')->where('tipo', 'fuego_infrarrojo')->where('nivel', 'critica')->count());

        $this->actingAs(User::factory()->create());
        $this->get('/dashboard/summary')
            ->assertOk()
            ->assertJsonPath('latest.mq4_analogico', 730)
            ->assertJsonPath('latest.gas_detectado', true)
            ->assertJsonPath('latest.fuego_analogico', 180)
            ->assertJsonPath('latest.fuego_detectado', true)
            ->assertJsonPath('environment', 'critico');
        $this->get('/mediciones')
            ->assertOk()
            ->assertSee('MQ-4 analógico')
            ->assertSee('IR analógico')
            ->assertSee('Detectado');
    }

    public function test_safe_gas_and_fire_readings_resolve_open_sensor_alerts(): void
    {
        $this->createDevice();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => null,
            'humedad' => null,
            'gas_detectado' => true,
            'fuego_detectado' => true,
        ])->assertCreated();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => 24,
            'humedad' => 50,
            'gas_detectado' => false,
            'fuego_detectado' => false,
        ])->assertCreated();

        $this->assertDatabaseHas('alertas', ['tipo' => 'gas_metano', 'estado' => 'resuelta']);
        $this->assertDatabaseHas('alertas', ['tipo' => 'fuego_infrarrojo', 'estado' => 'resuelta']);
    }

    public function test_dashboard_renders_for_an_authenticated_user(): void
    {
        $this->createDevice();
        $this->actingAs(User::factory()->create());

        $this->get('/')
            ->assertOk()
            ->assertSee('Monitoreo ambiental')
            ->assertSee('No sustituyen detectores ni sistemas de alarma certificados.');
    }

    public function test_authenticated_modules_render_and_configuration_is_persistent(): void
    {
        $deviceId = $this->createDevice();
        $measurementId = DB::table('mediciones')->insertGetId([
            'dispositivo_id' => $deviceId,
            'temperatura_c' => 28.5,
            'humedad_pct' => 62,
            'origen' => 'arduino',
            'registrada_en' => now(),
        ]);
        $alertId = DB::table('alertas')->insertGetId([
            'dispositivo_id' => $deviceId,
            'medicion_id' => $measurementId,
            'tipo' => 'temperatura',
            'nivel' => 'informativa',
            'mensaje' => 'Revisión de prueba',
            'estado' => 'activa',
            'creada_en' => now(),
        ]);

        $this->actingAs(User::factory()->create());

        foreach (['/dashboard/chart?period=24h', '/mediciones', '/dispositivos', '/alertas', '/reportes', '/configuracion'] as $path) {
            $this->get($path)->assertOk();
        }

        $this->get('/dashboard/summary')
            ->assertOk()
            ->assertJsonPath('latest.temperatura_c', 28.5);
        $this->get('/mediciones/exportar')->assertDownload('fenix-mediciones.csv');
        $this->get('/reportes/exportar')->assertDownload('fenix-reporte.csv');

        $this->patch('/alertas/'.$alertId, ['estado' => 'revisada'])->assertRedirect();
        $this->assertDatabaseHas('alertas', ['id' => $alertId, 'estado' => 'revisada']);

        $this->put('/configuracion', [
            'temp_caution' => 31,
            'temp_warning' => 36,
            'temp_critical' => 41,
            'humidity_min' => 25,
            'humidity_max' => 75,
            'refresh_interval' => 15,
        ])->assertRedirect();

        $this->assertDatabaseHas('configuraciones', [
            'clave' => 'temp_warning',
            'valor' => '36',
        ]);

        $this->put('/dispositivos/'.$deviceId, [
            'nombre' => 'Arduino actualizado',
            'ubicacion' => 'Zona norte',
            'estado' => 'mantenimiento',
        ])->assertRedirect();
        $this->assertDatabaseHas('dispositivos', [
            'id' => $deviceId,
            'nombre' => 'Arduino actualizado',
            'estado' => 'mantenimiento',
        ]);
    }

    public function test_measurement_api_rejects_out_of_range_values(): void
    {
        $this->createDevice();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => 151,
            'humedad' => 50,
        ])->assertUnprocessable();

        $this->assertSame(0, DB::table('mediciones')->count());
    }

    public function test_measurement_api_rejects_payloads_without_any_sensor_reading(): void
    {
        $this->createDevice();

        $this->postJson('/api/mediciones', [
            'codigo' => 'FENIX-001',
            'temperatura' => null,
            'humedad' => null,
        ])->assertUnprocessable();

        $this->assertSame(0, DB::table('mediciones')->count());
    }

    public function test_application_timezone_matches_the_postgresql_local_timezone(): void
    {
        $this->assertSame('America/Bogota', config('app.timezone'));
        $this->assertSame('America/Bogota', now()->timezoneName);
    }

    public function test_admin_account_can_only_be_created_from_the_console(): void
    {
        $this->artisan('fenix:admin')
            ->expectsQuestion('Nombre completo', 'Test Operator')
            ->expectsQuestion('Correo electrónico', 'operator@example.test')
            ->expectsQuestion('Contraseña (mínimo 12 caracteres)', 'a-long-test-password')
            ->expectsQuestion('Confirmar contraseña', 'a-long-test-password')
            ->assertExitCode(0);

        $this->assertDatabaseHas('users', ['email' => 'operator@example.test']);
        $this->get('/register')->assertNotFound();
    }

    private function createDevice(): int
    {
        return DB::table('dispositivos')->insertGetId([
            'nombre' => 'Arduino Fenix Solar',
            'codigo' => 'FENIX-001',
            'ubicacion' => 'Zona de monitoreo',
            'estado' => 'activo',
        ]);
    }
}
