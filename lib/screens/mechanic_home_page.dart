import 'package:flutter/material.dart';
import '../core/services/api_service.dart';
import '../ustaekran/İşlerim/MechanicIslerimPage.dart';
import '../ustaekran/Takvim/MechanicTakvimPage.dart';
import '../ustaekran/Kazanç/MechanicKazancPage.dart';
import '../ustaekran/Profil/MechanicProfilPage.dart';
import '../ustaekran/Profil/MechanicBildirimlerPage.dart';
import '../widgets/mechanic_weekly_top_badge.dart'; // ✅ YENİ

class MechanicHomePage extends StatefulWidget {
  final Map<String, dynamic> user;
  const MechanicHomePage({super.key, required this.user});

  @override
  State<MechanicHomePage> createState() => _MechanicHomePageState();
}

class _MechanicHomePageState extends State<MechanicHomePage> {
  int _selectedIndex = 0;
  bool _isAvailable = true;
  List<Map<String, dynamic>> _pendingJobs = [];
  List<Map<String, dynamic>> _activeJobs = [];
  bool _loading = true;
  int? _mechanicProfileId;

  String get _fullName => widget.user['fullName'] as String? ?? 'Usta';
  String get _firstLetter =>
      _fullName.isNotEmpty ? _fullName[0].toUpperCase() : 'U';

  @override
  void initState() {
    super.initState();
    _initMechanicId();
  }

