import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class HutangScreen extends StatefulWidget {
  const HutangScreen({super.key});

  @override
  State<HutangScreen> createState() => _HutangScreenState();
}

class _HutangScreenState extends State<HutangScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<HutangPiutang> _list = [];
  final _formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await StorageService.getHutang();
    setState(() => _list = data);
  }

  @override
  Widget build(BuildContext context) {
    final hutang = _list.where((h) => h.tipe == 'hutang' && !h.sudahLunas).toList();
    final piutang = _list.where((h) => h.tipe == 'piutang' && !h.sudahLunas).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hutang & Piutang'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'Hutang (\${hutang.length})'),
            Tab(text: 'Piutang (\${piutang.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahHutang,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(hutang, 'hutang'),
          _buildList(piutang, 'piutang'),
        ],
      ),
    );
  }

  Widget _buildList(List<HutangPiutang> list, String tipe) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.account_balance_wallet, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('Tidak ada \$tipe aktif', style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) => _buildCard(list[i]),
    );
  }

  Widget _buildCard(HutangPiutang h) {
    final isHutang = h.tipe == 'hutang';
    final color = isHutang ? AppTheme.expenseColor : AppTheme.incomeColor;
    final isJatuhTempo = h.tanggalJatuhTempo.isBefore(DateTime.now());

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.1),
                  child: Text(
                    h.nama[0].toUpperCase(),
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(h.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(
                        isHutang ? 'Kamu berhutang' : 'Kamu berpiutang',
                        style: TextStyle(color: color, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatter.format(h.jumlah),
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  isJatuhTempo ? Icons.warning_amber : Icons.calendar_today,
                  size: 14,
                  color: isJatuhTempo ? Colors.orange : Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  'Jatuh tempo: \${DateFormat('d MMM yyyy', 'id_ID').format(h.tanggalJatuhTempo)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isJatuhTempo ? Colors.orange : Colors.grey,
                    fontWeight: isJatuhTempo ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            if (h.catatan != null) ...[
              const SizedBox(height: 4),
              Text(h.catatan!, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () async {
                    await StorageService.hapusHutang(h.id);
                    _loadData();
                  },
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Hapus'),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () async {
                    h.sudahLunas = true;
                    await StorageService.updateHutang(h);
                    _loadData();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ditandai sudah lunas!'),
                          backgroundColor: AppTheme.primaryColor,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Lunas'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _tambahHutang() async {
    final namaController = TextEditingController();
    final jumlahController = TextEditingController();
    final catatanController = TextEditingController();
    String tipe = 'hutang';
    DateTime jatuhTempo = DateTime.now().add(const Duration(days: 7));

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tambah Hutang/Piutang',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Hutang'),
                      selected: tipe == 'hutang',
                      onSelected: (_) => setModalState(() => tipe = 'hutang'),
                      selectedColor: AppTheme.expenseColor,
                      labelStyle: TextStyle(
                        color: tipe == 'hutang' ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Piutang'),
                      selected: tipe == 'piutang',
                      onSelected: (_) => setModalState(() => tipe = 'piutang'),
                      selectedColor: AppTheme.incomeColor,
                      labelStyle: TextStyle(
                        color: tipe == 'piutang' ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: jumlahController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Jumlah (Rp)',
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: 'Rp ',
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: jatuhTempo,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setModalState(() => jatuhTempo = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.grey, size: 20),
                      const SizedBox(width: 12),
                      Text('Jatuh tempo: \${DateFormat('d MMM yyyy', 'id_ID').format(jatuhTempo)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: catatanController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  prefixIcon: Icon(Icons.note),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (namaController.text.isEmpty || jumlahController.text.isEmpty) return;
                    final hutang = HutangPiutang(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      nama: namaController.text,
                      jumlah: double.parse(jumlahController.text),
                      tipe: tipe,
                      tanggalJatuhTempo: jatuhTempo,
                      catatan: catatanController.text.isEmpty ? null : catatanController.text,
                    );
                    await StorageService.simpanHutang(hutang);
                    if (mounted) Navigator.pop(ctx);
                    _loadData();
                  },
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
