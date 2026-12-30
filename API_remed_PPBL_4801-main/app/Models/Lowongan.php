<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Lowongan extends Model
{
    protected $table = 'lowongan';

    protected $fillable = ['posisi', 'perusahaan', 'lokasi_kerja', 'deskripsi', 'gaji'];

    protected $hidden = ['updated_at'];

    protected function casts(): array
    {
        return [
            'gaji' => 'integer',
        ];
    }

    public function lamaran(): HasMany
    {
        return $this->hasMany(Lamaran::class, 'lowongan_id');
    }
}
