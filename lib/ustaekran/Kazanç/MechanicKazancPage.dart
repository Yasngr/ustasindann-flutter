import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/api_service.dart';

class MechanicKazancPage extends StatefulWidget {
  final int? mechanicProfileId;
  const MechanicKazancPage({super.key, this.mechanicProfileId});

  @override
  State<MechanicKazancPage> createState() => _MechanicKazancPageState();
}

class _MechanicKazancPageState extends State<MechanicKazancPage> {
  String _seciliPeriod = 'Bu Hafta';
  final _periods = ['Bu Hafta', 'Bu Ay', 'Bu Yıl'];

  // Tüm ödemeler (ham)
  List<Map<String, dynamic>> _tumIslemler = [];
  bool _loading = true;

  // Period'a göre hesaplanan değerler
  double get _toplamKazanc => _filtreliIslemler
      .where((t) => t['durum'] == 'odendi')
      .fold(0.0, (sum, t) => sum + (t['tutar'] as double));

  int get _tamamlananIs =>
      _filtreliIslemler.where((t) => t['durum'] == 'odendi').length;

  double get _bekleyenOdeme => _tumIslemler
      .where((t) => t['durum'] == 'bekliyor')
      .fold(0.0, (sum, t) => sum + (t['tutar'] as double));

  int get _bekleyenIs =>
      _tumIslemler.where((t) => t['durum'] == 'bekliyor').length;

  List<Map<String, dynamic>> get _filtreliIslemler {
    final now = DateTime.now();
    return _tumIslemler.where((t) {
      final tarihStr = t['tarihRaw'] as String?;
      if (tarihStr == null) return false;
      try {
        final tarih = DateTime.parse(tarihStr);
        switch (_seciliPeriod) {
          case 'Bu Hafta':
            final haftaBasi = now.subtract(Duration(days: now.weekday - 1));
            return tarih.isAfter(DateTime(haftaBasi.year, haftaBasi.month, haftaBasi.day)
                .subtract(const Duration(seconds: 1)));
          case 'Bu Ay':
            return tarih.year == now.year && tarih.month == now.month;
          case 'Bu Yıl':
            return tarih.year == now.year;
        }
      } catch (_) {}
      return false;
    }).toList();
  }

  // Grafik için 7 günlük veri (seçili perioda göre)
  List<double> get _gunlukVeri {
    final veri = List<double>.filled(7, 0.0);
    final now = DateTime.now();
    final haftaBasi = now.subtract(Duration(days: now.weekday - 1));

    for (final t in _tumIslemler.where((t) => t['durum'] == 'odendi')) {
      final tarihStr = t['tarihRaw'] as String?;
      if (tarihStr == null) continue;
      try {
        final tarih = DateTime.parse(tarihStr);
        final diff = tarih.difference(DateTime(haftaBasi.year, haftaBasi.month, haftaBasi.day)).inDays;
        if (diff >= 0 && diff < 7) {
          veri[diff] += (t['tutar'] as double);
        }
      } catch (_) {}
    }
    return veri;
  }

  // Aylık veri (Bu Yıl için)
  List<double> get _aylikVeri {
    final veri = List<double>.filled(12, 0.0);
    final now = DateTime.now();
    for (final t in _tumIslemler.where((t) => t['durum'] == 'odendi')) {
      final tarihStr = t['tarihRaw'] as String?;
      if (tarihStr == null) continue;
      try {
        final tarih = DateTime.parse(tarihStr);
        if (tarih.year == now.year) {
          veri[tarih.month - 1] += (t['tutar'] as double);
        }
      } catch (_) {}
    }
    return veri;
  }

