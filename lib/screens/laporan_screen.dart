import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/transaksi_item.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Transaksi> _semua = [];
  final _formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await StorageService.getTransaksi();
    setState(() => _semua = data);
  }

  List<Transaksi> _filterPeriode(String periode) {
    final now = DateTime.now();
    return _semua.where((t) {
      if (periode == 'harian') {
        return t.tanggal.year == now.year && t.tanggal.month == now.month && t.tanggal.day == now.day;
      } else if (periode == 'mingguan') {
        return t.tanggal.isAfter(now.subtract(const Duration(days: 7)));
      } else {
        return t.tanggal.year == now.year && t.tanggal.month == now.month;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [Tab(text: 'Harian'), Tab(text: 'Mingguan'), Tab(text: 'Bulanan')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLaporan(_filterPeriode('harian'), 'Hari Ini'),
          _buildLaporan(_filterPeriode('mingguan'), '7 Hari Terakhir'),
          _buildLaporan(_filterPeriode('bulanan'), 'Bulan Ini'),
        ],
      ),
    );
  }

  Widget _buildLaporan(List<Transaksi> list, String label) {
    final pemasukan = list.where((t) => t.tipe == 'pemasukan').fold(0.0, (s, t) => s + t.jumlah);
    final pengeluaran = list.where((t) => t.tipe == 'pengeluaran').fold(0.0, (s, t) => s + t.jumlah);
    final laba = pemasukan - pengeluaran;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ringkasan $label', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const Divider(),
                    _buildRow('Total Pemasukan', pemasukan, AppTheme.incomeColor),
                    _buildRow('Total Pengeluaran', pengeluaran, AppTheme.expenseColor),
                    const Divider(),
                    _buildRow(laba >= 0 ? 'Laba Bersih' : 'Rugi', laba.abs(), laba >= 0 ? AppTheme.primaryColor : AppTheme.expenseColor, isBold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.bar_chart, size: 64, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    const Text('Belum ada transaksi', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                itemBuilder: (_, i) => TransaksiItem(
                  transaksi: list[i],
                  onDelete: () async {
                    await StorageService.hapusTransaksi(list[i].id);
                    _loadData();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, double amount, Color color, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 15 : 14)),
          Text(_formatter.format(amount), style: TextStyle(color: color, fontWeight: isBold ? FontWeight.bold : FontWeight.w600, fontSize: isBold ? 15 : 14)),
        ],
      ),
    );
  }
}