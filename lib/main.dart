import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------
// 1. MODEL DATA (Kerangka Data)
// ---------------------------------------------------------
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

  // Mengubah Data jadi Text (JSON) agar bisa disimpan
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

  // Mengubah Text (JSON) kembali jadi Data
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

// ---------------------------------------------------------
// 2. MAIN APP
// ---------------------------------------------------------
void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HalamanListMahasiswa(), // Halaman Awal adalah List
    ),
  );
}

// ---------------------------------------------------------
// 3. HALAMAN LIST (Tampil Data)
// ---------------------------------------------------------
class HalamanListMahasiswa extends StatefulWidget {
  const HalamanListMahasiswa({super.key});

  @override
  State<HalamanListMahasiswa> createState() => _HalamanListMahasiswaState();
}

class _HalamanListMahasiswaState extends State<HalamanListMahasiswa> {
  List<Mahasiswa> listData = [];

  @override
  void initState() {
    super.initState();
    _loadData(); // Ambil data saat aplikasi dibuka
  }

  // Fungsi Ambil Data dari Memory HP
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> listJson =
        prefs.getStringList('db_mahasiswa_final') ?? [];

    setState(() {
      listData = listJson.map((item) => Mahasiswa.fromJson(item)).toList();
    });
  }

  // Fungsi Hapus Data
  Future<void> _hapusData(int index) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      listData.removeAt(index);
    });

    // Simpan ulang list yang sudah dihapus itemnya
    List<String> listSimpan = listData.map((e) => e.toJson()).toList();
    await prefs.setStringList('db_mahasiswa_final', listSimpan);
  }

  // Navigasi ke Halaman Form
  Future<void> _bukaForm({Mahasiswa? dataEdit, int? indexEdit}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            HalamanFormInput(dataEdit: dataEdit, indexEdit: indexEdit),
      ),
    );

    // Jika kembali dari form membawa pesan "update", maka refresh data
    if (result == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Mahasiswa"),
        backgroundColor: Colors.blueAccent,
      ),
      body: listData.isEmpty
          ? const Center(child: Text("Data Kosong. Tekan + untuk tambah."))
          : ListView.builder(
              itemCount: listData.length,
              itemBuilder: (context, index) {
                final mhs = listData[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(mhs.nama[0].toUpperCase()),
                    ),
                    title: Text(
                      mhs.nama,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("${mhs.npm} | ${mhs.prodi}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () =>
                              _bukaForm(dataEdit: mhs, indexEdit: index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _hapusData(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaForm(), // Buka form mode tambah baru
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ---------------------------------------------------------
// 4. HALAMAN FORM (Input & Edit)
// ---------------------------------------------------------
class HalamanFormInput extends StatefulWidget {
  final Mahasiswa? dataEdit;
  final int? indexEdit;

  const HalamanFormInput({super.key, this.dataEdit, this.indexEdit});

  @override
  State<HalamanFormInput> createState() => _HalamanFormInputState();
}

class _HalamanFormInputState extends State<HalamanFormInput> {
  final _namaCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _npmCtrl = TextEditingController();
  final _kelasCtrl = TextEditingController();
  final _prodiCtrl = TextEditingController();
  String _jk = 'Laki-laki';

  @override
  void initState() {
    super.initState();
    // Cek apakah ini mode EDIT? Kalau iya, isi kolom dengan data lama
    if (widget.dataEdit != null) {
      _namaCtrl.text = widget.dataEdit!.nama;
      _alamatCtrl.text = widget.dataEdit!.alamat;
      _npmCtrl.text = widget.dataEdit!.npm;
      _kelasCtrl.text = widget.dataEdit!.kelas;
      _prodiCtrl.text = widget.dataEdit!.prodi;
      _jk = widget.dataEdit!.jenisKelamin;
    }
  }

  Future<void> _simpan() async {
    if (_namaCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Nama wajib diisi!")));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    List<String> listJson = prefs.getStringList('db_mahasiswa_final') ?? [];

    Mahasiswa mhsBaru = Mahasiswa(
      nama: _namaCtrl.text,
      alamat: _alamatCtrl.text,
      npm: _npmCtrl.text,
      kelas: _kelasCtrl.text,
      prodi: _prodiCtrl.text,
      jenisKelamin: _jk,
    );

    if (widget.dataEdit != null && widget.indexEdit != null) {
      // MODE EDIT: Update data lama
      listJson[widget.indexEdit!] = mhsBaru.toJson();
    } else {
      // MODE BARU: Tambah data baru
      listJson.add(mhsBaru.toJson());
    }

    await prefs.setStringList('db_mahasiswa_final', listJson);

    if (mounted) {
      // Kembali ke halaman list dengan membawa sinyal 'true' (artinya ada perubahan)
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.dataEdit != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Data" : "Tambah Data"),
        backgroundColor: isEdit ? Colors.orange : Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(labelText: "Nama Lengkap"),
            ),
            TextField(
              controller: _npmCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "NPM"),
            ),
            TextField(
              controller: _kelasCtrl,
              decoration: const InputDecoration(labelText: "Kelas"),
            ),
            TextField(
              controller: _prodiCtrl,
              decoration: const InputDecoration(labelText: "Prodi"),
            ),
            TextField(
              controller: _alamatCtrl,
              decoration: const InputDecoration(labelText: "Alamat"),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text("Jenis Kelamin: "),
                Radio(
                  value: "Laki-laki",
                  groupValue: _jk,
                  onChanged: (v) => setState(() => _jk = v.toString()),
                ),
                const Text("L"),
                Radio(
                  value: "Perempuan",
                  groupValue: _jk,
                  onChanged: (v) => setState(() => _jk = v.toString()),
                ),
                const Text("P"),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _simpan,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: isEdit ? Colors.orange : Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: Text(isEdit ? "UPDATE" : "SIMPAN"),
            ),
          ],
        ),
      ),
    );
  }
}