  final _gunLabels  = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  final _ayLabels   = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (widget.mechanicProfileId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final payments = await ApiService.getPaymentsByMechanic(widget.mechanicProfileId!);
      final List<Map<String, dynamic>> islemlerList = [];

      for (var p in payments) {
        final amount = (p['amount'] ?? 0).toDouble();
        final status = p['status'] ?? 'PENDING';
        final customerId = p['customerId'];
        final serviceRequestId = p['serviceRequestId'];
        final rawTarih = p['paidAt'] as String? ?? p['createdAt'] as String? ?? '';

        String musteriAdi = 'Müşteri';
        try {
          if (customerId != null) {
            final user = await ApiService.getUserById(customerId as int);
            if (user != null) {
              musteriAdi = user['fullName'] as String? ?? 'Müşteri';
            }
          }
        } catch (_) {}

        islemlerList.add({
          'musteri':   musteriAdi,
          'servis':    serviceRequestId != null ? 'Servis #$serviceRequestId' : 'Servis',
          'tarih':     rawTarih.length >= 10 ? rawTarih.substring(0, 10) : rawTarih,
          'tarihRaw':  rawTarih,
          'tutar':     amount,
          'durum':     status == 'COMPLETED' ? 'odendi' : 'bekliyor',
        });
      }

      if (mounted) {
        setState(() {
          _tumIslemler = islemlerList.reversed.toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ─── Para Çekme Bottom Sheet ───────────────────────────────────────────────
  void _showParaCekDialog() {
    if (_toplamKazanc <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Çekilebilir bakiyeniz bulunmuyor.'),
          backgroundColor: Color(0xFFE67E22),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final ctrl = TextEditingController(text: _toplamKazanc.toStringAsFixed(2));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateSheet) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: const Color(0xFFE0E0F0), borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 20),

                const Text('Para Çek', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E))),
                const SizedBox(height: 6),
                Text('Çekilebilir bakiye: ${_toplamKazanc.toStringAsFixed(2)} ₺',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF7B7B9D))),
                const SizedBox(height: 20),

