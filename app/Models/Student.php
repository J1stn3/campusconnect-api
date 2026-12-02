<?php

namespace App\Models;

use Database\Factories\StudentFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Student extends Model
{
    /** @use HasFactory<StudentFactory> */
    use HasFactory;

    protected $fillable = [
        'name',
        'email',
        'course',
        'year_level',
        'student_number',
    ];

    protected function casts(): array
    {
        return [
            'year_level' => 'integer',
        ];
    }
}
