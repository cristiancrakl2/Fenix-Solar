<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('mediciones')) {
            return;
        }

        Schema::table('mediciones', function (Blueprint $table): void {
            $table->unsignedSmallInteger('mq4_analogico')->nullable();
            $table->unsignedTinyInteger('mq4_digital')->nullable();
            $table->boolean('gas_detectado')->nullable();
            $table->unsignedSmallInteger('fuego_analogico')->nullable();
            $table->unsignedTinyInteger('fuego_digital')->nullable();
            $table->boolean('fuego_detectado')->nullable();
        });
    }

    public function down(): void
    {
        if (! Schema::hasTable('mediciones')) {
            return;
        }

        Schema::table('mediciones', function (Blueprint $table): void {
            $table->dropColumn([
                'mq4_analogico',
                'mq4_digital',
                'gas_detectado',
                'fuego_analogico',
                'fuego_digital',
                'fuego_detectado',
            ]);
        });
    }
};
