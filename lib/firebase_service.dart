import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ===== PRODUK =====
  static Stream<List<Map<String, dynamic>>> streamProduk() {
    return _db.collection('produk').snapshots().map((snap) =>
        snap.docs.map((d) => {...d.data(), 'id': d.id}).toList());
  }

  static Future<void> tambahProduk(Map<String, dynamic> produk) async {
    await _db.collection('produk').add(produk);
  }

  static Future<void> hapusProduk(String id) async {
    await _db.collection('produk').doc(id).delete();
  }

  // ===== TRANSAKSI =====
  static Future<void> simpanTransaksi(Map<String, dynamic> transaksi) async {
    await _db.collection('transaksi').add(transaksi);
  }

  static Stream<List<Map<String, dynamic>>> streamTransaksi() {
    return _db
        .collection('transaksi')
        .orderBy('waktu', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {...d.data(), 'id': d.id}).toList());
  }

  // ===== USERS =====
  static Stream<List<Map<String, dynamic>>> streamUsers() {
    return _db.collection('users').snapshots().map((snap) =>
        snap.docs.map((d) => {...d.data(), 'id': d.id}).toList());
  }

  static Future<Map<String, dynamic>?> login(String username, String password) async {
    try {
      final query = await _db
          .collection('users')
          .where('username', isEqualTo: username)
          .where('password', isEqualTo: password)
          .limit(1)
          .get();
      if (query.docs.isEmpty) return null;
      return {...query.docs.first.data(), 'id': query.docs.first.id};
    } catch (e) {
      return null;
    }
  }

  static Future<void> tambahUser(Map<String, dynamic> user) async {
    await _db.collection('users').add(user);
  }

  static Future<void> hapusUser(String id) async {
    await _db.collection('users').doc(id).delete();
  }

  // ===== INISIALISASI DATA AWAL =====
  static Future<void> inisialisasiDataAwal() async {
    final users = await _db.collection('users').limit(1).get();
    if (users.docs.isNotEmpty) return;

    await _db.collection('users').add({'username': 'owner', 'password': 'owner123', 'role': 'owner', 'nama': 'Owner'});
    await _db.collection('users').add({'username': 'manager', 'password': 'manager123', 'role': 'manager', 'nama': 'Manager'});
    await _db.collection('users').add({'username': 'kasir1', 'password': 'kasir123', 'role': 'kasir', 'nama': 'Kasir 1'});

    final produkList = [
      {'nama': 'Nescafe', 'harga': 5000, 'kategori': 'Kopi'},
      {'nama': 'Neslo', 'harga': 9000, 'kategori': 'Kopi'},
      {'nama': 'Kopi Gula Aren', 'harga': 7000, 'kategori': 'Kopi'},
      {'nama': 'Goodday Freeze', 'harga': 5000, 'kategori': 'Kopi'},
      {'nama': 'Americano', 'harga': 5000, 'kategori': 'Kopi'},
      {'nama': 'Royal Choco', 'harga': 6000, 'kategori': 'Latte'},
      {'nama': 'Matcha', 'harga': 6000, 'kategori': 'Latte'},
      {'nama': 'Matcha Coffee', 'harga': 8000, 'kategori': 'Latte'},
      {'nama': 'Strawberry', 'harga': 6000, 'kategori': 'Latte'},
      {'nama': 'Taro', 'harga': 6000, 'kategori': 'Latte'},
      {'nama': 'Ayam Katsu', 'harga': 10000, 'kategori': 'Jajanan'},
      {'nama': 'Piscok', 'harga': 10000, 'kategori': 'Jajanan'},
      {'nama': 'Lumpia Ubi Keju', 'harga': 10000, 'kategori': 'Jajanan'},
      {'nama': 'Kentang Goreng', 'harga': 7000, 'kategori': 'Jajanan'},
      {'nama': 'Es Teh', 'harga': 3000, 'kategori': 'Lainnya'},
      {'nama': 'Thai Tea', 'harga': 6000, 'kategori': 'Lainnya'},
      {'nama': 'Milk Tea', 'harga': 5000, 'kategori': 'Lainnya'},
      {'nama': 'Lychee Ice', 'harga': 8000, 'kategori': 'Lainnya'},
    ];
    for (var p in produkList) {
      await _db.collection('produk').add(p);
    }
  }
}