<?php

return [
    'required' => ':attribute wajib diisi.',
    'string' => ':attribute harus berupa teks.',
    'integer' => ':attribute harus berupa angka bulat.',
    'numeric' => ':attribute harus berupa angka.',
    'email' => ':attribute harus berupa alamat email yang valid.',
    'confirmed' => 'Konfirmasi :attribute tidak cocok.',
    'exists' => ':attribute yang dipilih tidak ditemukan.',
    'unique' => ':attribute sudah digunakan.',
    'in' => ':attribute harus salah satu dari: :values.',
    'file' => ':attribute harus berupa file.',
    'uploaded' => ':attribute gagal diunggah.',
    'mimes' => 'Format :attribute harus salah satu dari: :values.',
    'min' => [
        'numeric' => ':attribute minimal :min.',
        'string' => ':attribute minimal :min karakter.',
    ],
    'max' => [
        'numeric' => ':attribute maksimal :max.',
        'file' => 'Ukuran :attribute maksimal 2 MB.',
        'string' => ':attribute maksimal :max karakter.',
    ],
    'attributes' => [
        'name' => 'Nama',
        'email' => 'Email',
        'password' => 'Password',
    ],
];
