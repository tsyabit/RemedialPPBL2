typedef Json = Map<String, dynamic>;

int _id(dynamic value) => int.parse(value.toString());

class User {
  const User(this.id, this.name, this.email, this.role);
  final int id;
  final String name, email, role;
  bool get isAdmin => role.toLowerCase() == 'admin';
  factory User.fromJson(Json j) => User(
    j['id'] == null ? 0 : _id(j['id']),
    j['name'] ?? '',
    j['email'] ?? '',
    j['role'] ?? '',
  );
  Json toJson() => {'id': id, 'name': name, 'email': email, 'role': role};
}

class Lowongan {
  const Lowongan(
    this.id,
    this.posisi,
    this.perusahaan,
    this.lokasi,
    this.deskripsi,
    this.gaji,
    this.createdAt,
  );
  final int id;
  final String posisi, perusahaan, lokasi, createdAt;
  final String? deskripsi;
  final int? gaji;
  factory Lowongan.fromJson(Json j) => Lowongan(
    j['id'] == null ? 0 : _id(j['id']),
    j['posisi'] ?? '',
    j['perusahaan'] ?? '',
    j['lokasi_kerja'] ?? '',
    j['deskripsi'],
    num.tryParse('${j['gaji']}')?.toInt(),
    j['created_at'] ?? '',
  );
  Json toJson() => {
    'id': id,
    'posisi': posisi,
    'perusahaan': perusahaan,
    'lokasi_kerja': lokasi,
    'deskripsi': deskripsi,
    'gaji': gaji,
    'created_at': createdAt,
  };
}

class Lamaran {
  const Lamaran(
    this.id,
    this.userId,
    this.lowonganId,
    this.deskripsi,
    this.namaCv,
    this.cvUrl,
    this.lowongan,
    this.user,
    this.createdAt,
  );
  final int id, userId, lowonganId;
  final String deskripsi, createdAt;
  final String? namaCv, cvUrl;
  final Lowongan? lowongan;
  final User? user;
  factory Lamaran.fromJson(Json j) => Lamaran(
    _id(j['id']),
    _id(j['user_id']),
    _id(j['lowongan_id']),
    j['deskripsi_lamaran'] ?? '',
    j['nama_cv'],
    j['cv_url'],
    j['lowongan'] is Json ? Lowongan.fromJson(j['lowongan']) : null,
    j['user'] is Json ? User.fromJson(j['user']) : null,
    j['created_at'] ?? '',
  );
  Json toJson() => {
    'id': id,
    'user_id': userId,
    'lowongan_id': lowonganId,
    'deskripsi_lamaran': deskripsi,
    'nama_cv': namaCv,
    'cv_url': cvUrl,
    'lowongan': lowongan?.toJson(),
    'user': user?.toJson(),
    'created_at': createdAt,
  };
}
