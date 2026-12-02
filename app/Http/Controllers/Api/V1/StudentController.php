<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\StudentRequest;
use App\Http\Resources\StudentResource;
use App\Models\Student;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class StudentController extends Controller
{
    /**
     * GET /api/v1/students?page=1&per_page=10&search=john
     */
    public function index(Request $request): JsonResponse
    {
        $perPage = max(1, min((int) $request->input('per_page', 10), 50));
        $search = $request->input('search');

        $students = Student::query()
            ->when($search, fn ($q) => $q->where(fn ($inner) => $inner->where('name', 'like', "%{$search}%")
                ->orWhere('email', 'like', "%{$search}%")
                ->orWhere('course', 'like', "%{$search}%")
                ->orWhere('student_number', 'like', "%{$search}%")
            ))
            ->latest()
            ->paginate($perPage);

        $payload = StudentResource::collection($students)->response()->getData(true);

        if (isset($payload['meta']) && is_array($payload['meta'])) {
            $payload['total'] = $payload['meta']['total'] ?? 0;
            $payload['last_page'] = $payload['meta']['last_page'] ?? 1;
            $payload['current_page'] = $payload['meta']['current_page'] ?? 1;
        }

        return response()->json($payload);
    }

    /**
     * POST /api/v1/students
     */
    public function store(StudentRequest $request): JsonResponse
    {
        $student = Student::create($request->validated());

        return response()->json(['data' => new StudentResource($student)], 201);
    }

    /**
     * GET /api/v1/students/{id}
     */
    public function show(Student $student): JsonResponse
    {
        return response()->json(new StudentResource($student));
    }

    /**
     * PUT /api/v1/students/{id}
     */
    public function update(StudentRequest $request, Student $student): JsonResponse
    {
        $student->update($request->validated());

        return response()->json(['data' => new StudentResource($student)]);
    }

    /**
     * DELETE /api/v1/students/{id}
     */
    public function destroy(Student $student): JsonResponse
    {
        $student->delete();

        return response()->json(null, 204);
    }
}
