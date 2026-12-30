<?php

namespace Database\Seeders;

use App\Models\Lowongan;
use App\Models\Lamaran;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\File;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        File::deleteDirectory(public_path('uploads'));
        File::ensureDirectoryExists(public_path('uploads/lamaran'));
        File::copy(database_path('seed-assets/contoh-cv.pdf'), public_path('uploads/lamaran/contoh-cv.pdf'));

        User::create(['name' => 'Administrator', 'email' => 'admin@jobfinder.test', 'password' => 'admin123', 'role' => 'admin']);
        $users = [
            User::create(['name' => 'Andi Pratama', 'email' => 'pelamar1@jobfinder.test', 'password' => 'password123', 'role' => 'pelamar']),
            User::create(['name' => 'Dewi Lestari', 'email' => 'pelamar2@jobfinder.test', 'password' => 'password123', 'role' => 'pelamar']),
        ];

        foreach ([['posisi' => 'Staf Administrasi', 'perusahaan' => 'PT Bandung Sejahtera', 'lokasi_kerja' => 'Soreang', 'deskripsi' => 'Mengelola dokumen dan arsip perusahaan.', 'gaji' => 4500000], ['posisi' => 'Operator Produksi', 'perusahaan' => 'PT Tekstil Majalaya', 'lokasi_kerja' => 'Majalaya', 'deskripsi' => 'Shift pagi dan siang, pengalaman minimal 1 tahun.', 'gaji' => 4200000], ['posisi' => 'Web Developer', 'perusahaan' => 'CV Kreatif Digital', 'lokasi_kerja' => 'Dayeuhkolot', 'deskripsi' => 'Menguasai Laravel dan MySQL.', 'gaji' => 7500000], ['posisi' => 'Admin Gudang', 'perusahaan' => 'PT Logistik Nusantara', 'lokasi_kerja' => 'Rancaekek', 'deskripsi' => 'Mengelola stok dan pengiriman barang.', 'gaji' => 4800000], ['posisi' => 'Customer Service', 'perusahaan' => 'PT Telekomunikasi Prima', 'lokasi_kerja' => 'Baleendah', 'deskripsi' => null, 'gaji' => 5000000], ['posisi' => 'Teknisi Mesin', 'perusahaan' => 'PT Manufaktur Cileunyi', 'lokasi_kerja' => 'Cileunyi', 'deskripsi' => 'Perawatan mesin produksi.', 'gaji' => 5500000], ['posisi' => 'Guru Les Privat', 'perusahaan' => 'Bimbel Cerdas Banjaran', 'lokasi_kerja' => 'Banjaran', 'deskripsi' => 'Mengajar SD dan SMP.', 'gaji' => null], ['posisi' => 'Barista', 'perusahaan' => 'Kopi Pangalengan', 'lokasi_kerja' => 'Pangalengan', 'deskripsi' => 'Pengalaman diutamakan.', 'gaji' => 3800000]] as $row) {
            Lowongan::create($row);
        }

        foreach ([['user' => 0, 'lowongan_id' => 1, 'deskripsi_lamaran' => 'Saya tertarik dan siap bekerja penuh waktu.'], ['user' => 0, 'lowongan_id' => 3, 'deskripsi_lamaran' => 'Berpengalaman 2 tahun sebagai web developer.'], ['user' => 1, 'lowongan_id' => 2, 'deskripsi_lamaran' => 'Siap bekerja dengan sistem shift.']] as $i => $row) {
            $row['user_id'] = $users[$row['user']]->id;
            unset($row['user']);
            if ($i === 0) {
                $row['nama_cv'] = 'contoh-cv.pdf';
            }
            Lamaran::create($row);
        }
    }
}
