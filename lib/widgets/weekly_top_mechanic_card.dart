import 'package:flutter/material.dart';
import 'package:ustasindann_app/core/services/api_service.dart';

class WeeklyTopMechanicCard extends StatefulWidget {
  final String? city;
  final String? district;
  final VoidCallback? onTap;

  const WeeklyTopMechanicCard({
    super.key,
    required this.city,
    required this.district,
    this.onTap,
  });

  @override
  State<WeeklyTopMechanicCard> createState() => _WeeklyTopMechanicCardState();
}

class _WeeklyTopMechanicCardState extends State<WeeklyTopMechanicCard> {
  Map<String, dynamic>? _topMechanic;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void didUpdateWidget(covariant WeeklyTopMechanicCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.city != widget.city || oldWidget.district != widget.district) {
      _fetch();
    }
  }

  Future<void> _fetch() async {
    if (widget.city == null || widget.district == null) {
      setState(() {
        _topMechanic = null;
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    final data = await ApiService.getWeeklyTopMechanic(
      city: widget.city!,
      district: widget.district!,
    );
    if (mounted) {
      setState(() {
        _topMechanic = data;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.city == null || widget.district == null) return const SizedBox.shrink();
    if (_loading) return _buildSkeleton();
    if (_topMechanic == null) return const SizedBox.shrink();

    final name = _topMechanic!['mechanicName'] as String? ?? 'Usta';
    final rating = _topMechanic!['avgRating'];
    final totalJobs = _topMechanic!['totalJobs'] as int? ?? 0;
    final winCount = _topMechanic!['winCount'] as int? ?? 1;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFB800), Color(0xFFFF6F00)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6F00).withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Arka planda dekoratif kupa ikonu
            Positioned(
              right: -10,
              bottom: -20,
              child: Icon(
                Icons.emoji_events_rounded,
                size: 160,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Üst satır: rozet + ilçe adı ──
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.emoji_events_rounded, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'HAFTANIN USTASI',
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
                      Text(
                        '${widget.district}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // ── Usta bilgileri ──
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.handyman_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 3),
                                Text(
                                  rating != null ? rating.toString() : '5.0',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: Colors.white.withValues(alpha: 0.9),
                                  size: 14,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '$totalJobs iş',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Kaç kez haftanın ustası olduğunu gösteren rozet
                      if (winCount > 1)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${winCount}x',
                            style: const TextStyle(
                              color: Color(0xFFFF6F00),
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // ── Alt bilgi bandı ──
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.local_fire_department_rounded,
                            color: Colors.white, size: 14),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Bu hafta zirvede! İndirimli komisyon avantajı sende.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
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
    );
  }

  Widget _buildSkeleton() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      height: 150,
      decoration: BoxDecoration(
        color: const Color(0xFFE8E8F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFFFF6F00),
          ),
        ),
      ),
    );
  }
}