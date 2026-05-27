import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import 'BildirimlerPage.dart';
import 'KisiselBilgilerPage.dart';
import 'OdemeYontemleriPage.dart';
import 'GizlilikGuvenlikPage.dart';
import 'YardimDestekPage.dart';

class ProfilPage extends StatefulWidget {
  final Map<String, dynamic> user;

  const ProfilPage({super.key, required this.user});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  int _vehicleCount = 0;
  bool _loadingCount = true;

  int? get _userId {
    final value = widget.user['id'] ?? widget.user['userId'];
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  @override
  void initState() {
    super.initState();
    _fetchVehicleCount();
  }

  Future<void> _fetchVehicleCount() async {
    final userId = _userId;
    if (userId == null) {
      if (mounted) setState(() => _loadingCount = false);
      return;
    }
    try {
      final data = await ApiService.getVehiclesByUserId(userId);
      if (mounted) {
        setState(() {
          _vehicleCount = data.length;
          _loadingCount = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingCount = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullName = widget.user['fullName'] ?? 'Kullanıcı';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(context, fullName),
          SliverToBoxAdapter(child: _buildStats(context)),
          SliverToBoxAdapter(child: _buildMenuSection(context)),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(BuildContext context, String fullName) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey, Color(0xFF2F80ED)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF2F80ED), Color(0xFF56CCF2)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Center(
                    child: Text(
                      fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  fullName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Araç Sahibi',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStats(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildStatCard(context, '8', 'Toplam İş', const Color(0xFF2F80ED)),
          const SizedBox(width: 10),
          _buildStatCard(context, '4.8', 'Puan', const Color(0xFFFFB800)),
          const SizedBox(width: 10),
          // Araç sayısı: API'den dinamik gelir
          _buildStatCard(
            context,
            _loadingCount ? '…' : '$_vehicleCount',
            'Araç',
            const Color(0xFF27AE60),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    final menuItems = [
      {'icon': Icons.person_outline_rounded, 'label': 'Kişisel Bilgiler', 'color': const Color(0xFF2F80ED)},
      {'icon': Icons.notifications_outlined, 'label': 'Bildirimler', 'color': const Color(0xFF9B59B6)},
      {'icon': Icons.payment_rounded, 'label': 'Ödeme Yöntemleri', 'color': const Color(0xFF27AE60)},
      {'icon': Icons.shield_outlined, 'label': 'Gizlilik ve Güvenlik', 'color': const Color(0xFFE67E22)},
      {'icon': Icons.help_outline_rounded, 'label': 'Yardım & Destek', 'color': const Color(0xFF1ABC9C)},
      {'icon': Icons.logout_rounded, 'label': 'Çıkış Yap', 'color': const Color(0xFFE74C3C)},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3)),
          ],
        ),
        child: Column(
          children: menuItems.asMap().entries.map((e) {
            final i = e.key;
            final item = e.value;
            final color = item['color'] as Color;
            final isLast = i == menuItems.length - 1;
            return Column(
              children: [
                ListTile(
                  onTap: () {
                    if (item['label'] == 'Kişisel Bilgiler') {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => KisiselBilgilerPage(user: widget.user)));
                    } else if (item['label'] == 'Bildirimler') {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => BildirimlerPage(user: widget.user)));
                    } else if (item['label'] == 'Ödeme Yöntemleri') {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const OdemeYontemleriPage()));
                    } else if (item['label'] == 'Gizlilik ve Güvenlik') {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const GizlilikGuvenlikPage()));
                    } else if (item['label'] == 'Yardım & Destek') {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const YardimDestekPage()));
                    } else if (item['label'] == 'Çıkış Yap') {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text('Çıkış Yap'),
                          content: Text('Hesabınızdan çıkış yapmak istediğinize emin misiniz?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text('İptal'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Çıkış yapılıyor...')),
                                );
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE74C3C)),
                              child: Text('Çıkış Yap', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item['icon'] as IconData, color: color, size: 20),
                  ),
                  title: Text(
                    item['label'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isLast ? const Color(0xFFE74C3C) : Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                    ),
                  ),
                  trailing: isLast
                      ? null
                      : Icon(Icons.chevron_right_rounded, color: Color(0xFFB0B0C8)),
                ),
                if (!isLast) Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5F5F5)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}