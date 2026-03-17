import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class TambahTransaksiScreen extends StatefulWidget {
  const TambahTransaksiScreen({super.key});

  @override
  State<TambahTransaksiScreen> createState() => _TambahTransaksiScreenState();
}

class _TambahTransaksiScreenState extends State<TambahTransaksiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _jumlahController = TextEditingController();
  final _catatanController = TextEditingController();

  String _tipe = 'pemasukan';
  String _kategori = 'Penjualan';
  DateTime _tanggal = DateTime.now();

  final Map<String, List<String>> _kategoriMap = {
    'pemasukan': ['Penjualan', 'Jasa', 'Investasi', 'Lainnya'],
    'pengeluaran': ['Modal', 'Operasional', 'Listrik/Air', 'Gaji', 'Transport', 'Lainnya'],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    _buildTipeButton('pemasukan', 'Pemasukan', Icons.arrow_downward),
                    _buildTipeButton('pengeluaran', 'Pengeluaran', Icons.arrow_upward),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('Keterangan', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _judulController,
                decoration: const InputDecoration(hintText: 'Contoh: Jualan nasi goreng', prefixIcon: Icon(Icons.edit_note)),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              const Text('Jumlah (Rp)', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _jumlahController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(hintText: 'Contoh: 150000', prefixIcon: Icon(Icons.attach_money), prefixText: 'Rp '),
                validator: (v) {
                  if (v!.isEmpty) return 'Wajib diisi';
                  if (double.tryParse(v) == null) return 'Angka tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _kategori,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.category)),
                items: _kategoriMap[_tipe]!.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                onChanged: (v) => setState(() => _kategori = v!),
              ),
              const SizedBox(height: 16),
              const Text('Tanggal', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pilihTanggal,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.grey),
                      const SizedBox(width: 12),
                      Text(DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_tanggal)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Catatan (opsional)', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _catatanController,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Tambahkan catatan...', prefixIcon: Icon(Icons.note)),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _simpan,
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan Transaksi', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipeButton(String tipe, String label, IconData icon) {
    final isSelected = _tipe == tipe;
    final color = tipe == 'pemasukan' ? AppTheme.incomeColor : AppTheme.expenseColor;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _tipe = tipe;
          _kategori = _kategoriMap[tipe]!.first;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 18),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _tanggal = picked);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final transaksi = Transaksi(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      judul: _judulController.text,
      jumlah: double.parse(_jumlahController.text),
      kategori: _kategori,
      tipe: _tipe,
      tanggal: _tanggal,
      catatan: _catatanController.text.isEmpty ? null : _catatanController.text,
    );
    await StorageService.simpanTransaksi(transaksi);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi berhasil disimpan!'), backgroundColor: AppTheme.primaryColor),
      );
      Navigator.pop(context);
    }
  }
}