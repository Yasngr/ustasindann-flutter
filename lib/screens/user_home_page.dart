import 'package:flutter/material.dart';

import 'ai_chat_page.dart';                              // aynı klasör (lib/screens/)
import '../aracsahibi/Ustalar/NearbyMechanicsPage.dart'; // lib/aracsahibi/Ustalar/
import '../aracsahibi/Garaj/GarajPage.dart';             // lib/aracsahibi/Garaj/
import '../aracsahibi/İşlerim/IslerimPage.dart';         // lib/aracsahibi/İşlerim/
import '../aracsahibi/Profil/ProfilPage.dart';           // lib/aracsahibi/Profil/
import '../aracsahibi/Profil/BildirimlerPage.dart';      // lib/aracsahibi/Profil/
import '../core/theme/app_theme.dart';                   // lib/core/theme/
import '../widgets/weekly_top_mechanic_card.dart';       // ✅ YENİ — Haftanın Ustası kartı

class UserHomePage extends StatefulWidget {
  final Map<String, dynamic> user;

  const UserHomePage({super.key, required this.user});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final String fullName = widget.user['fullName'] ?? 'Kullanıcı';
    final String firstName = fullName.split(' ').first;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(firstName)),
                SliverToBoxAdapter(child: _buildAIAnalysisCard(context)),
                SliverToBoxAdapter(child: _buildQuickActions()),
                // ✅ YENİ — Haftanın Ustası kartı (şimdilik Düzce/Merkez sabit)
                const SliverToBoxAdapter(
                  child: WeeklyTopMechanicCard(
                    city: 'Düzce',
                    district: 'Merkez',
                  ),
                ),
                SliverToBoxAdapter(child: _buildActiveJobsSection()),
                SliverToBoxAdapter(child: _buildNearbyMechanicsPreview()),
                SliverToBoxAdapter(child: _buildRoutineChecks()),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
          NearbyMechanicsPage(user: widget.user),
          GarajPage(user: widget.user),
          IslerimPage(user: widget.user),
          ProfilPage(user: widget.user),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _selectedIndex == 0 ? _buildEmergencyButton(context) : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // ──────────────────────────────────────────────
  // HEADER
  // ──────────────────────────────────────────────
  Widget _buildHeader(String firstName) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Merhaba, $firstName 👋',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Aracınız nasıl?',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: AppTheme.themeNotifier,
                    builder: (context, mode, child) {
                      final isDark = mode == ThemeMode.dark ||
                          (mode == ThemeMode.system &&
                              MediaQuery.of(context).platformBrightness == Brightness.dark);
                      return _buildIconButton(
                        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                            () {
                          AppTheme.themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
                        },
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildIconButton(Icons.notifications_outlined, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => BildirimlerPage(user: widget.user)),
                    );
                  }),
                  const SizedBox(width: 8),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2F80ED), Color(0xFF56CCF2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildVehicleCard(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  // ARAÇ KARTI
  // ──────────────────────────────────────────────
  Widget _buildVehicleCard() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = 2;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
              const Color(0xFF16213E)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Toyota Corolla 2020',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '81 ABC 123 · Benzin',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF27AE60).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF27AE60).withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Text(
                    'Sağlıklı',
                    style: TextStyle(
                      color: Color(0xFF27AE60),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '45.000 km',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  // AI ANALİZ KARTI
  // ──────────────────────────────────────────────
  Widget _buildAIAnalysisCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AiChatPage()),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2F80ED), Color(0xFF1266D6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2F80ED).withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '🤖  Yapay Zeka',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Arıza Tespiti',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sorunuzu yazın veya fotoğraf çekin,\nYZ anında analiz etsin.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Analizi Başlat',
                            style: TextStyle(
                              color: Color(0xFF2F80ED),
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: Color(0xFF2F80ED),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.psychology_rounded, size: 42, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  // HIZLI ERİŞİM
  // ──────────────────────────────────────────────
  Widget _buildQuickActions() {
    final actions = [
      {
        'icon': Icons.map_rounded,
        'label': 'Yakındaki\nUstalar',
        'color': const Color(0xFFFF6B35),
        'bg': const Color(0xFFFFF0EB),
      },
      {
        'icon': Icons.work_rounded,
        'label': 'Aktif\nİşlerim',
        'color': const Color(0xFF9B59B6),
        'bg': const Color(0xFFF5EEFB),
      },
      {
        'icon': Icons.history_rounded,
        'label': 'Servis\nGeçmişi',
        'color': const Color(0xFF27AE60),
        'bg': const Color(0xFFEAFBF0),
      },
      {
        'icon': Icons.local_offer_rounded,
        'label': 'Tekliflerim',
        'color': const Color(0xFFE67E22),
        'bg': const Color(0xFFFFF8F0),
      },
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hızlı Erişim',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: actions.map((a) {
              return _buildQuickActionItem(
                icon: a['icon'] as IconData,
                label: a['label'] as String,
                color: a['color'] as Color,
                bg: a['bg'] as Color,
                onTap: () {
                  if (a['label'] == 'Yakındaki\nUstalar') {
                    setState(() {
                      _selectedIndex = 1;
                    });
                  } else if (a['label'] == 'Aktif\nİşlerim') {
                    setState(() {
                      _selectedIndex = 3;
                    });
                  } else if (a['label'] == 'Servis\nGeçmişi') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Servis geçmişi yakında eklenecek')),
                    );
                  } else if (a['label'] == 'Tekliflerim') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tekliflerim yakında eklenecek')),
                    );
                  }
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem({
    required IconData icon,
    required String label,
    required Color color,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  // AKTİF İŞLER
  // ──────────────────────────────────────────────
  Widget _buildActiveJobsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aktif İşlerim',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedIndex = 3;
                  });
                },
                child: const Text(
                  'Tümünü Gör',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF2F80ED),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildActiveJobCard(
            title: 'Motor Arıza Onarımı',
            mechanic: 'Yılmaz Oto Servis',
            status: 'Devam Ediyor',
            statusColor: const Color(0xFF2F80ED),
            date: 'Bugün, 14:30',
            price: '1.850 ₺',
          ),
        ],
      ),
    );
  }

  Widget _buildActiveJobCard({
    required String title,
    required String mechanic,
    required String status,
    required Color statusColor,
    required String date,
    required String price,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = 3;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.build_rounded, color: statusColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        mechanic,
                        style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.access_time_rounded,
                        size: 13,
                        color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      date,
                      style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
                    ),
                  ],
                ),
                Text(
                  price,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  // YAKINLARDAKI USTALAR
  // ──────────────────────────────────────────────
  Widget _buildNearbyMechanicsPreview() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Yakındaki Ustalar',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                ),
              ),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Harita görünümü yakında eklenecek')),
                  );
                },
                child: const Text(
                  'Haritada Gör',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF2F80ED),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildMechanicCard(
            name: 'Yılmaz Oto Servis',
            specialty: 'Motor · Fren · Elektrik',
            rating: '4.9',
            reviews: '128',
            distance: '1.2 km',
            price: '350 ₺/saat',
            isAvailable: true,
          ),
          const SizedBox(height: 10),
          _buildMechanicCard(
            name: 'Murat Oto Servis',
            specialty: 'Lastik · Balata · Rot',
            rating: '4.7',
            reviews: '89',
            distance: '2.4 km',
            price: '280 ₺/saat',
            isAvailable: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMechanicCard({
    required String name,
    required String specialty,
    required String rating,
    required String reviews,
    required String distance,
    required String price,
    required bool isAvailable,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2F80ED), Color(0xFF56CCF2)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.handyman_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (isAvailable)
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF27AE60),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  specialty,
                  style: TextStyle(
                      fontSize: 11.5,
                      color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFFB800)),
                    const SizedBox(width: 2),
                    Text(
                      rating,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                      ),
                    ),
                    Text(
                      ' ($reviews)',
                      style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.location_on_rounded,
                        size: 12,
                        color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
                    const SizedBox(width: 2),
                    Text(
                      distance,
                      style: TextStyle(
                          fontSize: 11.5,
                          color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: Color(0xFF2F80ED),
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Teklif alma ekranı yakında eklenecek')),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2F80ED),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Teklif Al',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  // RUTİN KONTROLLER
  // ──────────────────────────────────────────────
  Widget _buildRoutineChecks() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rutin Kontroller',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          _buildRoutineItem('Yağ Değişimi', '500 km sonra', 0.85, const Color(0xFFE74C3C)),
          const SizedBox(height: 8),
          _buildRoutineItem('Fren Balataları', '3.200 km sonra', 0.55, const Color(0xFFE67E22)),
          const SizedBox(height: 8),
          _buildRoutineItem('Hava Filtresi', '6.000 km sonra', 0.3, const Color(0xFF27AE60)),
        ],
      ),
    );
  }

  Widget _buildRoutineItem(String title, String subtitle, double progress, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Theme.of(context).dividerColor,
                    color: color,
                    minHeight: 5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            subtitle,
            style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  // BOTTOM NAV
  // ──────────────────────────────────────────────
  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.home_rounded, 'label': 'Ana Sayfa'},
      {'icon': Icons.map_rounded, 'label': 'Ustalar'},
      {'icon': Icons.directions_car_rounded, 'label': 'Garaj'},
      {'icon': Icons.receipt_long_rounded, 'label': 'İşlerim'},
      {'icon': Icons.person_rounded, 'label': 'Profil'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              final isSelected = _selectedIndex == i;
              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF2F80ED).withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 24,
                        color: isSelected
                            ? const Color(0xFF2F80ED)
                            : const Color(0xFFB0B0C8),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          color: isSelected
                              ? const Color(0xFF2F80ED)
                              : const Color(0xFFB0B0C8),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  // ACİL / ÇEKİCİ
  // ──────────────────────────────────────────────
  Widget _buildEmergencyButton(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showEmergencyBottomSheet(context),
      backgroundColor: const Color(0xFFE74C3C),
      elevation: 8,
      icon: const Icon(Icons.local_shipping_rounded, color: Colors.white),
      label: const Text(
        'Çekici Çağır',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }

  void _showEmergencyBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '🚨 Acil Yardım',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Aracınız için en yakın çekici hemen yönlendirilecek.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE74C3C),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: const Text(
                  'Çekici Talep Et',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return Builder(builder: (context) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon,
              size: 22,
              color: Theme.of(context).iconTheme.color ??
                  Theme.of(context).textTheme.bodyMedium?.color ??
                  Colors.grey),
        ),
      );
    });
  }
}