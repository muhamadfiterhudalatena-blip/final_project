import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class pageHalaman extends StatefulWidget {
  const pageHalaman({super.key});

  @override
  State<pageHalaman> createState() => _pageHalamanState();
}

class _pageHalamanState extends State<pageHalaman> {
  final Uri url = Uri.parse(
    "http://192.168.1.8/App_Catatan_keuangan_api/Catatan_keuangan.php",
  );

  Future<List<dynamic>> getCatatanKeuangan() async {
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Gagal memuat data");
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> PostCatatanKeuangan(String nominal, String kategori) async {
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"nominal": nominal, "kategori": kategori}),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data["status"] == "sukses") {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Data berhasil ditambahkan"),
              backgroundColor: Colors.green,
            ),
          );

          setState(() {});
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data["message"]),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> deleteCatatan(String id) async {
    final deleteUrl = Uri.parse(
      "http://192.168.1.8/App_Catatan_keuangan_api/Catatan_keuangan.php?id=$id",
    );

    try {
      final response = await http.delete(deleteUrl);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data["status"] == "sukses") {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Data berhasil dihapus"),
              backgroundColor: Colors.green,
            ),
          );

          setState(() {});
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(data["message"])));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void tampilanForm(BuildContext context) {
    final TextEditingController nominalController = TextEditingController();

    final List<String> listKategori = ["Pemasukan", "Jajan"];

    String kategoriDipilih = "Pemasukan";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Tambah Catatan Keuangan",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Nominal",
                      prefixText: "Rp. ",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  DropdownButtonFormField<String>(
                    value: kategoriDipilih,
                    decoration: const InputDecoration(
                      labelText: "Kategori",
                      border: OutlineInputBorder(),
                    ),
                    items: listKategori.map((kategori) {
                      return DropdownMenuItem(
                        value: kategori,
                        child: Text(kategori),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() {
                        kategoriDipilih = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: () async {
                        if (nominalController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Nominal tidak boleh kosong"),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }

                        await PostCatatanKeuangan(
                          nominalController.text,
                          kategoriDipilih,
                        );

                        Navigator.pop(context);

                        setState(() {});
                      },
                      child: const Text("Simpan"),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Selamat Datang"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: FutureBuilder<List<dynamic>>(
        future: getCatatanKeuangan(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Terjadi Kesalahan\n${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada transaksi"));
          }

          List<dynamic> listData = snapshot.data!;

          return ListView.builder(
            itemCount: listData.length,
            itemBuilder: (context, index) {
              var catatan = listData[index];

              bool isPemasukan =
                  catatan["kategori"].toString().toLowerCase() == "pemasukan";

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      isPemasukan ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isPemasukan ? Colors.green : Colors.red,
                    ),
                  ),

                  title: Text(
                    "Rp. ${catatan["nominal"]}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Text(catatan["kategori"]),

                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) {
                          return AlertDialog(
                            title: const Text("Hapus Data"),
                            content: const Text(
                              "Yakin ingin menghapus data ini?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text("Batal"),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                onPressed: () async {
                                  Navigator.pop(context);

                                  await deleteCatatan(catatan["id"].toString());

                                  setState(() {});
                                },
                                child: const Text(
                                  "Hapus",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        onPressed: () {
          tampilanForm(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
