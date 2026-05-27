import 'package:flutter/material.dart';
import 'package:ustasindann_app/core/services/api_service.dart';

class IslerimPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const IslerimPage({super.key, required this.user});

  @override
  State<IslerimPage> createState() => _IslerimPageState();
}

class _IslerimPageState extends State<IslerimPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _aktif = [];
  List<Map<String, dynamic>> _bekleyen = [];
  List<Map<String, dynamic>> _gecmis = [];
  bool _loading = true;
  // İşlem devam eden talep ID'leri — tekrar basılmasını engeller
  final Set<int> _processingIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _loading = true);
    try {
      final int customerId = widget.user['id'] as int? ?? 1;
      final requests = await ApiService.getRequestsByCustomer(customerId);
      final aktif = <Map<String, dynamic>>[];
      final bekleyen = <Map<String, dynamic>>[];
      final gecmis = <Map<String, dynamic>>[];

      // Profil ID → isim cache (tekrar sorgu atmamak için)
      final Map<int, String> profileIdToName = {};

      for (final r in requests) {
        final status = (r['status'] as String? ?? '').toUpperCase();

        // Bir ustaya atanmış tüm statüler için usta adını çek
        if (['ACCEPTED', 'IN_PROGRESS', 'COMPLETED', 'PAID'].contains(status)) {
          try {
            final targets = await ApiService.getTargetsByServiceRequest(r['id'] as int);
            if (targets.isNotEmpty) {
              // mechanicId = MechanicProfile.id (hem int hem double gelebilir)
              final rawMId = targets[0]['mechanicId'];
              final mId = rawMId is int ? rawMId : (rawMId as num?)?.toInt();
              if (mId != null) {
                if (!profileIdToName.containsKey(mId)) {
                  // Yeni endpoint: profil ID → direkt fullName
                  final name = await ApiService.getMechanicNameByProfileId(mId);
                  if (name != null && name.isNotEmpty) {
                    profileIdToName[mId] = name;
                  }
                }
                final name = profileIdToName[mId];
                if (name != null && name.isNotEmpty) {
                  r['mechanicName'] = name;
                }
              }
            }
          } catch (_) {}
        }

        if (status == 'IN_PROGRESS' || status == 'ACCEPTED') {
          aktif.add(r);
        } else if (status == 'PENDING') {
          bekleyen.add(r);
        } else if (status == 'COMPLETED') {
          aktif.add(r);
        } else {
          gecmis.add(r);
        }
      }

      if (mounted) {
        setState(() {
          _aktif = aktif;
          _bekleyen = bekleyen;
          _gecmis = gecmis;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Veriler yüklenemedi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING': return 'Yanıt Bekleniyor';
      case 'ACCEPTED': return 'Kabul Edildi';
      case 'IN_PROGRESS': return 'Devam Ediyor';
      case 'COMPLETED': return 'Aracınız Hazır!';
      case 'PAID': return 'Ödendi ✅';
      case 'CANCELLED': return 'İptal Edildi';
      case 'REJECTED': return 'Reddedildi';
      default: return status;
    }
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING': return const Color(0xFFE67E22);
      case 'ACCEPTED':
      case 'IN_PROGRESS': return const Color(0xFF2F80ED);
      case 'COMPLETED': return const Color(0xFF27AE60);
      case 'PAID': return const Color(0xFF27AE60);
      case 'CANCELLED':
      case 'REJECTED': return const Color(0xFFE74C3C);
      default: return Colors.grey;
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
        title: Text('İşlerim',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.bodyLarge?.color)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2F80ED)),
            onPressed: _loadRequests,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF2F80ED),
          unselectedLabelColor: Theme.of(context).textTheme.labelLarge?.color,
          indicatorColor: const Color(0xFF2F80ED),
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(text: 'Aktif (${_aktif.length})'),
            Tab(text: 'Bekleyen (${_bekleyen.length})'),
            const Tab(text: 'Geçmiş'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2F80ED)))
          : TabBarView(
        controller: _tabController,
        children: [
          _buildList(_aktif, emptyMsg: 'Aktif işiniz yok'),
          _buildList(_bekleyen, emptyMsg: 'Bekleyen talebiniz yok'),
          _buildList(_gecmis, emptyMsg: 'Geçmiş işiniz yok'),
        ],
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> list, {required String emptyMsg}) {
    if (list.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.work_outline_rounded, size: 64, color: Color(0xFFD0D0E8)),
          const SizedBox(height: 12),
          Text(emptyMsg, style: TextStyle(
              color: Theme.of(context).textTheme.labelLarge?.color, fontSize: 15)),
        ]),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadRequests,
      color: const Color(0xFF2F80ED),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (_, i) => _buildJobCard(list[i]),
      ),
    );
  }

  Widget _buildJobCard(Map<String, dynamic> job) {
    final status = job['status'] as String? ?? 'PENDING';
    final statusUp = status.toUpperCase();
    final color = _statusColor(status);
    final title = job['title'] as String? ?? 'Servis Talebi';
    final category = job['category'] as String? ?? '';
    final createdAt = job['createdAt'] as String? ?? '';
    final shortDate = createdAt.length >= 10 ? createdAt.substring(0, 10) : createdAt;
    final id = job['id'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.build_rounded, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                  color: Theme.of(context).textTheme.bodyLarge?.color)),
              if (category.isNotEmpty)
                Text(category, style: TextStyle(fontSize: 12,
                    color: Theme.of(context).textTheme.labelLarge?.color)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(_statusLabel(status),
                  style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
            ),
          ]),

          const SizedBox(height: 12),
          Divider(height: 1, color: Theme.of(context).dividerColor),
          const SizedBox(height: 10),

          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
              child: Row(children: [
                Icon(
                  job['mechanicName'] != null ? Icons.engineering_rounded : Icons.tag_rounded,
                  size: 13,
                  color: job['mechanicName'] != null
                      ? const Color(0xFF2F80ED)
                      : Theme.of(context).textTheme.labelLarge?.color,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    job['mechanicName'] != null
                        ? 'Usta: ${job['mechanicName']}'
                        : 'Talep #$id',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: job['mechanicName'] != null ? FontWeight.w600 : FontWeight.normal,
                      color: job['mechanicName'] != null
                          ? const Color(0xFF2F80ED)
                          : Theme.of(context).textTheme.labelLarge?.color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ]),
            ),
            Row(children: [
              Icon(Icons.access_time_rounded, size: 13,
                  color: Theme.of(context).textTheme.labelLarge?.color),
              const SizedBox(width: 4),
              Text(shortDate, style: TextStyle(fontSize: 12,
                  color: Theme.of(context).textTheme.labelLarge?.color)),
            ]),
          ]),

          // Aracınız Hazır — Teslim Al & Öde butonu
          if (statusUp == 'COMPLETED') ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF27AE60).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF27AE60).withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                const Icon(Icons.check_circle_rounded, color: Color(0xFF27AE60), size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Aracınız hazır! Teslim alıp ödemeyi onaylayın.',
                      style: TextStyle(color: Color(0xFF27AE60), fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            Builder(builder: (ctx) {
              final isProcessing = _processingIds.contains(id as int?);
              return Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isProcessing ? null : () => _showDisputeDialog(id as int),
                    icon: const Icon(Icons.report_outlined, size: 15),
                    label: const Text('Sorun Bildir', style: TextStyle(fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFE74C3C),
                      side: const BorderSide(color: Color(0xFFE74C3C)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: isProcessing
                        ? null
                        : () => _showPaymentBottomSheet(id as int, title, job['mechanicName'] as String? ?? 'Bilinmeyen Usta'),
                    icon: isProcessing
                        ? const SizedBox(
                        width: 15, height: 15,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.payment_rounded, size: 15),
                    label: Text(
                        isProcessing ? 'İşleniyor...' : 'Teslim Al & Öde',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isProcessing
                          ? const Color(0xFF27AE60).withValues(alpha: 0.5)
                          : const Color(0xFF27AE60),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ]);
            }),
          ],


          // PAID — ödendi mesajı
          if (statusUp == 'PAID') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF27AE60).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF27AE60).withValues(alpha: 0.3)),
              ),
              child: const Row(children: [
                Icon(Icons.check_circle_rounded, color: Color(0xFF27AE60), size: 16),
                SizedBox(width: 8),
                Text('Ödeme tamamlandı. ✅',
                    style: TextStyle(color: Color(0xFF27AE60), fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ],

          // ACCEPTED — kabul mesajı
          if (statusUp == 'ACCEPTED') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF2F80ED).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF2F80ED).withValues(alpha: 0.3)),
              ),
              child: const Row(children: [
                Icon(Icons.check_circle_rounded, color: Color(0xFF2F80ED), size: 16),
                SizedBox(width: 8),
                Text('Usta talebinizi kabul etti, iş başladı!',
                    style: TextStyle(color: Color(0xFF2F80ED), fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ],

          // REJECTED mesajı
          if (statusUp == 'REJECTED') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE74C3C).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE74C3C).withValues(alpha: 0.3)),
              ),
              child: const Row(children: [
                Icon(Icons.cancel_rounded, color: Color(0xFFE74C3C), size: 16),
                SizedBox(width: 8),
                Text('Usta talebinizi reddetti.',
                    style: TextStyle(color: Color(0xFFE74C3C), fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ],

          // İptal butonu — sadece PENDING
          if (statusUp == 'PENDING') ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () async {
                  final ok = await ApiService.updateServiceRequestStatus(id as int, 'CANCELLED');
                  if (ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Talep iptal edildi'),
                          backgroundColor: Color(0xFFE74C3C)),
                    );
                    _loadRequests();
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE74C3C),
                  side: const BorderSide(color: Color(0xFFE74C3C)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Talebi İptal Et'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showPaymentBottomSheet(int serviceRequestId, String title, String mechanicName) async {
    if (_processingIds.contains(serviceRequestId)) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ödeme Yap', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color)),
            const SizedBox(height: 8),
            // Usta bilgisi satırı
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2F80ED).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF2F80ED).withValues(alpha: 0.25)),
              ),
              child: Row(children: [
                const Icon(Icons.engineering_rounded, color: Color(0xFF2F80ED), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                      children: [
                        const TextSpan(text: 'Hizmet alınan usta: '),
                        TextSpan(
                          text: mechanicName,
                          style: const TextStyle(
                            color: Color(0xFF2F80ED),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 6),
            Text('"$title" işi için ödeme yapıyorsunuz.', style: const TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 20),
            _buildCreditCard(
              bankName: 'Garanti BBVA',
              cardNumber: '**** **** **** 4589',
              expiry: '12/25',
              cardHolder: 'KAYITLI KARTIM',
              color1: const Color(0xFF27AE60),
              color2: const Color(0xFF2ECC71),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF27AE60),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _processPayment(serviceRequestId);
                },
                child: const Text('Ödemeyi Tamamla', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCreditCard({
    required String bankName,
    required String cardNumber,
    required String expiry,
    required String cardHolder,
    required Color color1,
    required Color color2,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color1, color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color1.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                bankName,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.credit_card, color: Colors.white, size: 28),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            cardNumber,
            style: const TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 2, fontFamily: 'monospace'),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kart Sahibi', style: TextStyle(color: Colors.white70, fontSize: 10)),
                  Text(cardHolder, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SKT', style: TextStyle(color: Colors.white70, fontSize: 10)),
                  Text(expiry, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment(int serviceRequestId) async {
    if (mounted) setState(() => _processingIds.add(serviceRequestId));

    try {
      // 1. Mevcut ödeme kaydını ara
      Map<String, dynamic>? payment =
      await ApiService.getPaymentByServiceRequest(serviceRequestId);

      // 2. Zaten tamamlanmışsa SR'ı PAID yap ve bitir
      if (payment != null && payment['status'] == 'COMPLETED') {
        await ApiService.updateServiceRequestStatus(serviceRequestId, 'PAID');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ödeme zaten onaylanmış, talep kapatıldı. ✅'),
              backgroundColor: Color(0xFF27AE60),
            ),
          );
          _loadRequests();
        }
        return;
      }

      // 3. Ödeme yoksa mechanic'i bul ve oluştur
      if (payment == null) {
        final targets = await ApiService.getTargetsByServiceRequest(serviceRequestId);
        final mechanicId = targets.isNotEmpty
            ? (targets[0]['mechanicId'] as int? ?? 0)
            : 0;

        payment = await ApiService.createPaymentForRequest(
          serviceRequestId: serviceRequestId,
          customerId: widget.user['id'] as int? ?? 0,
          mechanicId: mechanicId,
        );
      }

      if (payment == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ödeme kaydı oluşturulamadı. Lütfen tekrar deneyin.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // 4. Ödemeyi onayla
      final ok = await ApiService.confirmPayment(payment['id'] as int);
      // 5. Her durumda SR'ı PAID yap (hem başarı hem idempotent durum)
      await ApiService.updateServiceRequestStatus(serviceRequestId, 'PAID');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok
                ? '✅ Ödeme onaylandı! Para ustanın hesabına geçti.'
                : 'Ödeme durumu güncellendi.'),
            backgroundColor: const Color(0xFF27AE60),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _loadRequests();
      }
    } finally {
      // İşlem bitti — kilidi kaldır
      if (mounted) setState(() => _processingIds.remove(serviceRequestId));
    }
  }

  Future<void> _showDisputeDialog(int serviceRequestId) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sorun Bildir'),
        content: const Text('Araçla ilgili bir sorun mu var? Ödeme askıya alınacak ve destek ekibimiz sizi arayacak.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Vazgeç')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final payment = await ApiService.getPaymentByServiceRequest(serviceRequestId);
              if (payment != null) {
                await ApiService.disputePayment(payment['id'] as int);
              }
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sorun bildirildi. Ekibimiz sizi arayacak.'),
                    backgroundColor: Color(0xFFE67E22),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE74C3C)),
            child: const Text('Bildir', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}