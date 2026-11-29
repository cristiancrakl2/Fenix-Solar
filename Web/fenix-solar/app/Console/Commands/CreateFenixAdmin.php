<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Validator;

class CreateFenixAdmin extends Command
{
    protected $signature = 'fenix:admin';

    protected $description = 'Create an authorized Fénix Solar account from the local console';

    public function handle(): int
    {
        $data = Validator::make([
            'name' => $this->ask('Nombre completo'),
            'email' => $this->ask('Correo electrónico'),
            'password' => $this->secret('Contraseña (mínimo 12 caracteres)'),
            'password_confirmation' => $this->secret('Confirmar contraseña'),
        ], [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', 'unique:users,email'],
            'password' => ['required', 'string', 'min:12', 'confirmed'],
        ])->validate();

        User::create([
            'name' => $data['name'],
            'email' => $data['email'],
            'password' => $data['password'],
        ]);

        $this->info('Cuenta autorizada creada. No se habilitó el registro público.');

        return self::SUCCESS;
    }
}
