import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaksi.dart';
import '../theme/app_theme.dart';

class TransaksiItem extends StatelessWidget {
  final Transaksi transaksi;
  final VoidCallback onDelete;

  const TransaksiItem({super.key, required this.transaksi, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaksi.tipe == 'pemasukan';
    final color = isIncome ? AppTheme.incomeColor : AppTheme.expenseColor;
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: color, size: 20),
        ),
        title: Text(transaksi.judul, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${transaksi.kategori} • ${DateFormat('d MMM, HH:mm', 'id_ID').format(transaksi.tanggal)}', style: const TextStyle(fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${isIncome ? '+' : '-'}${formatter.format(transaksi.jumlah)}',
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
              onPressed: () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Hapus Transaksi?'),
                  content: const Text('Data ini akan dihapus permanen.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                    ElevatedButton(
                      onPressed: () { Navigator.pop(context); onDelete(); },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}