import 'dart:convert';

class Mahasiswa {
  String nama;
  String alamat;
  String npm;
  String kelas;
  String prodi;
  String jenisKelamin;

  Mahasiswa({
    required this.nama,
    required this.alamat,
    required this.npm,
    required this.kelas,
    required this.prodi,
    required this.jenisKelamin,
  });

  // Mengubah data menjadi Text JSON (untuk disimpan)
  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'alamat': alamat,
      'npm': npm,
      'kelas': kelas,
      'prodi': prodi,
      'jenisKelamin': jenisKelamin,
    };
  }

  factory Mahasiswa.fromMap(Map<String, dynamic> map) {
    return Mahasiswa(
      nama: map['nama'] ?? '',
      alamat: map['alamat'] ?? '',
      npm: map['npm'] ?? '',
      kelas: map['kelas'] ?? '',
      prodi: map['prodi'] ?? '',
      jenisKelamin: map['jenisKelamin'] ?? 'Laki-laki',
    );
  }

  String toJson() => json.encode(toMap());

  factory Mahasiswa.fromJson(String source) =>
      Mahasiswa.fromMap(json.decode(source));
}
