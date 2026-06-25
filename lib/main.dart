import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'firebase_options.dart';
import 'firebase_service.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Teras Rumah',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB71C1C)),
        useMaterial3: true,
      ),
      home: const HalamanSplash(),
    );
  }
}

class HalamanSplash extends StatefulWidget {
  const HalamanSplash({super.key});

  @override
  State<HalamanSplash> createState() => _HalamanSplashState();
}

class _HalamanSplashState extends State<HalamanSplash> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await FirebaseService.inisialisasiDataAwal();
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final username = prefs.getString('username') ?? '';
    final role = prefs.getString('role') ?? '';
    final nama = prefs.getString('nama') ?? '';
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    if (isLoggedIn && username.isNotEmpty) {
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => HalamanUtama(username: username, role: role, nama: nama),
      ));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => const HalamanLogin(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB71C1C),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.restaurant, color: Colors.white, size: 80),
          ),
          const SizedBox(height: 20),
          const Text('Teras Rumah', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Aplikasi Kasir', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 30),
          const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
        ]),
      ),
    );
  }
}

class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key});

  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  String _error = '';
  bool _loading = false;

  Future<void> _login() async {
    setState(() { _loading = true; _error = ''; });
    final user = await FirebaseService.login(
      _usernameController.text.trim(),
      _passwordController.text.trim(),
    );
    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('username', user['username']);
      await prefs.setString('role', user['role']);
      await prefs.setString('nama', user['nama'] ?? user['username']);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => HalamanUtama(
          username: user['username'],
          role: user['role'],
          nama: user['nama'] ?? user['username'],
        ),
      ));
    } else {
      setState(() { _error = 'Username atau password salah!'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFB71C1C).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.restaurant, color: Color(0xFFB71C1C), size: 48),
              ),
              const SizedBox(height: 16),
              const Text('Teras Rumah', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text('Silakan login untuk melanjutkan', style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 24),
              TextField(
                controller: _usernameController,
                decoration: InputDecoration(
                  labelText: 'Username',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              if (_error.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(_error, style: const TextStyle(color: Colors.red, fontSize: 13)),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB71C1C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Login', style: TextStyle(fontSize: 16)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class HalamanUtama extends StatefulWidget {
  final String username, role, nama;
  const HalamanUtama({super.key, required this.username, required this.role, required this.nama});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _halamanAktif = 0;

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HalamanLogin()));
  }

  @override
  Widget build(BuildContext context) {
    final isKasir = widget.role == 'kasir';
    final isOwner = widget.role == 'owner';

    final List<Widget> halaman = [
      HalamanKasir(kasir: widget.nama),
      if (!isKasir) const HalamanRiwayat(),
      if (!isKasir) const HalamanLaporan(),
      if (isOwner) const HalamanKelolaUser(),
      HalamanKelolaProduk(role: widget.role),
    ];

    final List<BottomNavigationBarItem> navItems = [
      const BottomNavigationBarItem(icon: Icon(Icons.point_of_sale), label: 'Kasir'),
      if (!isKasir) const BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
      if (!isKasir) const BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Laporan'),
      if (isOwner) const BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Karyawan'),
      const BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Produk'),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB71C1C),
        foregroundColor: Colors.white,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Teras Rumah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text('${widget.nama} (${widget.role})', style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout, tooltip: 'Logout'),
        ],
      ),
      body: halaman[_halamanAktif],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _halamanAktif,
        onTap: (i) => setState(() => _halamanAktif = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFB71C1C),
        unselectedItemColor: Colors.grey,
        items: navItems,
      ),
    );
  }
}

class HalamanKasir extends StatefulWidget {
  final String kasir;
  const HalamanKasir({super.key, required this.kasir});

  @override
  State<HalamanKasir> createState() => _HalamanKasirState();
}

class _HalamanKasirState extends State<HalamanKasir> {
  String kategoriDipilih = 'Semua';
  Map<Map<String, dynamic>, int> keranjang = {};
  int diskonPersen = 0;
  int nomorMeja = 1;
  String metodePembayaran = 'Cash';

  int get subtotal => keranjang.entries.fold(0, (s, e) => s + (e.key['harga'] as int) * e.value);
  int get diskonNominal => (subtotal * diskonPersen / 100).round();
  int get total => subtotal - diskonNominal;

