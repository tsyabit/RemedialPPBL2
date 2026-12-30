<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Lamaran extends Model
{
    protected $table = 'lamaran';

    protected $fillable = ['user_id', 'lowongan_id', 'deskripsi_lamaran', 'nama_cv'];

    protected $hidden = ['updated_at'];

    protected $appends = ['cv_url'];

    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'lowongan_id' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function lowongan(): BelongsTo
    {
        return $this->belongsTo(Lowongan::class, 'lowongan_id');
    }

    protected function cvUrl(): Attribute
    {
        return Attribute::get(fn () => $this->nama_cv ? url('uploads/lamaran/'.$this->nama_cv) : null);
    }
}
