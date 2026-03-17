import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/transaksi_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Transaksi> _transaksiList = [];
  final _formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await StorageService.getTransaksi();
    setState(() => _transaksiList = data);
  }

  double get _totalPemasukan => _transaksiList
      .where((t) => t.tipe == 'pemasukan')
      .fold(0, (sum, t) => sum + t.jumlah);

  double get _totalPengeluaran => _transaksiList
      .where((t) => t.tipe == 'pengeluaran')
      .fold(0, (sum, t) => sum + t.jumlah);

  double get _saldo => _totalPemasukan - _totalPengeluaran;

  List<Transaksi> get _transaksiHariIni {
    final today = DateTime.now();
    return _transaksiList.where((t) =>
        t.tanggal.year == today.year &&
        t.tanggal.month == today.month &&
        t.tanggal.day == today.day).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keuangan UMKM', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData)
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSaldoCard(),
              const SizedBox(height: 16),
              _buildRingkasanRow(),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Transaksi Hari Ini',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text('${_transaksiHariIni.length} transaksi',
                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 8),
              if (_transaksiHariIni.isEmpty)
                _buildEmptyState()
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _transaksiHariIni.length,
                  itemBuilder: (_, i) => TransaksiItem(
                    transaksi: _transaksiHariIni[i],
                    onDelete: () async {
                      await StorageService.hapusTransaksi(_transaksiHariIni[i].id);
                      _loadData();
                    },
                  ),
                ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaldoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, Color(0xFF2EA866)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Saldo Bersih', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            _formatter.format(_saldo),
            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now()),
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildRingkasanRow() {
    return Row(
      children: [
        Expanded(child: _buildRingkasanCard('Pemasukan', _totalPemasukan, Icons.arrow_downward, AppTheme.incomeColor, const Color(0xFFE8F5E9))),
        const SizedBox(width: 12),
        Expanded(child: _buildRingkasanCard('Pengeluaran', _totalPengeluaran, Icons.arrow_upward, AppTheme.expenseColor, const Color(0xFFFFEBEE))),
      ],
    );
  }

  Widget _buildRingkasanCard(String label, double amount, IconData icon, Color color, Color bg) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: color, size: 16),
                ),
                const SizedBox(width: 8),
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            Text(_formatter.format(amount),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('Belum ada transaksi hari ini', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            const Text('Tap tombol + untuk menambah', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}