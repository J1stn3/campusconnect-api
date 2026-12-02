<?php

namespace Database\Seeders;

use App\Models\Student;
use Illuminate\Database\Seeder;

class StudentSeeder extends Seeder
{
    public function run(): void
    {
        $rows = [
            [
                'name' => 'Juan dela Cruz',
                'email' => 'juan.delacruz@nemsu.edu.ph',
                'course' => 'BSCS',
                'year_level' => 2,
                'student_number' => '2024-00123',
            ],
            [
                'name' => 'Maria Santos',
                'email' => 'maria.santos@nemsu.edu.ph',
                'course' => 'BSIT',
                'year_level' => 3,
                'student_number' => '2023-00456',
            ],
            [
                'name' => 'Pedro Reyes',
                'email' => 'pedro.reyes@nemsu.edu.ph',
                'course' => 'BSIS',
                'year_level' => 1,
                'student_number' => '2025-00789',
            ],
            [
                'name' => 'Ana Garcia',
                'email' => 'ana.garcia@nemsu.edu.ph',
                'course' => 'BSCS',
                'year_level' => 4,
                'student_number' => '2022-00321',
            ],
            [
                'name' => 'Luis Fernandez',
                'email' => 'luis.fernandez@nemsu.edu.ph',
                'course' => 'BSED',
                'year_level' => 5,
                'student_number' => '2021-00987',
            ],
        ];

        foreach ($rows as $row) {
            Student::updateOrCreate(
                ['email' => $row['email']],
                $row
            );
        }
    }
}