  void tambah(Map<String, dynamic> p) {
    setState(() => keranjang[p] = (keranjang[p] ?? 0) + 1);
    _bunyiTambahItem(p['nama']);
  }

  void _bunyiTambahItem(String nama) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text('$nama ditambahkan ke pesanan'),
        ]),
        duration: const Duration(milliseconds: 800),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 80, left: 12, right: 12),
      ),
    );
  }

  void hapus(Map<String, dynamic> p) => setState(() {
    if ((keranjang[p] ?? 0) > 1) {
      keranjang[p] = keranjang[p]! - 1;
    } else {
      keranjang.remove(p);
    }
  });

  Future<void> bayar() async {
    final items = keranjang.entries.map((e) => {
      'nama': e.key['nama'],
      'harga': e.key['harga'],
      'jumlah': e.value,
      'subtotal': (e.key['harga'] as int) * e.value,
    }).toList();

    await FirebaseService.simpanTransaksi({
      'waktu': FieldValue.serverTimestamp(),
      'items': items,
      'subtotal': subtotal,
      'diskon': diskonNominal,
      'total': total,
      'kasir': widget.kasir,
      'meja': nomorMeja,
      'metodePembayaran': metodePembayaran,
    });

    // Notifikasi HP
    await NotificationService.tampilkanNotifikasi(
      judul: 'Transaksi Berhasil! 🎉',
      isi: 'Meja $nomorMeja • Rp $total via $metodePembayaran • Kasir: ${widget.kasir}',
    );

    setState(() { keranjang.clear(); diskonPersen = 0; metodePembayaran = 'Cash'; });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('Transaksi berhasil! Pembayaran: $metodePembayaran'),
          ]),
          backgroundColor: const Color(0xFFB71C1C),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void tampilkanStruk() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Column(children: [
            Icon(Icons.receipt_long, color: Color(0xFFB71C1C), size: 32),
            SizedBox(height: 8),
            Text('Teras Rumah', style: TextStyle(fontWeight: FontWeight.bold)),
          ]),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Divider(thickness: 2),
              ...keranjang.entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text('${e.key['nama']} x${e.value}', style: const TextStyle(fontSize: 13))),
                  Text('Rp ${(e.key['harga'] as int) * e.value}'),
                ]),
              )),
              const Divider(),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Subtotal'), Text('Rp $subtotal'),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                const Text('Diskon: '),
                SizedBox(
                  width: 55,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(suffixText: '%', isDense: true, border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                    onChanged: (val) => setStateDialog(() => setState(() => diskonPersen = int.tryParse(val) ?? 0)),
                  ),
                ),
                const SizedBox(width: 8),
                Text('- Rp $diskonNominal', style: const TextStyle(color: Colors.green)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                const Text('Meja: '),
                SizedBox(
                  width: 55,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(isDense: true, border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                    onChanged: (val) => setState(() => nomorMeja = int.tryParse(val) ?? 1),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              const Text('Metode Pembayaran:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: ['Cash', 'Transfer', 'QRIS'].map((metode) {
                final dipilih = metode == metodePembayaran;
                return GestureDetector(
                  onTap: () => setStateDialog(() => setState(() => metodePembayaran = metode)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: dipilih ? const Color(0xFFB71C1C) : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: dipilih ? const Color(0xFFB71C1C) : Colors.grey[300]!),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                        metode == 'Cash' ? Icons.money : metode == 'Transfer' ? Icons.account_balance : Icons.qr_code,
                        size: 16,
                        color: dipilih ? Colors.white : Colors.grey[700],
                      ),
                      const SizedBox(width: 6),
                      Text(metode, style: TextStyle(color: dipilih ? Colors.white : Colors.grey[700], fontWeight: FontWeight.w600)),
                    ]),
                  ),
                );
              }).toList()),
              if (metodePembayaran == 'QRIS') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(children: [
                    const Text('Scan QRIS untuk membayar', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset('assets/qris_dana.png', height: 150, errorBuilder: (_, _, _) =>
                        Container(
                          height: 150, width: 150,
                          color: Colors.grey[200],
                          child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.qr_code, size: 60, color: Colors.grey),
                            Text('QRIS', style: TextStyle(color: Colors.grey)),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Total: Rp $total', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFB71C1C))),
                  ]),
                ),
              ],
              const Divider(thickness: 2),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Rp $total', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFB71C1C))),
              ]),
            ]),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () { Navigator.pop(context); bayar(); },
                child: Text('Bayar via $metodePembayaran', style: const TextStyle(fontSize: 16)),
              ),
            ),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Kembali')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kategoriList = ['Semua', 'Kopi', 'Latte', 'Jajanan', 'Lainnya'];
    final jumlahKeranjang = keranjang.values.fold(0, (a, b) => a + b);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(children: [
        Container(
          color: const Color(0xFFB71C1C),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Pesanan', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Stack(children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                  onPressed: keranjang.isEmpty ? null : tampilkanStruk,
                ),
                if (jumlahKeranjang > 0) Positioned(
                  right: 6, top: 6,
                  child: CircleAvatar(radius: 9, backgroundColor: Colors.yellow[700],
                    child: Text('$jumlahKeranjang', style: const TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.bold))),
                ),
              ]),
            ]),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Total Pesanan', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text('Rp $total', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFB71C1C))),
                ]),
                ElevatedButton.icon(
                  onPressed: keranjang.isEmpty ? null : tampilkanStruk,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB71C1C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.payment, size: 18),
                  label: const Text('Bayar'),
                ),
              ]),
            ),
          ]),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: kategoriList.length,
              itemBuilder: (context, i) {
                final kat = kategoriList[i];
                final dipilih = kat == kategoriDipilih;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => kategoriDipilih = kat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: dipilih ? const Color(0xFFB71C1C) : Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: dipilih ? const Color(0xFFB71C1C) : Colors.grey[300]!),
                      ),
                      child: Text(kat, style: TextStyle(color: dipilih ? Colors.white : Colors.grey[700], fontWeight: dipilih ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirebaseService.streamProduk(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final produk = kategoriDipilih == 'Semua' ? snap.data! : snap.data!.where((p) => p['kategori'] == kategoriDipilih).toList();
              if (produk.isEmpty) return Center(child: Text('Tidak ada produk', style: TextStyle(color: Colors.grey[500])));
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: produk.length,
                itemBuilder: (context, i) {
                  final p = produk[i];
                  final j = keranjang[p] ?? 0;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(color: const Color(0xFFB71C1C).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.fastfood, color: Color(0xFFB71C1C), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p['nama'], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          Text('Rp ${p['harga']}', style: const TextStyle(color: Color(0xFFB71C1C), fontWeight: FontWeight.bold)),
                        ])),
                        if (j > 0) Row(children: [
                          GestureDetector(
                            onTap: () => hapus(p),
                            child: Container(
                              width: 28, height: 28,
                              decoration: BoxDecoration(border: Border.all(color: const Color(0xFFB71C1C)), borderRadius: BorderRadius.circular(6)),
                              child: const Icon(Icons.remove, size: 16, color: Color(0xFFB71C1C)),
                            ),
                          ),
                          SizedBox(width: 28, child: Center(child: Text('$j', style: const TextStyle(fontWeight: FontWeight.bold)))),
                        ]),
                        GestureDetector(
                          onTap: () => tambah(p),
                          child: Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(color: const Color(0xFFB71C1C), borderRadius: BorderRadius.circular(6)),
                            child: const Icon(Icons.add, size: 16, color: Colors.white),
                          ),
                        ),
                      ]),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}