                // Kart bilgisi
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF27AE60), Color(0xFF2ECC71)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(children: [
                    Icon(Icons.credit_card_rounded, color: Colors.white, size: 28),
                    SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Garanti BBVA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                      Text('•••• •••• •••• 4521', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.5)),
                    ]),
                    Spacer(),
                    Text('Varsayılan', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ]),
                ),
                const SizedBox(height: 20),

                // Tutar
                const Text('Çekim Tutarı', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF7B7B9D))),
                const SizedBox(height: 8),
                TextFormField(
                  controller: ctrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                  decoration: InputDecoration(
                    prefixText: '₺ ',
                    prefixStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E)),
                    filled: true,
                    fillColor: const Color(0xFFF5F7FA),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFFF6B35), width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E)),
                ),
                const SizedBox(height: 12),

                // Hızlı tutar butonları
                Row(children: [
                  for (final pct in [25, 50, 75, 100])
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          ctrl.text = (_toplamKazanc * pct / 100).toStringAsFixed(2);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('%$pct',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFFF6B35))),
                        ),
                      ),
                    ),
                ]),
                const SizedBox(height: 8),
                const Text(
                  '⚠️  Para çekimleri 1-3 iş günü içinde hesabınıza yatırılır.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF7B7B9D)),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final tutar = double.tryParse(ctrl.text) ?? 0;
                      if (tutar <= 0 || tutar > _toplamKazanc) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Geçersiz tutar'), backgroundColor: Color(0xFFE74C3C), behavior: SnackBarBehavior.floating),
                        );
                        return;
                      }
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('✅ ${tutar.toStringAsFixed(2)} ₺ çekim talebiniz alındı. 1-3 iş günü içinde hesabınıza yatırılacak.'),
                          backgroundColor: const Color(0xFF27AE60),
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 4),
                        ),
                      );
                    },
                    icon: const Icon(Icons.account_balance_rounded, size: 20),
                    label: const Text('Çekimi Onayla', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B35),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Kazancım',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2F80ED)),
            onPressed: _loadData,
          )
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : ListView(
              children: [
                _buildPeriodSelector(),
                _buildSummaryCards(),
                _buildBarChart(),
                _buildParaCekButton(),
                _buildTransactionList(),
                const SizedBox(height: 30),
              ],
            ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: _periods.map((p) {
          final isSelected = _seciliPeriod == p;
          return GestureDetector(
            onTap: () => setState(() => _seciliPeriod = p),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFF6B35) : const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(22),
                boxShadow: isSelected
                    ? [BoxShadow(color: const Color(0xFFFF6B35).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))]
                    : [],
              ),
              child: Text(
                p,
                style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : (Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummaryCards() {
    final cards = [
      {
        'label': 'Toplam Kazanç',
        'value': '${_toplamKazanc.toStringAsFixed(2)} ₺',
        'sub': _seciliPeriod,
        'color': const Color(0xFF27AE60),
        'icon': Icons.account_balance_wallet_rounded,
      },
      {
        'label': 'Tamamlanan İş',
        'value': '$_tamamlananIs',
        'sub': _seciliPeriod,
        'color': const Color(0xFF2F80ED),
        'icon': Icons.check_circle_outline_rounded,
      },
      {
        'label': 'Bekleyen Ödeme',
        'value': '${_bekleyenOdeme.toStringAsFixed(2)} ₺',
        'sub': '$_bekleyenIs iş',
        'color': const Color(0xFFE67E22),
        'icon': Icons.pending_rounded,
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: cards.map((c) {
          final color = c['color'] as Color;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                child: Icon(c['icon'] as IconData, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c['label'] as String,
                      style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey)),
                  const SizedBox(height: 2),
                  Text(c['value'] as String,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(c['sub'] as String,
                    style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
              ),
            ]),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBarChart() {
    final isYil = _seciliPeriod == 'Bu Yıl';
    final veri = isYil ? _aylikVeri : _gunlukVeri;
    final labels = isYil ? _ayLabels : _gunLabels;
    final maxValRaw = veri.reduce((a, b) => a > b ? a : b);
    final maxVal = maxValRaw == 0 ? 1.0 : maxValRaw;
    final bugunIdx = isYil ? DateTime.now().month - 1 : DateTime.now().weekday - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isYil ? 'Aylık Kazanç' : _seciliPeriod == 'Bu Ay' ? 'Haftalık Kazanç' : 'Günlük Kazanç',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(veri.length, (i) {
                  final val = veri[i];
                  final yukseklik = ((val / maxVal) * 100).clamp(4.0, 120.0);
                  final isActive = i == bugunIdx;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (isActive && val > 0)
                        Text(
                          val >= 1000 ? '₺${(val / 1000).toStringAsFixed(1)}k' : '₺${val.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFFFF6B35)),
                        ),
                      const SizedBox(height: 4),
                      Container(
                        width: isYil ? 18 : 26,
                        height: yukseklik,
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFFFF6B35)
                              : (val > 0 ? const Color(0xFFFF6B35).withValues(alpha: 0.35) : const Color(0xFFF0F0F5)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(labels[i],
                          style: TextStyle(fontSize: isYil ? 9 : 11,
                              color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey)),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParaCekButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ElevatedButton.icon(
        onPressed: _showParaCekDialog,
        icon: const Icon(Icons.account_balance_rounded, size: 20),
        label: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Para Çek', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text('Çekilebilir: ${_toplamKazanc.toStringAsFixed(2)} ₺',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
          ],
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _toplamKazanc > 0 ? const Color(0xFFFF6B35) : const Color(0xFFBDBDC8),
          foregroundColor: Colors.white,
          elevation: _toplamKazanc > 0 ? 4 : 0,
          shadowColor: const Color(0xFFFF6B35).withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          minimumSize: const Size(double.infinity, 60),
        ),
      ),
    );
  }

  Widget _buildTransactionList() {
    final liste = _filtreliIslemler;
    if (liste.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.receipt_long_rounded, size: 48, color: Color(0xFFD0D0E8)),
            const SizedBox(height: 12),
            Text('$_seciliPeriod için işlem bulunmuyor',
                style: const TextStyle(color: Colors.grey, fontSize: 14)),
          ]),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('İşlem Geçmişi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey)),
            Text('$_seciliPeriod · ${liste.length} işlem',
                style: const TextStyle(fontSize: 11, color: Color(0xFFFF6B35), fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Column(
              children: liste.asMap().entries.map((e) {
                final i = e.key;
                final t = e.value;
                final odendi = t['durum'] == 'odendi';
                return Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(
                          color: odendi
                              ? const Color(0xFF27AE60).withValues(alpha: 0.1)
                              : const Color(0xFFE67E22).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          odendi ? Icons.check_circle_outline_rounded : Icons.pending_rounded,
                          color: odendi ? const Color(0xFF27AE60) : const Color(0xFFE67E22),
                          size: 20,
                        ),
                      ),
                      title: Text(t['servis'] as String,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13,
                              color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey)),
                      subtitle: Text('${t['musteri']} · ${t['tarih']}',
                          style: TextStyle(fontSize: 11,
                              color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey)),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('+${(t['tutar'] as double).toStringAsFixed(2)} ₺',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14,
                                  color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey)),
                          Text(
                            odendi ? 'Ödendi' : 'Bekliyor',
                            style: TextStyle(
                                fontSize: 10,
                                color: odendi ? const Color(0xFF27AE60) : const Color(0xFFE67E22),
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    if (i < liste.length - 1)
                      const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5F5F5)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}