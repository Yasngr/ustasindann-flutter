import 'package:flutter/material.dart';
import 'package:ustasindann_app/core/services/api_service.dart';
import 'package:ustasindann_app/widgets/mechanic_weekly_top_badge.dart';
import 'ServisBilgileriPage.dart';
import 'AdresBilgileriPage.dart';
import 'CalismaSaatleriPage.dart';
import 'UzmanlikAlanlariPage.dart';
import 'BelgelerimPage.dart';
import 'MechanicBildirimlerPage.dart';
import 'MechanicGuvenlikPage.dart';
import 'MechanicYardimDestekPage.dart';
import 'MechanicKartPage.dart';

class MechanicProfilPage extends StatefulWidget {
  final Map<String, dynamic>? user;
  final int? mechanicProfileId;

  const MechanicProfilPage({super.key, this.user, this.mechanicProfileId});

  @override
  State<MechanicProfilPage> createState() => _MechanicProfilPageState();
}

class _MechanicProfilPageState extends State<MechanicProfilPage> {
  // ✅ Uzmanlıklar backend'den çekiliyor
  List<String> _specialties = [];
  bool _loadingSpecialties = true;

  @override
  void initState() {
    super.initState();
    _loadSpecialties();
  }

  Future<void> _loadSpecialties() async {
    final profileId = widget.mechanicProfileId;
    if (profileId == null) {
      setState(() => _loadingSpecialties = false);
      return;
    }
    try {
      final list = await ApiService.getMechanicSpecialties(profileId);
      if (mounted) setState(() { _specialties = list; _loadingSpecialties = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingSpecialties = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Profilim',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.bodyLarge?.color)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: Color(0xFFFF6B35)),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          _buildProfileHeader(context),
          // ✅ YENİ — Haftanın ustası kartı (profil header'ının hemen altında)
          MechanicWeeklyTopBadge(mechanicProfileId: widget.mechanicProfileId),
          const SizedBox(height: 18),
          _buildStatsRow(context),
          const SizedBox(height: 18),
          _sectionTitle(context, 'Servis Bilgileri'),
          _menuTile(
            context,
            Icons.storefront_rounded,
            widget.user?['fullName'] as String? ?? 'Servis Bilgilerim',
            'İşletme adı ve servis bilgileri',
            const ServisBilgileriPage(),
          ),
          _menuTile(
            context,
            Icons.schedule_rounded,
            'Çalışma Saatlerim',
            'Günlük açılış - kapanış saatlerini ayarla',
            CalismaSaatleriPage(mechanicProfileId: widget.mechanicProfileId),
          ),
          _menuTile(context, Icons.location_on_rounded, 'Adres Bilgilerim',
              'Konum ve çalışma bölgesi', const AdresBilgileriPage()),
          _menuTile(
            context,
            Icons.build_rounded,
            'Uzmanlık Alanlarım',
            _specialties.isEmpty ? 'Henüz seçilmedi' : _specialties.join(', '),
            UzmanlikAlanlariPage(mechanicProfileId: widget.mechanicProfileId),
            onReturn: _loadSpecialties, // ✅ Geri dönünce yenile
          ),
          _menuTile(context, Icons.verified_rounded, 'Belgelerim',
              'Ustalık belgesi ve doğrulamalar', const BelgelerimPage()),
          const SizedBox(height: 18),
          _sectionTitle(context, 'Ödeme Bilgileri'),
          _menuTile(
            context,
            Icons.credit_card_rounded,
            'Banka Kartlarım',
            'Kazanç çekimi için kart ekle ve yönet',
            const MechanicKartPage(),
          ),
          const SizedBox(height: 18),
          _sectionTitle(context, 'Hesap'),
          _menuTile(context, Icons.notifications_rounded, 'Bildirimler',
              'Talep ve teklif bildirimleri', const MechanicBildirimlerPage()),
          _menuTile(context, Icons.security_rounded, 'Güvenlik',
              'Şifre ve hesap güvenliği', const MechanicGuvenlikPage()),
          _menuTile(context, Icons.help_rounded, 'Yardım & Destek',
              'Destek talepleri ve sık sorulanlar', const MechanicYardimDestekPage()),
          _menuTile(context, Icons.logout_rounded, 'Çıkış Yap',
              'Hesaptan güvenli çıkış', null, danger: true),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final fullName = widget.user?['fullName'] as String? ?? 'Usta';
    final firstLetter = fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Container(
            width: 68, height: 68,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFF6B35), Color(0xFFFFA726)]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Center(child: Text(firstLetter,
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fullName,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900,
                        color: Theme.of(context).textTheme.bodyLarge?.color)),
                const SizedBox(height: 4),
                Row(children: [
                  Container(width: 7, height: 7,
                      decoration: const BoxDecoration(color: Color(0xFF27AE60), shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  const Text('Çevrimiçi',
                      style: TextStyle(fontSize: 13, color: Color(0xFF27AE60), fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 6),
                // ✅ Uzmanlıklar dinamik olarak gösteriliyor
                _loadingSpecialties
                    ? const SizedBox(
                  height: 14,
                  width: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFFF6B35)),
                )
                    : _specialties.isEmpty
                    ? Text('Uzmanlık alanı seçilmedi',
                    style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.labelLarge?.color,
                        fontStyle: FontStyle.italic))
                    : Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: _specialties.map((s) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFF6B35).withValues(alpha: 0.3)),
                    ),
                    child: Text(s, style: const TextStyle(fontSize: 11, color: Color(0xFFFF6B35), fontWeight: FontWeight.w600)),
                  )).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return Row(children: [
      Expanded(child: _statCard(context, '3', 'Tamamlanan')),
      const SizedBox(width: 10),
      Expanded(child: _statCard(context, '12', 'İş')),
      const SizedBox(width: 10),
      Expanded(child: _statCard(context, '4.9', 'Puanım')),
    ]);
  }

  Widget _statCard(BuildContext context, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Column(children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFFFF6B35))),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.labelLarge?.color)),
      ]),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900,
              color: Theme.of(context).textTheme.bodyLarge?.color)),
    );
  }

  Widget _menuTile(
      BuildContext context,
      IconData icon,
      String title,
      String subtitle,
      Widget? targetPage, {
        bool danger = false,
        Future<void> Function()? onReturn,
      }) {
    final color = danger ? const Color(0xFFE74C3C) : const Color(0xFFFF6B35);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        leading: Container(
          width: 42, height: 42,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: TextStyle(fontWeight: FontWeight.w800,
                color: danger ? color : Theme.of(context).textTheme.bodyLarge?.color)),
        subtitle: Text(subtitle,
            style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.labelLarge?.color)),
        trailing: Icon(Icons.chevron_right_rounded, color: danger ? color : const Color(0xFFB0B0C8)),
        onTap: () async {
          if (danger) {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Çıkış Yap'),
                content: const Text('Hesabınızdan çıkış yapmak istediğinize emin misiniz?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
                  ElevatedButton(
                    onPressed: () { Navigator.pop(ctx); Navigator.of(context).popUntil((r) => r.isFirst); },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE74C3C)),
                    child: const Text('Çıkış Yap', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          } else if (targetPage != null) {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => targetPage));
            // ✅ Sayfadan döndükten sonra uzmanlıkları yenile
            if (onReturn != null) await onReturn();
          }
        },
      ),
    );
  }
}