import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model_mahasiswa.dart';
import 'beranda.dart';

class HalamanTampil extends StatefulWidget {
  const HalamanTampil({super.key});

  @override
  State<HalamanTampil> createState() => _HalamanTampilState();
}

class _HalamanTampilState extends State<HalamanTampil> {
  List<Mahasiswa> listMahasiswa = [];

  @override
  void initState() {
    super.initState();
    _ambilData();
  }

  // Fungsi ambil data dari memori HP
  Future<void> _ambilData() async {
    final prefs = await SharedPreferences.getInstance();
    // Kuncinya harus SAMA PERSIS dengan yang di beranda.dart ('data_mhs_lengkap')
    final List<String>? listJson = prefs.getStringList('data_mhs_lengkap');

    if (listJson != null) {
      setState(() {
        listMahasiswa = listJson
            .map((item) => Mahasiswa.fromJson(item))
            .toList();
      });
    }
  }

  // Fungsi Hapus Data
  Future<void> _hapusData(int index) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      listMahasiswa.removeAt(index);
    });

    // Simpan ulang list yang sudah dikurangi
    List<String> listJson = listMahasiswa.map((mhs) => mhs.toJson()).toList();
    await prefs.setStringList('data_mhs_lengkap', listJson);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Data berhasil dihapus")));
  }

  // Fungsi Edit
  void _keHalamanEdit(int index) async {
    // Tunggu sampai user selesai edit dan kembali
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Halaman_Utama(
          isEdit: true,
          index: index,
          mahasiswa: listMahasiswa[index],
        ),
      ),
    );
    // Setelah kembali, refresh data!
    _ambilData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Mahasiswa"),
        backgroundColor: Colors.green,
        actions: [
          // Tombol Refresh manual (opsional, buat jaga-jaga)
          IconButton(icon: const Icon(Icons.refresh), onPressed: _ambilData),
        ],
      ),
      body: listMahasiswa.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.folder_off, size: 60, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("Belum ada data", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: listMahasiswa.length,
              itemBuilder: (context, index) {
                final mhs = listMahasiswa[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green,
                      child: Text(
                        mhs.nama.isNotEmpty ? mhs.nama[0].toUpperCase() : '?',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      mhs.nama,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("NPM: ${mhs.npm}"),
                        Text("Prodi: ${mhs.prodi}"),
                        Text("JK: ${mhs.jenisKelamin}"),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _keHalamanEdit(index),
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
      // --- BAGIAN PENTING DI SINI ---
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // 1. Kita 'tunggu' (await) sampai halaman input ditutup (di-back)
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Halaman_Utama()),
          );

          // 2. Begitu halaman input ditutup, kode ini jalan untuk refresh data
          print(
            "Kembali dari halaman input, refresh data...",
          ); // Cek di terminal
          _ambilData();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
