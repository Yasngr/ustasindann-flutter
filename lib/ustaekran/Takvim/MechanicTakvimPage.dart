import 'package:flutter/material.dart';

class MechanicTakvimPage extends StatefulWidget {
  const MechanicTakvimPage({super.key});

  @override
  State<MechanicTakvimPage> createState() => _MechanicTakvimPageState();
}

class _MechanicTakvimPageState extends State<MechanicTakvimPage> {
  DateTime _seciliGun = DateTime.now();

  final Map<String, List<Map<String, dynamic>>> _randevular = {
    _bugunKey(): [
      {'saat': '09:00', 'musteri': 'Ahmet K.', 'arac': 'Toyota Corolla', 'servis': 'Motor Onarımı', 'durum': 'aktif', 'fiyat': '2.850 ₺'},
      {'saat': '13:30', 'musteri': 'Zeynep M.', 'arac': 'Ford Focus', 'servis': 'Fren Balata', 'durum': 'bekliyor', 'fiyat': '950 ₺'},
      {'saat': '16:00', 'musteri': 'Mehmet S.', 'arac': 'BMW 320i', 'servis': 'Periyodik Bakım', 'durum': 'bekliyor', 'fiyat': '1.500 ₺'},
    ],
  };

  static String _bugunKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  String _gunKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  List<Map<String, dynamic>> get _seciliGunRandevular =>
      _randevular[_gunKey(_seciliGun)] ?? [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Çalışma Takvimi',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: Color(0xFFFF6B35)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCalendarHeader(),
          _buildWeekRow(),
          Expanded(
            child: _seciliGunRandevular.isEmpty
                ? _buildEmpty()
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _seciliGunRandevular.length,
              itemBuilder: (_, i) => _buildAppointmentCard(_seciliGunRandevular[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader() {
    final aylar = ['', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.chevron_left_rounded, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey),
            onPressed: () => setState(() =>
            _seciliGun = DateTime(_seciliGun.year, _seciliGun.month - 1)),
          ),
          Text(
            '${aylar[_seciliGun.month]} ${_seciliGun.year}',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey),
          ),
          IconButton(
            icon: Icon(Icons.chevron_right_rounded, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey),
            onPressed: () => setState(() =>
            _seciliGun = DateTime(_seciliGun.year, _seciliGun.month + 1)),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekRow() {
    final gunler = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    // Bu haftanın başlangıcını bul
    final bugun = DateTime.now();
    final haftaBasi = bugun.subtract(Duration(days: bugun.weekday - 1));

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
      child: Row(
        children: List.generate(7, (i) {
          final gun = haftaBasi.add(Duration(days: i));
          final isSecili = _gunKey(gun) == _gunKey(_seciliGun);
          final isBugun = _gunKey(gun) == _bugunKey();
          final varRandevu = _randevular.containsKey(_gunKey(gun));

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _seciliGun = gun),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSecili ? const Color(0xFFFF6B35) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      gunler[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSecili ? Colors.white : Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${gun.day}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isSecili ? Colors.white : isBugun ? const Color(0xFFFF6B35) : Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (varRandevu)
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: isSecili ? Colors.white : const Color(0xFFFF6B35),
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      const SizedBox(height: 5),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> r) {
    final durum = r['durum'] as String;
    final color = durum == 'aktif' ? const Color(0xFF2F80ED) : const Color(0xFFE67E22);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          // Saat göstergesi
          Column(
            children: [
              Container(
                width: 56,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  r['saat'] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          // Sol çizgi
          Container(width: 3, height: 60, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 14),
          // Detay
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r['servis'] as String,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey)),
                const SizedBox(height: 3),
                Text('${r['musteri']} · ${r['arac']}',
                    style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        durum == 'aktif' ? 'Devam Ediyor' : 'Bekliyor',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
                      ),
                    ),
                    const Spacer(),
                    Text(r['fiyat'] as String,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_rounded, size: 64, color: Color(0xFFD0D0E8)),
          const SizedBox(height: 12),
          Text('Bu gün için randevu yok', style: TextStyle(color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey, fontSize: 15)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {},
            icon: Icon(Icons.add_rounded, size: 18),
            label: Text('Randevu Ekle'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B35),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}