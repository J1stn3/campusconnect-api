<?php

namespace Tests\Feature;

use App\Models\Student;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class Module15StudentCrudTest extends TestCase
{
    use RefreshDatabase;

    private string $token;

    protected function setUp(): void
    {
        parent::setUp();
        config()->set('sanctum.guard', []);

        User::factory()->create([
            'name' => 'Juan dela Cruz',
            'email' => 'student@university.edu',
            'password' => Hash::make('password123'),
            'role' => 'student',
        ]);

        $this->token = $this->postJson('/api/v1/auth/login', [
            'email' => 'student@university.edu',
            'password' => 'password123',
        ])->json('data.token');
    }

    public function test_students_require_authentication(): void
    {
        $this->getJson('/api/v1/students')->assertUnauthorized();
    }

    public function test_student_crud_search_and_pagination(): void
    {
        Student::factory()->create([
            'name' => 'Maria Santos',
            'email' => 'maria@nemsu.edu.ph',
            'course' => 'BSIT',
            'year_level' => 3,
            'student_number' => '2023-00456',
        ]);

        $this->withBearerToken($this->token)
            ->postJson('/api/v1/students', [])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['name', 'email', 'course', 'year_level']);

        $created = $this->withBearerToken($this->token)
            ->postJson('/api/v1/students', [
                'name' => 'Juan dela Cruz',
                'email' => 'juan@nemsu.edu.ph',
                'course' => 'BSCS',
                'year_level' => 2,
                'student_number' => '2024-00123',
            ]);

        $created->assertCreated()
            ->assertJsonPath('data.name', 'Juan dela Cruz')
            ->assertJsonPath('data.email', 'juan@nemsu.edu.ph')
            ->assertJsonPath('data.course', 'BSCS')
            ->assertJsonPath('data.year_level', 2)
            ->assertJsonPath('data.student_number', '2024-00123');

        $id = $created->json('data.id');

        $this->withBearerToken($this->token)
            ->postJson('/api/v1/students', [
                'name' => 'Duplicate',
                'email' => 'juan@nemsu.edu.ph',
                'course' => 'BSCS',
                'year_level' => 1,
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('email');

        $this->withBearerToken($this->token)
            ->getJson('/api/v1/students?search=juan')
            ->assertOk()
            ->assertJsonPath('total', 1)
            ->assertJsonPath('data.0.email', 'juan@nemsu.edu.ph');

        $this->withBearerToken($this->token)
            ->getJson('/api/v1/students?per_page=1')
            ->assertOk()
            ->assertJsonPath('last_page', 2)
            ->assertJsonCount(1, 'data');

        $this->withBearerToken($this->token)
            ->getJson("/api/v1/students/{$id}")
            ->assertOk()
            ->assertJsonPath('id', $id)
            ->assertJsonPath('name', 'Juan dela Cruz');

        $this->withBearerToken($this->token)
            ->putJson("/api/v1/students/{$id}", [
                'name' => 'Juan Updated',
                'email' => 'juan@nemsu.edu.ph',
                'course' => 'BSIT',
                'year_level' => 4,
                'student_number' => '2024-00123',
            ])
            ->assertOk()
            ->assertJsonPath('data.name', 'Juan Updated')
            ->assertJsonPath('data.course', 'BSIT')
            ->assertJsonPath('data.year_level', 4);

        $this->assertDatabaseHas('students', [
            'id' => $id,
            'name' => 'Juan Updated',
            'course' => 'BSIT',
        ]);

        $this->withBearerToken($this->token)
            ->deleteJson("/api/v1/students/{$id}")
            ->assertNoContent();

        $this->assertDatabaseMissing('students', ['id' => $id]);

        $this->withBearerToken($this->token)
            ->getJson("/api/v1/students/{$id}")
            ->assertNotFound();
    }

    private function withBearerToken(string $token): static
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token);
    }
}
