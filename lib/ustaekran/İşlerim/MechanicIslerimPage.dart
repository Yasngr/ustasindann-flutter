import 'package:flutter/material.dart';
import 'package:ustasindann_app/core/services/api_service.dart';

class MechanicIslerimPage extends StatefulWidget {
  final int? mechanicProfileId;
  const MechanicIslerimPage({super.key, this.mechanicProfileId});

  @override
  State<MechanicIslerimPage> createState() => _MechanicIslerimPageState();
}

class _MechanicIslerimPageState extends State<MechanicIslerimPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _bekleyen = [];
  List<Map<String, dynamic>> _aktif = [];
  List<Map<String, dynamic>> _tamamlanan = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadRequests();
  }

  @override
  void didUpdateWidget(MechanicIslerimPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mechanicProfileId != widget.mechanicProfileId) _loadRequests();
  }

  Future<void> _loadRequests() async {
    if (widget.mechanicProfileId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    if (mounted) setState(() => _loading = true);
    try {
      final requests = await ApiService.getRequestsByMechanic(widget.mechanicProfileId!);
      final bekleyen = <Map<String, dynamic>>[];
      final aktif = <Map<String, dynamic>>[];
      final tamamlanan = <Map<String, dynamic>>[];

      for (final r in requests) {
        final status = (r['status'] as String? ?? '').toUpperCase();
        if (status == 'PENDING' || status == 'OPEN') {
          bekleyen.add(r);
        } else if (status == 'ACCEPTED' || status == 'IN_PROGRESS') {
          aktif.add(r);
        } else {
          tamamlanan.add(r);
        }
      }

      if (mounted) {
        setState(() {
          _bekleyen = bekleyen;
          _aktif = aktif;
          _tamamlanan = tamamlanan;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Yüklenemedi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _updateStatus(dynamic jobId, String newStatus,
      {String? completionNotes}) async {
    final id = jobId is int ? jobId : int.tryParse(jobId.toString());
    if (id == null) {
      debugPrint('[_updateStatus] ❌ Geçersiz jobId: $jobId');
      return;
    }
    try {
      final ok = await ApiService.updateServiceRequestStatusWithNotes(
          id, newStatus, completionNotes);
      if (ok && mounted) {
        String msg = '';
        Color bg = const Color(0xFF27AE60);
        switch (newStatus) {
          case 'ACCEPTED': msg = '✅ Talep kabul edildi!'; break;
          case 'REJECTED': msg = 'Talep reddedildi.'; bg = const Color(0xFFE74C3C); break;
          case 'IN_PROGRESS': msg = '🔧 İşe başlandı!'; bg = const Color(0xFF2F80ED); break;
          case 'COMPLETED':
            msg = '🎉 İş tamamlandı! Araç sahibinin ödeme onayı bekleniyor.';
            bg = const Color(0xFF27AE60);
            break;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(msg), backgroundColor: bg,
              behavior: SnackBarBehavior.floating),
        );
        await _loadRequests();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Durum güncellenemedi - lütfen tekrar deneyin'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('[_updateStatus] ❌ Exception: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING': return 'Bekliyor';
      case 'ACCEPTED': return 'Kabul Edildi';
      case 'IN_PROGRESS': return 'Devam Ediyor';
      case 'COMPLETED': return 'Tamamlandı';
      case 'PAID': return 'Ödendi ✅';
      case 'CANCELLED': return 'İptal';
      case 'REJECTED': return 'Reddedildi';
      default: return status;
    }
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING': return const Color(0xFFE67E22);
      case 'ACCEPTED': return const Color(0xFF27AE60);
      case 'IN_PROGRESS': return const Color(0xFF2F80ED);
      case 'COMPLETED': return const Color(0xFF27AE60);
      case 'PAID': return const Color(0xFF27AE60);
      case 'CANCELLED': return const Color(0xFF8A8FA8);
      case 'REJECTED': return const Color(0xFFE74C3C);
      default: return const Color(0xFF8A8FA8);
    }
  }

  @override
  void dispose() { _tabController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        title: const Text('İşlerim',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFF6B35)),
            onPressed: _loadRequests,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFFFF6B35),
          unselectedLabelColor: const Color(0xFF8A8FA8),
          indicatorColor: const Color(0xFFFF6B35),
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(text: 'Bekleyen (${_bekleyen.length})'),
            Tab(text: 'Aktif (${_aktif.length})'),
            const Tab(text: 'Tamamlanan'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : TabBarView(
        controller: _tabController,
        children: [
          _buildList(_bekleyen, showApprove: true),
          _buildList(_aktif, showComplete: true),
          _buildList(_tamamlanan, showRating: true),
        ],
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> list,
      {bool showApprove = false, bool showComplete = false, bool showRating = false}) {
    if (list.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.work_outline_rounded, size: 64, color: Color(0xFFD0D0E8)),
          const SizedBox(height: 12),
          Text(
            showApprove ? 'Bekleyen talep yok' : showComplete ? 'Aktif iş yok' : 'Tamamlanan iş yok',
            style: const TextStyle(color: Color(0xFF8A8FA8), fontSize: 15),
          ),
        ]),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadRequests,
      color: const Color(0xFFFF6B35),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (_, i) => _buildCard(list[i],
            showApprove: showApprove, showComplete: showComplete, showRating: showRating),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> job,
      {bool showApprove = false, bool showComplete = false, bool showRating = false}) {
    final status = job['status'] as String? ?? 'PENDING';
    final statusUp = status.toUpperCase();
    final color = _statusColor(status);
    final title = job['title'] as String? ?? 'Arıza Talebi';
    final category = job['category'] as String? ?? '';
    final date = job['createdAt'] != null
        ? job['createdAt'].toString().substring(0, 10)
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(13)),
            child: Icon(Icons.build_rounded, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                color: Theme.of(context).textTheme.bodyLarge?.color)),
            Text('Müşteri #${job['customerId']} · $category',
                style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.labelLarge?.color)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(_statusLabel(status),
                style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
          ),
        ]),

        const SizedBox(height: 10),
        if (date.isNotEmpty) Row(children: [
          const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF8A8FA8)),
          const SizedBox(width: 4),
          Text(date, style: const TextStyle(fontSize: 12, color: Color(0xFF8A8FA8))),
        ]),

        // ── Bekleyen → Onayla / Reddet ───────────────────────────────────────
        if (showApprove) ...[
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: () => _updateStatus(job['id'], 'REJECTED'),
              style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE74C3C),
                  side: const BorderSide(color: Color(0xFFE74C3C)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Reddet', style: TextStyle(fontWeight: FontWeight.w600)),
            )),
            const SizedBox(width: 10),
            Expanded(child: ElevatedButton(
              onPressed: () => _updateStatus(job['id'], 'ACCEPTED'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0),
              child: const Text('Kabul Et', style: TextStyle(fontWeight: FontWeight.w700)),
            )),
          ]),
        ],

        // ── Aktif → İşe Başla veya İşi Tamamla ──────────────────────────────
        if (showComplete) ...[
          const SizedBox(height: 12),
          if (statusUp == 'ACCEPTED')
            SizedBox(width: double.infinity, child: ElevatedButton.icon(
              onPressed: () => _updateStatus(job['id'], 'IN_PROGRESS'),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text('İşe Başla', style: TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F80ED), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 12), elevation: 0),
            ))
          else if (statusUp == 'IN_PROGRESS')
            SizedBox(width: double.infinity, child: ElevatedButton.icon(
              onPressed: () => _showCompleteDialog(job['id'], title),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('İşi Tamamla', style: TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF27AE60), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 12), elevation: 0),
            )),
        ],

        // ── Tamamlanan — ödeme bekliyor mesajı ───────────────────────────────
        if (showRating) ...[
          const SizedBox(height: 10),
          if (statusUp == 'COMPLETED')
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE67E22).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE67E22).withValues(alpha: 0.3)),
              ),
              child: const Row(children: [
                Icon(Icons.hourglass_top_rounded, color: Color(0xFFE67E22), size: 16),
                SizedBox(width: 8),
                Expanded(child: Text('Araç sahibinin ödeme onayı bekleniyor...',
                    style: TextStyle(color: Color(0xFFE67E22), fontSize: 12, fontWeight: FontWeight.w600))),
              ]),
            )
          else if (statusUp == 'PAID')
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF27AE60).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(children: [
                Icon(Icons.check_circle_rounded, color: Color(0xFF27AE60), size: 16),
                SizedBox(width: 8),
                Text('Ödeme alındı! 💰',
                    style: TextStyle(color: Color(0xFF27AE60), fontSize: 12, fontWeight: FontWeight.w700)),
              ]),
            ),
        ],
      ]),
    );
  }

  /// İşi tamamla — açıklama kutulu güzel bottom sheet
  void _showCompleteDialog(dynamic jobId, String title) {
    final TextEditingController notesCtrl = TextEditingController();
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40, height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Başlık
                Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF27AE60).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.check_circle_rounded,
                          color: Color(0xFF27AE60), size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('İşi Tamamla',
                              style: TextStyle(fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1A1A2E))),
                          Text(title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF8A8FA8))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Açıklama başlığı
                const Text('Yapılan İşler', style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E))),
                const SizedBox(height: 4),
                const Text('Müşteriye ne yaptığınızı kısaca anlatın.',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF8A8FA8))),
                const SizedBox(height: 10),

                // Metin kutusu
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F7FA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE8E8F0)),
                  ),
                  child: TextField(
                    controller: notesCtrl,
                    maxLines: 5,
                    maxLength: 500,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      hintText: 'Örn: Yağ değişimi yapıldı, fren balataları kontrol edildi, '
                          'motor temizliği yapıldı...',
                      hintStyle: TextStyle(fontSize: 13, color: Color(0xFFB0B0C8)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                      counterStyle: TextStyle(fontSize: 11, color: Color(0xFFB0B0C8)),
                    ),
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
                  ),
                ),
                const SizedBox(height: 8),

                // Uyarı notu
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE67E22).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFFE67E22).withValues(alpha: 0.25)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 16, color: Color(0xFFE67E22)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tamamlandıktan sonra araç sahibine bildirim gidecek ve ödeme onayı beklenecek.',
                          style: TextStyle(
                              fontSize: 11.5, color: Color(0xFFE67E22),
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Butonlar
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF8A8FA8),
                          side: const BorderSide(color: Color(0xFFE8E8F0)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Vazgeç',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: sending
                            ? null
                            : () async {
                                setModal(() => sending = true);
                                Navigator.pop(ctx);
                                await _updateStatus(
                                  jobId,
                                  'COMPLETED',
                                  completionNotes: notesCtrl.text.trim().isEmpty
                                      ? null
                                      : notesCtrl.text.trim(),
                                );
                              },
                        icon: sending
                            ? const SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.check_rounded, size: 18),
                        label: const Text('İşi Tamamla',
                            style: TextStyle(fontWeight: FontWeight.w700,
                                fontSize: 15)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF27AE60),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}