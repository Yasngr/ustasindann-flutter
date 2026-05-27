// ════════════════════════════════════════════════════════════════════
// HAFTANIN USTASI BİLDİRİM KARTI — Usta Tarafı
// ════════════════════════════════════════════════════════════════════
//
// Bu dosyayı şuraya kaydet:
//   lib/widgets/mechanic_weekly_top_badge.dart
//
// KULLANIM:
// Usta ana sayfası veya profilde:
//
//   import 'package:ustasindann_app/widgets/mechanic_weekly_top_badge.dart';
//
//   MechanicWeeklyTopBadge(mechanicProfileId: _mechanicProfileId),
//
// Eğer usta haftanın ustası değilse widget hiçbir şey göstermez (gizli kalır).
// ════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:ustasindann_app/core/services/api_service.dart';

class MechanicWeeklyTopBadge extends StatefulWidget {
  final int? mechanicProfileId;

  const MechanicWeeklyTopBadge({
    super.key,
    required this.mechanicProfileId,
  });

  @override
  State<MechanicWeeklyTopBadge> createState() => _MechanicWeeklyTopBadgeState();
}

class _MechanicWeeklyTopBadgeState extends State<MechanicWeeklyTopBadge> {
  Map<String, dynamic>? _topData;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  @override
  void didUpdateWidget(covariant MechanicWeeklyTopBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mechanicProfileId != widget.mechanicProfileId) {
      _checkStatus();
    }
  }

  Future<void> _checkStatus() async {
    if (widget.mechanicProfileId == null) {
      setState(() {
        _topData = null;
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);
    try {
      final data = await ApiService.checkWeeklyTopMechanic(widget.mechanicProfileId!);
      if (mounted) {
        setState(() {
          _topData = (data != null && data['isTop'] == true) ? data : null;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('[MechanicWeeklyTopBadge] Hata: $e');
      if (mounted) {
        setState(() {
          _topData = null;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Profil ID yok veya loading — hiç görünme
    if (widget.mechanicProfileId == null) return const SizedBox.shrink();
    if (_loading) return const SizedBox.shrink();

    // Haftanın ustası değilse hiç görünme
    if (_topData == null || _topData!['isTop'] != true) {
      return const SizedBox.shrink();
    }

    final winCount = _topData!['winCount'] as int? ?? 1;
    final commissionRate = (_topData!['commissionRate'] as num?)?.toDouble() ?? 0.03;
    final commissionPercent = (commissionRate * 100).toStringAsFixed(0);

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB800), Color(0xFFFF6F00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6F00).withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Arka plandaki büyük şeffaf kupa ikonu — dekoratif
          Positioned(
            right: -20,
            top: -30,
            child: Icon(
              Icons.emoji_events_rounded,
              size: 180,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.emoji_events_rounded, color: Colors.white, size: 14),
                          SizedBox(width: 5),
                          Text(
                            'TEBRİKLER!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (winCount > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${winCount}x Kazandınız',
                          style: const TextStyle(
                            color: Color(0xFFFF6F00),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bu Hafta Bölgenin\nZirvesiniz!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Mükemmel hizmetiniz ve yüksek puanınızla bu haftanın ustası oldunuz!',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_fire_department_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Özel İndirim Avantajı',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Bu hafta sadece %$commissionPercent komisyon alınıyor!',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}