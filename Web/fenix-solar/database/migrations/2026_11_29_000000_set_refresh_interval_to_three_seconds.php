<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::table('configuraciones')
            ->where('clave', 'refresh_interval')
            ->update(['valor' => '3', 'updated_at' => now()]);
    }

    public function down(): void
    {
        // The previous value was configurable and cannot be recovered.
    }
};