  Future<void> _initMechanicId() async {
    final fromLogin = widget.user['mechanicProfileId'];
    if (fromLogin != null) {
      final id = fromLogin is int
          ? fromLogin
          : int.tryParse(fromLogin.toString());
      if (id != null) {
        setState(() => _mechanicProfileId = id);
        await _loadData();
        return;
      }
    }

    final userId = widget.user['id'];
    final parsedUserId =
    userId is int ? userId : int.tryParse(userId.toString());

    if (parsedUserId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final profile = await ApiService.getMechanicByUserId(parsedUserId);
      if (profile != null && mounted) {
        setState(() {
          _mechanicProfileId = profile['id'] is int
              ? profile['id'] as int
              : int.tryParse(profile['id'].toString());
        });
        await _loadData();
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadData() async {
    if (_mechanicProfileId == null) {
      setState(() => _loading = false);
      return;
    }
    if (!mounted) return;
    setState(() => _loading = true);

    try {
      final requests =
      await ApiService.getRequestsByMechanic(_mechanicProfileId!);
      final pending = <Map<String, dynamic>>[];
      final active = <Map<String, dynamic>>[];

      for (final r in requests) {
        final s = (r['status'] as String? ?? '').toUpperCase();
        if (s == 'PENDING' || s == 'OPEN') {
          pending.add(r);
        } else if (s == 'ACCEPTED' || s == 'IN_PROGRESS') {
          active.add(r);
        }
      }

      if (mounted) {
        setState(() {
          _pendingJobs = pending;
          _activeJobs = active;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _loading
              ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
              : SafeArea(
            child: CustomScrollView(slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              // ✅ YENİ — Haftanın ustası kartı (header'dan hemen sonra)
              SliverToBoxAdapter(
                child: MechanicWeeklyTopBadge(
                  mechanicProfileId: _mechanicProfileId,
                ),
              ),
              SliverToBoxAdapter(child: _buildStatsRow()),
              SliverToBoxAdapter(child: _buildAvailabilityToggle()),
              SliverToBoxAdapter(child: _buildPendingSection()),
              SliverToBoxAdapter(child: _buildActiveSection()),
              SliverToBoxAdapter(child: _buildEarningsCard()),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ]),
          ),
          MechanicIslerimPage(mechanicProfileId: _mechanicProfileId),
          const MechanicTakvimPage(),
          MechanicKazancPage(mechanicProfileId: _mechanicProfileId),
          MechanicProfilPage(user: widget.user, mechanicProfileId: _mechanicProfileId),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Merhaba, $_fullName 👋',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    letterSpacing: -0.5),
              ),
              const SizedBox(height: 2),
              Row(children: [
                Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: Color(0xFF27AE60),
                        shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(
                  'Çevrimiçi · ${_pendingJobs.length} yeni talep',
                  style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF27AE60),
                      fontWeight: FontWeight.w500),
                ),
              ]),
            ],
          ),
          Row(children: [
            _iconBtn(Icons.notifications_outlined, () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MechanicBildirimlerPage()));
            }),
            const SizedBox(width: 8),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)]),
                  borderRadius: BorderRadius.circular(14)),
              child: Center(
                  child: Text(_firstLetter,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16))),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final stats = [
      {
        'v': '${_pendingJobs.length + _activeJobs.length}',
        'l': 'Toplam İş',
        'c': const Color(0xFF27AE60)
      },
      {'v': '${_activeJobs.length}', 'l': 'Aktif', 'c': const Color(0xFF2F80ED)},
      {'v': '4.9', 'l': '128 yorum', 'c': const Color(0xFFFFB800)},
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: stats.asMap().entries.map((e) {
          final s = e.value;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: e.key < 2 ? 10 : 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3))
                  ]),
              child: Column(children: [
                Text(s['v'] as String,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: s['c'] as Color)),
                Text(s['l'] as String,
                    style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).textTheme.labelLarge?.color),
                    textAlign: TextAlign.center),
              ]),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAvailabilityToggle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: _isAvailable
                  ? [const Color(0xFF27AE60), const Color(0xFF2ECC71)]
                  : [const Color(0xFF8A8FA8), const Color(0xFFB0B0C8)]),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(children: [
          const Icon(Icons.work_rounded, color: Colors.white, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isAvailable ? 'Müsait — Talep Alıyorum' : 'Müsait Değil',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15),
                ),
                Text(
                  _isAvailable
                      ? 'Yakınındaki talepler sana gösteriliyor'
                      : 'Aktif et, yeni iş talepleri al',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(
            value: _isAvailable,
            onChanged: (v) => setState(() => _isAvailable = v),
            activeThumbColor: Colors.white,
            activeTrackColor: Colors.white.withValues(alpha: 0.3),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
          ),
        ]),
      ),
    );
  }

  Widget _buildPendingSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Text(
                  'Gelen Arıza Talepleri',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).textTheme.bodyLarge?.color),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C),
                      borderRadius: BorderRadius.circular(10)),
                  child: Text('${_pendingJobs.length}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
              ]),
              TextButton(
                onPressed: () => setState(() => _selectedIndex = 1),
                child: const Text('Tümünü Gör',
                    style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF2F80ED),
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_pendingJobs.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16)),
              child: const Center(
                  child: Text('Bekleyen talep yok',
                      style: TextStyle(color: Color(0xFF8A8FA8)))),
            )
          else
            ..._pendingJobs.map((j) => _buildPendingCard(j)),
        ],
      ),
    );
  }

  Widget _buildPendingCard(Map<String, dynamic> job) {
    final title = job['title'] as String? ?? 'Arıza Bildirimi';
    final category = job['category'] as String? ?? '';
    final date = job['createdAt'] != null
        ? job['createdAt'].toString().substring(0, 10)
        : 'Az önce';
    final jobId = job['id'] is int
        ? job['id'] as int
        : int.tryParse(job['id'].toString()) ?? 0;
    final customerId = job['customerId']?.toString() ?? '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: const Color(0xFF2F80ED).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.directions_car_rounded,
                    color: Color(0xFF2F80ED), size: 24),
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
                          color:
                          Theme.of(context).textTheme.bodyLarge?.color),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Müşteri #$customerId · $category',
                      style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color),
                    ),
                  ],
                ),
              ),
              Text(date,
                  style: TextStyle(
                      fontSize: 11,
                      color:
                      Theme.of(context).textTheme.labelLarge?.color)),
            ]),
            const SizedBox(height: 12),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            const SizedBox(height: 12),
            Row(children: [
              const Spacer(),
              GestureDetector(
                onTap: () async {
                  await ApiService.updateServiceRequestStatus(
                      jobId, 'REJECTED');
                  await _loadData();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE8E8F0))),
                  child: Text('Reddet',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.color)),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () async {
                  await ApiService.updateServiceRequestStatus(
                      jobId, 'ACCEPTED');
                  await _loadData();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF27AE60), Color(0xFF2ECC71)]),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Text('Kabul Et',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSection() {
    if (_activeJobs.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Aktif İşlerim',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.bodyLarge?.color)),
          const SizedBox(height: 12),
          ..._activeJobs.map((j) => _buildActiveCard(j)),
        ],
      ),
    );
  }

  Widget _buildActiveCard(Map<String, dynamic> job) {
    final title = job['title'] as String? ?? 'Aktif İş';
    final date = job['createdAt'] != null
        ? job['createdAt'].toString().substring(0, 10)
        : 'Bugün';
    final jobId = job['id'] is int
        ? job['id'] as int
        : int.tryParse(job['id'].toString()) ?? 0;
    final customerId = job['customerId']?.toString() ?? '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
          borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        Row(children: [
          Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.build_rounded,
                  color: Colors.white, size: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
                Text('Müşteri #$customerId',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: const Color(0xFF2F80ED).withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(8)),
            child: const Text('Devam Ediyor',
                style: TextStyle(
                    color: Color(0xFF56CCF2),
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Icon(Icons.access_time_rounded,
              size: 13, color: Colors.white.withValues(alpha: 0.5)),
          const SizedBox(width: 5),
          Text(date,
              style: TextStyle(
                  fontSize: 12, color: Colors.white.withValues(alpha: 0.5))),
        ]),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              await ApiService.updateServiceRequestStatus(
                  jobId, 'COMPLETED');
              await _loadData();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF27AE60),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0),
            child: const Text('✓  İşi Tamamla',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
          ),
        ),
      ]),
    );
  }

  Widget _buildEarningsCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bu Haftaki Kazancım',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color:
                    Theme.of(context).textTheme.bodyLarge?.color)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: _earningItem('Toplam', '12.500 ₺',
                      const Color(0xFF27AE60),
                      Icons.account_balance_wallet_rounded)),
              const SizedBox(width: 10),
              Expanded(
                  child: _earningItem('Bekleyen', '2.850 ₺',
                      const Color(0xFFE67E22), Icons.pending_rounded)),
              const SizedBox(width: 10),
              Expanded(
                  child: _earningItem(
                      'İş Sayısı',
                      '${_pendingJobs.length + _activeJobs.length}',
                      const Color(0xFF2F80ED),
                      Icons.check_circle_outline_rounded)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _earningItem(
      String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w800, fontSize: 14, color: color)),
        Text(label,
            style: TextStyle(
                fontSize: 10.5,
                color:
                Theme.of(context).textTheme.labelLarge?.color)),
      ]),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.home_rounded, 'label': 'Ana Sayfa'},
      {'icon': Icons.work_rounded, 'label': 'İşlerim'},
      {'icon': Icons.calendar_today_rounded, 'label': 'Takvim'},
      {'icon': Icons.account_balance_wallet_rounded, 'label': 'Kazanç'},
      {'icon': Icons.person_rounded, 'label': 'Profil'},
    ];
    return Container(
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, -4))
          ]),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.asMap().entries.map((e) {
              final isSelected = _selectedIndex == e.key;
              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = e.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFFF6B35).withValues(alpha: 0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(e.value['icon'] as IconData,
                          size: 24,
                          color: isSelected
                              ? const Color(0xFFFF6B35)
                              : const Color(0xFFB0B0C8)),
                      const SizedBox(height: 3),
                      Text(e.value['label'] as String,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isSelected
                                  ? const Color(0xFFFF6B35)
                                  : const Color(0xFFB0B0C8))),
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

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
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
                  offset: const Offset(0, 2))
            ]),
        child: Icon(icon,
            size: 22,
            color: Theme.of(context).textTheme.bodyMedium?.color),
      ),
    );
  }
}