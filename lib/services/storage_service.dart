import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaksi.dart';

class StorageService {
  static const String _transaksiKey = 'transaksi_list';
  static const String _hutangKey = 'hutang_list';

  static Future<List<Transaksi>> getTransaksi() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_transaksiKey);
    if (data == null) return [];
    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((e) => Transaksi.fromJson(e)).toList();
  }

  static Future<void> simpanTransaksi(Transaksi transaksi) async {
    final list = await getTransaksi();
    list.insert(0, transaksi);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_transaksiKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  static Future<void> hapusTransaksi(String id) async {
    final list = await getTransaksi();
    list.removeWhere((e) => e.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_transaksiKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  static Future<List<HutangPiutang>> getHutang() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_hutangKey);
    if (data == null) return [];
    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((e) => HutangPiutang.fromJson(e)).toList();
  }

  static Future<void> simpanHutang(HutangPiutang hutang) async {
    final list = await getHutang();
    list.insert(0, hutang);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_hutangKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  static Future<void> updateHutang(HutangPiutang hutang) async {
    final list = await getHutang();
    final idx = list.indexWhere((e) => e.id == hutang.id);
    if (idx != -1) list[idx] = hutang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_hutangKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  static Future<void> hapusHutang(String id) async {
    final list = await getHutang();
    list.removeWhere((e) => e.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_hutangKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }
}