class HalamanRiwayat extends StatelessWidget {
  const HalamanRiwayat({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirebaseService.streamTransaksi(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (snap.data!.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Belum ada transaksi', style: TextStyle(color: Colors.grey[500], fontSize: 16)),
          ]));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: snap.data!.length,
            itemBuilder: (context, i) {
              final t = snap.data![i];
              final waktu = t['waktu'] != null ? (t['waktu'] as Timestamp).toDate() : DateTime.now();
              final waktuStr = '${waktu.day}/${waktu.month}/${waktu.year} ${waktu.hour}:${waktu.minute.toString().padLeft(2, '0')}';
              final metode = t['metodePembayaran'] ?? 'Cash';
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ExpansionTile(
                  leading: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: const Color(0xFFB71C1C).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Icon(
                      metode == 'Cash' ? Icons.money : metode == 'Transfer' ? Icons.account_balance : Icons.qr_code,
                      color: const Color(0xFFB71C1C),
                    ),
                  ),
                  title: Text('Rp ${t['total']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB71C1C))),
                  subtitle: Text('$waktuStr • $metode • Meja ${t['meja']}', style: const TextStyle(fontSize: 11)),
                  children: [
                    ...(t['items'] as List).map((item) => ListTile(
                      dense: true,
                      title: Text('${item['nama']} x${item['jumlah']}'),
                      trailing: Text('Rp ${item['subtotal']}'),
                    )),
                    if ((t['diskon'] ?? 0) > 0) ListTile(
                      dense: true,
                      title: const Text('Diskon', style: TextStyle(color: Colors.green)),
                      trailing: Text('- Rp ${t['diskon']}', style: const TextStyle(color: Colors.green)),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class HalamanLaporan extends StatelessWidget {
  const HalamanLaporan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirebaseService.streamTransaksi(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final riwayat = snap.data!;
          if (riwayat.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.bar_chart, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Belum ada data', style: TextStyle(color: Colors.grey[500])),
          ]));
          }

          final totalOmzet = riwayat.fold(0, (s, t) => s + (t['total'] as int));
          final totalTransaksi = riwayat.length;
          Map<String, int> omzetMetode = {};
          Map<String, int> penjualanProduk = {};
          for (var t in riwayat) {
            final metode = t['metodePembayaran'] ?? 'Cash';
            omzetMetode[metode] = (omzetMetode[metode] ?? 0) + (t['total'] as int);
            for (var item in (t['items'] as List)) {
              penjualanProduk[item['nama']] = (penjualanProduk[item['nama']] ?? 0) + (item['jumlah'] as int);
            }
          }
          final top5 = (penjualanProduk.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(5).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: _KartuInfo(judul: 'Total Omzet', nilai: 'Rp $totalOmzet', ikon: Icons.attach_money, warna: const Color(0xFFB71C1C))),
                const SizedBox(width: 12),
                Expanded(child: _KartuInfo(judul: 'Transaksi', nilai: '$totalTransaksi', ikon: Icons.receipt, warna: Colors.blue[700]!)),
              ]),
              const SizedBox(height: 16),
              if (omzetMetode.isNotEmpty) ...[
                const Text('Omzet per Metode Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(children: omzetMetode.entries.map((e) {
                  final ikon = e.key == 'Cash' ? Icons.money : e.key == 'Transfer' ? Icons.account_balance : Icons.qr_code;
                  final warna = e.key == 'Cash' ? Colors.green : e.key == 'Transfer' ? Colors.blue : Colors.purple;
                  return Expanded(child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _KartuInfo(judul: e.key, nilai: 'Rp ${e.value}', ikon: ikon, warna: warna),
                  ));
                }).toList()),
                const SizedBox(height: 24),
              ],
              if (top5.isNotEmpty) ...[
                const Text('Produk Terlaris', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      height: 200,
                      child: BarChart(BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (top5.first.value * 1.3).toDouble(),
                        barGroups: top5.asMap().entries.map((e) => BarChartGroupData(
                          x: e.key,
                          barRods: [BarChartRodData(toY: e.value.value.toDouble(), color: const Color(0xFFB71C1C), width: 28, borderRadius: BorderRadius.circular(4))],
                        )).toList(),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, meta) {
                              final i = val.toInt();
                              if (i >= top5.length) return const Text('');
                              final nama = top5[i].key;
                              return Padding(padding: const EdgeInsets.only(top: 4), child: Text(nama.length > 7 ? '${nama.substring(0, 7)}..' : nama, style: const TextStyle(fontSize: 9)));
                            },
                          )),
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                      )),
                    ),
                  ),
                ),
              ],
            ]),
          );
        },
      ),
    );
  }
}

