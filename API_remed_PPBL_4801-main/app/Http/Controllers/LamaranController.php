<?php

namespace App\Http\Controllers;

use App\Models\Lamaran;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class LamaranController extends Controller
{
    private const ENUMS = [];

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Lamaran::query()->with($this->relation());

        if ($user->role === 'admin') {
            $query->with(['user' => fn ($q) => $q->select('id', 'name')]);
        } else {
            $query->where('user_id', $user->id);
        }

        return response()->json(['data' => $query->orderByDesc('id')->get()]);
    }

    public function store(Request $request): JsonResponse
    {
        $this->normalizeEnums($request);

        $data = $request->validate([
            'lowongan_id' => ['required', 'integer', 'exists:lowongan,id'],
            'deskripsi_lamaran' => ['required', 'string', 'max:2000'],
            'cv' => ['nullable', 'file', 'extensions:pdf,doc,docx', 'max:2048'],
        ]);

        $payload = collect($data)->except('cv')->all();
        $payload['user_id'] = $request->user()->id;

        if ($request->hasFile('cv')) {
            $payload['nama_cv'] = $this->storeFile($request->file('cv'));
        }

        $item = Lamaran::create($payload)->load($this->relation());

        return response()->json(['message' => 'Lamaran berhasil dikirim.', 'data' => $item], 201);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $item = Lamaran::findOrFail($id);

        if ($item->user_id !== $request->user()->id) {
            return response()->json(['message' => 'Anda tidak berhak mengubah lamaran milik pengguna lain.'], 403);
        }

        $this->normalizeEnums($request);

        $data = $request->validate([
            'lowongan_id' => ['sometimes', 'required', 'integer', 'exists:lowongan,id'],
            'deskripsi_lamaran' => ['sometimes', 'required', 'string', 'max:2000'],
            'cv' => ['nullable', 'file', 'extensions:pdf,doc,docx', 'max:2048'],
        ]);

        $payload = collect($data)->except('cv')->all();

        if ($request->hasFile('cv')) {
            $this->deleteFile($item->nama_cv);
            $payload['nama_cv'] = $this->storeFile($request->file('cv'));
        }

        $item->update($payload);
        $item->load($this->relation());

        return response()->json(['message' => 'Lamaran berhasil diperbarui.', 'data' => $item]);
    }

    public function destroy(Request $request, string $id): JsonResponse
    {
        $item = Lamaran::findOrFail($id);
        $user = $request->user();

        if ($user->role !== 'admin' && $item->user_id !== $user->id) {
            return response()->json(['message' => 'Anda tidak berhak menghapus lamaran ini.'], 403);
        }

        $this->deleteFile($item->nama_cv);
        $item->delete();

        return response()->json(['message' => 'Lamaran berhasil dihapus.']);
    }

    private function relation(): array
    {
        return ['lowongan' => fn ($q) => $q->select('id', 'posisi', 'perusahaan')];
    }

    private function storeFile(UploadedFile $file): string
    {
        $name = now()->format('YmdHis').'_'.Str::lower(Str::random(8)).'.'.(strtolower($file->getClientOriginalExtension()) ?: $file->guessExtension());
        $file->move(public_path('uploads/lamaran'), $name);

        return $name;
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
