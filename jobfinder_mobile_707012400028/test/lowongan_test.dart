import 'package:flutter_test/flutter_test.dart';
import 'package:jobfinder_mobile_nim/models/models.dart';

void main() {
  test('Data lowongan dapat dipulihkan dari cache JSON', () {
    final original = Lowongan.fromJson({
      'id': 7,
      'posisi': 'Analis',
      'perusahaan': 'Perusahaan Uji',
      'lokasi_kerja': 'Bandung',
      'gaji': '8500000.00',
    });
    final restored = Lowongan.fromJson(original.toJson());
    expect(restored.id, 7);
    expect(restored.lokasi, 'Bandung');
    expect(restored.gaji, 8500000);
    expect(restored.deskripsi, isNull);
  });
}
