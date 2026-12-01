<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class RenderDemoUserSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Create the demo accounts used by the deployed cafeteria instance.
     */
    public function run(): void
    {
        $usuarios = [
            [
                'name' => 'Administrador UCH',
                'email' => 'admin@uch.pe',
                'rol' => 'administrador',
                'codigo_estudiante' => null,
            ],
            [
                'name' => 'Empleado Comedor',
                'email' => 'empleado@uch.pe',
                'rol' => 'empleado',
                'codigo_estudiante' => null,
            ],
            [
                'name' => 'Cliente UCH',
                'email' => 'cliente@uch.pe',
                'rol' => 'cliente',
                'codigo_estudiante' => '20231234',
            ],
        ];

        foreach ($usuarios as $usuario) {
            User::firstOrCreate(
                ['email' => $usuario['email']],
                [
                    ...$usuario,
                    'password' => 'password',
                    'email_verified_at' => now(),
                ],
            );
        }
    }
}