class _KartuInfo extends StatelessWidget {
  final String judul, nilai;
  final IconData ikon;
  final Color warna;
  const _KartuInfo({required this.judul, required this.nilai, required this.ikon, required this.warna});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: warna.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(ikon, color: warna, size: 24),
          ),
          const SizedBox(height: 6),
          Text(nilai, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: warna), textAlign: TextAlign.center),
          Text(judul, style: const TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

class HalamanKelolaUser extends StatelessWidget {
  const HalamanKelolaUser({super.key});

  void tampilkanFormTambah(BuildContext context) {
    final namaController = TextEditingController();
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    String roleDipilih = 'kasir';
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Tambah Karyawan', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: namaController, decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: usernameController, decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: roleDipilih,
              decoration: const InputDecoration(labelText: 'Role', border: OutlineInputBorder()),
              items: ['kasir', 'manager', 'owner'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
              onChanged: (val) => setState(() => roleDipilih = val!),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB71C1C), foregroundColor: Colors.white),
              onPressed: () async {
                if (namaController.text.isNotEmpty && usernameController.text.isNotEmpty) {
                  await FirebaseService.tambahUser({
                    'nama': namaController.text,
                    'username': usernameController.text,
                    'password': passwordController.text,
                    'role': roleDipilih,
                  });
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Tambah'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirebaseService.streamUsers(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return Stack(children: [
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: snap.data!.length,
              itemBuilder: (context, i) {
                final u = snap.data![i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFB71C1C).withValues(alpha: 0.1),
                      child: Text(u['nama'][0].toUpperCase(), style: const TextStyle(color: Color(0xFFB71C1C), fontWeight: FontWeight.bold)),
                    ),
                    title: Text(u['nama'], style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('@${u['username']} • ${u['role']}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async => await FirebaseService.hapusUser(u['id']),
                    ),
                  ),
                );
              },
            ),
            Positioned(
              bottom: 16, right: 16,
              child: FloatingActionButton(
                backgroundColor: const Color(0xFFB71C1C),
                foregroundColor: Colors.white,
                onPressed: () => tampilkanFormTambah(context),
                child: const Icon(Icons.add),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

class HalamanKelolaProduk extends StatelessWidget {
  final String role;
  const HalamanKelolaProduk({super.key, required this.role});

  void tampilkanFormTambah(BuildContext context) {
    final namaController = TextEditingController();
    final hargaController = TextEditingController();
    String kategoriDipilih = 'Kopi';
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Tambah Produk', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: namaController, decoration: const InputDecoration(labelText: 'Nama Produk', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: hargaController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga', border: OutlineInputBorder(), prefixText: 'Rp ')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: kategoriDipilih,
              decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
              items: ['Kopi', 'Latte', 'Jajanan', 'Lainnya'].map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
              onChanged: (val) => setState(() => kategoriDipilih = val!),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB71C1C), foregroundColor: Colors.white),
              onPressed: () async {
                if (namaController.text.isNotEmpty && hargaController.text.isNotEmpty) {
                  await FirebaseService.tambahProduk({
                    'nama': namaController.text,
                    'harga': int.tryParse(hargaController.text) ?? 0,
                    'kategori': kategoriDipilih,
                  });
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Tambah'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bisaEdit = role == 'owner' || role == 'manager';
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirebaseService.streamProduk(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return Stack(children: [
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: snap.data!.length,
              itemBuilder: (context, i) {
                final p = snap.data![i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(color: const Color(0xFFB71C1C).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.fastfood, color: Color(0xFFB71C1C), size: 20),
                    ),
                    title: Text(p['nama'], style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${p['kategori']} • Rp ${p['harga']}', style: const TextStyle(fontSize: 12)),
                    trailing: bisaEdit ? IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          title: const Text('Hapus Produk?'),
                          content: Text('Yakin ingin menghapus ${p['nama']}?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                              onPressed: () async {
                                await FirebaseService.hapusProduk(p['id']);
                                if (context.mounted) Navigator.pop(context);
                              },
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      ),
                    ) : null,
                  ),
                );
              },
            ),
            if (bisaEdit) Positioned(
              bottom: 16, right: 16,
              child: FloatingActionButton(
                backgroundColor: const Color(0xFFB71C1C),
                foregroundColor: Colors.white,
                onPressed: () => tampilkanFormTambah(context),
                child: const Icon(Icons.add),
              ),
            ),
          ]);
        },
      ),
    );
  }
}