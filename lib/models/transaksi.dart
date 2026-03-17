class Transaksi {
  final String id;
  final String judul;
  final double jumlah;
  final String kategori;
  final String tipe;
  final DateTime tanggal;
  final String? catatan;

  Transaksi({
    required this.id,
    required this.judul,
    required this.jumlah,
    required this.kategori,
    required this.tipe,
    required this.tanggal,
    this.catatan,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'jumlah': jumlah,
        'kategori': kategori,
        'tipe': tipe,
        'tanggal': tanggal.toIso8601String(),
        'catatan': catatan,
      };

  factory Transaksi.fromJson(Map<String, dynamic> json) => Transaksi(
        id: json['id'],
        judul: json['judul'],
        jumlah: (json['jumlah'] as num).toDouble(),
        kategori: json['kategori'],
        tipe: json['tipe'],
        tanggal: DateTime.parse(json['tanggal']),
        catatan: json['catatan'],
      );
}

class HutangPiutang {
  final String id;
  final String nama;
  final double jumlah;
  final String tipe;
  final DateTime tanggalJatuhTempo;
  final String? catatan;
  bool sudahLunas;

  HutangPiutang({
    required this.id,
    required this.nama,
    required this.jumlah,
    required this.tipe,
    required this.tanggalJatuhTempo,
    this.catatan,
    this.sudahLunas = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'jumlah': jumlah,
        'tipe': tipe,
        'tanggalJatuhTempo': tanggalJatuhTempo.toIso8601String(),
        'catatan': catatan,
        'sudahLunas': sudahLunas,
      };

  factory HutangPiutang.fromJson(Map<String, dynamic> json) => HutangPiutang(
        id: json['id'],
        nama: json['nama'],
        jumlah: (json['jumlah'] as num).toDouble(),
        tipe: json['tipe'],
        tanggalJatuhTempo: DateTime.parse(json['tanggalJatuhTempo']),
        catatan: json['catatan'],
        sudahLunas: json['sudahLunas'] ?? false,
      );
}
