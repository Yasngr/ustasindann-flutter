import 'package:flutter/material.dart';
import 'package:ustasindann_app/core/services/api_service.dart';

class CalismaSaatleriPage extends StatefulWidget {
  final int? mechanicProfileId;
  const CalismaSaatleriPage({super.key, required this.mechanicProfileId});

  @override
  State<CalismaSaatleriPage> createState() => _CalismaSaatleriPageState();
}

class _CalismaSaatleriPageState extends State<CalismaSaatleriPage> {
  bool _loading = true;
  bool _saving = false;

  static const List<String> _dayNames = [
    'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar',
  ];

  // Her gün için: isOpen, openTime, closeTime
  late List<bool> _isOpen;
  late List<String> _openTime;
  late List<String> _closeTime;

  @override
  void initState() {
    super.initState();
    // Varsayılan: Pzt-Cum 09:00-18:00 açık, Cmt-Paz kapalı
    _isOpen    = [true, true, true, true, true, false, false];
    _openTime  = List.filled(7, '09:00');
    _closeTime = List.filled(7, '18:00');
    _loadHours();
  }

  Future<void> _loadHours() async {
    if (widget.mechanicProfileId == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final data = await ApiService.getWorkingHours(widget.mechanicProfileId!);
      if (data.isNotEmpty) {
        for (final h in data) {
          final day = h['dayOfWeek'] as int? ?? 0;
          if (day < 0 || day > 6) continue;
          _isOpen[day]    = h['isOpen'] as bool? ?? false;
          _openTime[day]  = h['openTime'] as String? ?? '09:00';
          _closeTime[day] = h['closeTime'] as String? ?? '18:00';
        }
      }
    } catch (e) {
      debugPrint('[CalismaSaatleri] Yüklenemedi: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (widget.mechanicProfileId == null) return;
    setState(() => _saving = true);

    final List<Map<String, dynamic>> hours = [];
    for (int i = 0; i < 7; i++) {
      hours.add({
        'dayOfWeek': i,
        'isOpen': _isOpen[i],
        'openTime': _openTime[i],
        'closeTime': _closeTime[i],
      });
    }

    try {
      final ok = await ApiService.saveWorkingHours(widget.mechanicProfileId!, hours);
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ok ? '✅ Çalışma saatleri kaydedildi!' : '❌ Kayıt başarısız'),
          backgroundColor: ok ? const Color(0xFF27AE60) : Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
        if (ok) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _pickTime(int dayIndex, bool isOpenTime) async {
    final current = isOpenTime ? _openTime[dayIndex] : _closeTime[dayIndex];
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts[1]) ?? 0,
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );

    if (picked != null && mounted) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (isOpenTime) {
          _openTime[dayIndex] = formatted;
        } else {
          _closeTime[dayIndex] = formatted;
        }
      });
    }
  }

  // Toplu kopyala: Pzt ayarlarını tüm hafta iş günlerine uygula
  void _applyToAll() {
    setState(() {
      for (int i = 1; i < 5; i++) {
        _isOpen[i]    = _isOpen[0];
        _openTime[i]  = _openTime[0];
        _closeTime[i] = _closeTime[0];
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Pazartesi ayarları Salı-Cuma\'ya uygulandı'),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, size: 20,
              color: Theme.of(context).textTheme.bodyLarge?.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Çalışma Saatlerim',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.bodyLarge?.color)),
        actions: [
          TextButton.icon(
            onPressed: _applyToAll,
            icon: const Icon(Icons.copy_all_rounded, size: 16, color: Color(0xFFFF6B35)),
            label: const Text('Pzt\'yi Uygula',
                style: TextStyle(fontSize: 12, color: Color(0xFFFF6B35),
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : Column(
              children: [
                // Üst bilgi bandı
                Container(
                  width: double.infinity,
                  color: const Color(0xFFFF6B35).withValues(alpha: 0.07),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(children: [
                    const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFFFF6B35)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Müşteriler profilizdeki çalışma saatlerinizi görür. Kapalı günler gri gösterilir.',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ),
                  ]),
                ),

                // Gün listesi
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    itemCount: 7,
                    itemBuilder: (_, i) => _buildDayCard(i),
                  ),
                ),
              ],
            ),

      // Kaydet butonu
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_rounded, size: 20),
              label: Text(_saving ? 'Kaydediliyor...' : 'Kaydet',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B35),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDayCard(int i) {
    final bool open = _isOpen[i];
    final bool isWeekend = i >= 5;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: open
            ? Theme.of(context).cardColor
            : const Color(0xFFF5F5F8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: open
              ? const Color(0xFFFF6B35).withValues(alpha: 0.3)
              : const Color(0xFFE8E8F0),
          width: open ? 1.5 : 1,
        ),
        boxShadow: open
            ? [BoxShadow(
                color: const Color(0xFFFF6B35).withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              )]
            : [],
      ),
      child: Column(
        children: [
          // Gün başlığı + toggle
          Row(
            children: [
              // Gün ikonlu renk göstergesi
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: open
                      ? const Color(0xFFFF6B35).withValues(alpha: 0.12)
                      : Colors.grey.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    _dayNames[i].substring(0, 2),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: open ? const Color(0xFFFF6B35) : Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_dayNames[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15,
                          color: open
                              ? Theme.of(context).textTheme.bodyLarge?.color
                              : Colors.grey,
                        )),
                    Text(
                      isWeekend ? 'Hafta sonu' : 'Hafta içi',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                    ),
                  ],
                ),
              ),

              // Açık/Kapalı yazısı
              Text(
                open ? 'Açık' : 'Kapalı',
                style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: open ? const Color(0xFF27AE60) : Colors.grey,
                ),
              ),
              const SizedBox(width: 8),

              // Toggle switch
              Switch.adaptive(
                value: open,
                onChanged: (val) => setState(() => _isOpen[i] = val),
                activeColor: const Color(0xFFFF6B35),
                activeTrackColor: const Color(0xFFFF6B35).withValues(alpha: 0.25),
              ),
            ],
          ),

          // Saat seçiciler (sadece açıksa göster)
          if (open) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFF0F0F5)),
            const SizedBox(height: 14),
            Row(
              children: [
                // Açılış saati
                Expanded(
                  child: _timeButton(
                    label: 'Açılış',
                    time: _openTime[i],
                    icon: Icons.wb_sunny_rounded,
                    color: const Color(0xFFF39C12),
                    onTap: () => _pickTime(i, true),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.arrow_forward_rounded,
                      size: 18, color: Colors.grey.shade400),
                ),
                // Kapanış saati
                Expanded(
                  child: _timeButton(
                    label: 'Kapanış',
                    time: _closeTime[i],
                    icon: Icons.nights_stay_rounded,
                    color: const Color(0xFF2F80ED),
                    onTap: () => _pickTime(i, false),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _timeButton({
    required String label,
    required String time,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 10, color: color.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w600)),
                Text(time,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800, color: color)),
              ],
            ),
            const Spacer(),
            Icon(Icons.edit_rounded, size: 14, color: color.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}
