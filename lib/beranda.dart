import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model_mahasiswa.dart';

class Halaman_Utama extends StatefulWidget {
  final bool isEdit;
  final int? index;
  final Mahasiswa? mahasiswa;

  const Halaman_Utama({
    super.key,
    this.isEdit = false,
    this.index,
    this.mahasiswa,
  });

  @override
  State<Halaman_Utama> createState() => _Halaman_UtamaState();
}

class _Halaman_UtamaState extends State<Halaman_Utama> {
  // Controller untuk Text Field
  final _namaController = TextEditingController();
  final _alamatController = TextEditingController();
  final _npmController = TextEditingController();
  final _kelasController = TextEditingController();
  final _prodiController = TextEditingController();

  // Variabel untuk Radio Button
  String _jenisKelamin = 'Laki-laki';

  @override
  void initState() {
    super.initState();
    // Jika mode Edit, isi form dengan data lama
    if (widget.isEdit && widget.mahasiswa != null) {
      _namaController.text = widget.mahasiswa!.nama;
      _alamatController.text = widget.mahasiswa!.alamat;
      _npmController.text = widget.mahasiswa!.npm;
      _kelasController.text = widget.mahasiswa!.kelas;
      _prodiController.text = widget.mahasiswa!.prodi;
      _jenisKelamin = widget.mahasiswa!.jenisKelamin;
    }
  }

  Future<void> _simpanData() async {
    // Validasi sederhana: Nama tidak boleh kosong
    if (_namaController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Nama harus diisi!")));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    List<String> listJson = prefs.getStringList('data_mhs_lengkap') ?? [];

    // Buat object Mahasiswa baru dari inputan
    Mahasiswa mhsBaru = Mahasiswa(
      nama: _namaController.text,
      alamat: _alamatController.text,
      npm: _npmController.text,
      kelas: _kelasController.text,
      prodi: _prodiController.text,
      jenisKelamin: _jenisKelamin,
    );

    if (widget.isEdit && widget.index != null) {
      // --- LOGIKA UPDATE (EDIT) ---
      listJson[widget.index!] = mhsBaru.toJson();
      await prefs.setStringList('data_mhs_lengkap', listJson);

      if (mounted) {
        // Kalau edit, kita kembali ke halaman list agar user melihat perubahannya
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data berhasil diperbarui!")),
        );
      }
    } else {
      // --- LOGIKA CREATE (BARU) ---
      listJson.add(mhsBaru.toJson());
      await prefs.setStringList('data_mhs_lengkap', listJson);

      // Kita TIDAK pakai Navigator.pop disini, supaya user bisa input lagi.
      // Cukup bersihkan form saja.
      _namaController.clear();
      _alamatController.clear();
      _npmController.clear();
      _kelasController.clear();
      _prodiController.clear();

      // Reset jenis kelamin ke default
      setState(() {
        _jenisKelamin = 'Laki-laki';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data tersimpan! Silakan input data berikutnya."),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? "Edit Data" : "Input Data"),
        backgroundColor: widget.isEdit ? Colors.orange : Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: "Nama Lengkap",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _npmController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "NPM",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _kelasController,
              decoration: const InputDecoration(
                labelText: "Kelas",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _prodiController,
              decoration: const InputDecoration(
                labelText: "Program Studi",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _alamatController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Alamat",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // Pilihan Jenis Kelamin
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Jenis Kelamin:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: RadioListTile(
                    title: const Text("Laki-laki"),
                    value: "Laki-laki",
                    groupValue: _jenisKelamin,
                    onChanged: (val) {
                      setState(() {
                        _jenisKelamin = val.toString();
                      });
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile(
                    title: const Text("Perempuan"),
                    value: "Perempuan",
                    groupValue: _jenisKelamin,
                    onChanged: (val) {
                      setState(() {
                        _jenisKelamin = val.toString();
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.isEdit ? Colors.orange : Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: _simpanData,
              child: Text(widget.isEdit ? "UPDATE DATA" : "SIMPAN DATA"),
            ),
          ],
        ),
      ),
    );
  }
}
