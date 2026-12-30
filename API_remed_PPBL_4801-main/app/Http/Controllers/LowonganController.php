<?php

namespace App\Http\Controllers;

use App\Models\Lowongan;
use App\Models\Lamaran;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class LowonganController extends Controller
{
    private const ENUMS = [];

    public function index(Request $request): JsonResponse
    {
        $query = Lowongan::query();
        $search = trim((string) $request->query('search', ''));

        if ($search !== '') {
            $query->where(function ($q) use ($search) {
                $q->orWhere('posisi', 'like', "%{$search}%");
                $q->orWhere('perusahaan', 'like', "%{$search}%");
                $q->orWhere('lokasi_kerja', 'like', "%{$search}%");
            });
        }

        return response()->json(['data' => $query->orderByDesc('id')->get()]);
    }

    public function show(string $id): JsonResponse
    {
        return response()->json(['data' => Lowongan::findOrFail($id)]);
    }

    public function store(Request $request): JsonResponse
    {
        $this->normalizeEnums($request);

        $data = $request->validate([
            'posisi' => ['required', 'string', 'max:255'],
            'perusahaan' => ['required', 'string', 'max:255'],
            'lokasi_kerja' => ['required', 'string', 'max:255'],
            'deskripsi' => ['nullable', 'string', 'max:2000'],
            'gaji' => ['nullable', 'integer', 'min:0', 'max:2147483647'],
        ]);

        $item = Lowongan::create($data);

        return response()->json([
            'message' => 'Lowongan berhasil ditambahkan.',
            'data' => $item->fresh(),
        ], 201);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $item = Lowongan::findOrFail($id);
        $this->normalizeEnums($request);

        $data = $request->validate([
            'posisi' => ['sometimes', 'required', 'string', 'max:255'],
            'perusahaan' => ['sometimes', 'required', 'string', 'max:255'],
            'lokasi_kerja' => ['sometimes', 'required', 'string', 'max:255'],
            'deskripsi' => ['sometimes', 'nullable', 'string', 'max:2000'],
            'gaji' => ['sometimes', 'nullable', 'integer', 'min:0', 'max:2147483647'],
        ]);

        $item->update($data);

        return response()->json([
            'message' => 'Lowongan berhasil diperbarui.',
            'data' => $item->fresh(),
        ]);
    }

    public function destroy(string $id): JsonResponse
    {
        $item = Lowongan::findOrFail($id);

        foreach ($item->lamaran as $child) {
            $this->deleteFile($child->nama_cv);
        }

        $item->delete();

        return response()->json(['message' => 'Lowongan berhasil dihapus.']);
    }

    private function deleteFile(?string $name): void
    {
        if ($name) {
            @unlink(public_path('uploads/lamaran/'.$name));
        }
    }

    private function normalizeEnums(Request $request): void
    {
        foreach (self::ENUMS as $field => $values) {
            $sent = $request->input($field);
            if (! is_string($sent)) {
                continue;
            }
            foreach ($values as $value) {
                if (mb_strtolower($value) === mb_strtolower(trim($sent))) {
                    $request->merge([$field => $value]);
                    break;
                }
            }
        }
    }
}
