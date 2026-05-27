import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/api_service.dart';

// ─── BAKIM TANIMI ─────────────────────────────────────────────────────────────
class _MaintenanceItem {
  final String key;
  final String label;
  final IconData icon;
  final Color color;
  final int warnDays;   // Bu kadar gün geçince sarı uyarı
  final int dangerDays; // Bu kadar gün geçince kırmızı alarm
  final int warnKm;     // Bu kadar km geçince sarı uyarı (son bakım km'sinden itibaren)
  final int dangerKm;   // Bu kadar km geçince kırmızı alarm

  const _MaintenanceItem({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.warnDays,
    required this.dangerDays,
    required this.warnKm,
    required this.dangerKm,
  });
}

const List<_MaintenanceItem> _maintenanceDefs = [
  _MaintenanceItem(
    key: 'oil', label: 'Yağ Değişimi', icon: Icons.opacity_rounded,
    color: Color(0xFFE74C3C),
    warnDays: 270, dangerDays: 365, warnKm: 8000, dangerKm: 10000,
  ),
  _MaintenanceItem(
    key: 'brake', label: 'Fren Bakımı', icon: Icons.car_crash_rounded,
    color: Color(0xFFE67E22),
    warnDays: 540, dangerDays: 730, warnKm: 20000, dangerKm: 30000,
  ),
  _MaintenanceItem(
    key: 'engine', label: 'Motor Bakımı', icon: Icons.settings_rounded,
    color: Color(0xFF8E44AD),
    warnDays: 270, dangerDays: 365, warnKm: 15000, dangerKm: 20000,
  ),
  _MaintenanceItem(
    key: 'tire', label: 'Lastik Bakımı', icon: Icons.tire_repair_rounded,
    color: Color(0xFF2980B9),
    warnDays: 365, dangerDays: 730, warnKm: 20000, dangerKm: 40000,
  ),
  _MaintenanceItem(
    key: 'clutch', label: 'Debriyaj Bakımı', icon: Icons.tune_rounded,
    color: Color(0xFF27AE60),
    warnDays: 730, dangerDays: 1095, warnKm: 60000, dangerKm: 80000,
  ),
  _MaintenanceItem(
    key: 'general', label: 'Genel Bakım', icon: Icons.build_circle_rounded,
    color: Color(0xFFF39C12),
    warnDays: 180, dangerDays: 365, warnKm: 10000, dangerKm: 15000,
  ),
];

// ─── UYARI SEVİYESİ ───────────────────────────────────────────────────────────
enum _AlertLevel { ok, warn, danger }

_AlertLevel _calcAlert(_MaintenanceItem def, DateTime? lastDate, int? lastKm, int currentKm) {
  _AlertLevel level = _AlertLevel.ok;

  if (lastDate != null) {
    final daysPassed = DateTime.now().difference(lastDate).inDays;
    if (daysPassed >= def.dangerDays) {
      level = _AlertLevel.danger;
    } else if (daysPassed >= def.warnDays && level != _AlertLevel.danger) {
      level = _AlertLevel.warn;
    }
  }

  if (lastKm != null && lastKm > 0) {
    final kmPassed = currentKm - lastKm;
    if (kmPassed >= def.dangerKm) {
      level = _AlertLevel.danger;
    } else if (kmPassed >= def.warnKm && level == _AlertLevel.ok) {
      level = _AlertLevel.warn;
    }
  }

  return level;
}

String _alertDescription(_MaintenanceItem def, DateTime? lastDate, int? lastKm, int currentKm) {
  final parts = <String>[];
  if (lastDate != null) {
    final days = DateTime.now().difference(lastDate).inDays;
    parts.add('$days gün önce yapıldı');
  } else {
    parts.add('Tarih girilmedi');
  }
  if (lastKm != null && lastKm > 0) {
    final kmPassed = currentKm - lastKm;
    if (kmPassed > 0) parts.add('+${_fmtKm(kmPassed)} km geçti');
  }
  return parts.join(' · ');
}

String _fmtKm(int km) {
  if (km >= 1000) return '${(km / 1000).toStringAsFixed(km % 1000 == 0 ? 0 : 1)}k';
  return '$km';
}

// ─── GARAJ SAYFASI ───────────────────────────────────────────────────────────
class GarajPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const GarajPage({super.key, required this.user});

  @override
  State<GarajPage> createState() => _GarajPageState();
}

class _GarajPageState extends State<GarajPage> {
  List<Map<String, dynamic>> _vehicles = [];
  bool _isLoading = false;

  int? get _userId {
    final value = widget.user['id'] ?? widget.user['userId'];
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  // ─── API'den araçları çek ────────────────────────────────────────────────
  Future<void> _loadVehicles() async {
    final userId = _userId;
    if (userId == null) return;
    setState(() => _isLoading = true);
    try {
      final data = await ApiService.getVehiclesByUserId(userId);
      if (!mounted) return;
      setState(() {
        _vehicles = data.map((e) => _vehicleFromApi(e)).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Araçlar getirilemedi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Yardımcı: tarih parse
  static DateTime? parseDate(String? s) {
    if (s == null) return null;
    try {
      return DateTime.parse(s.length > 10 ? s.substring(0, 10) : s);
    } catch (_) {
      return null;
    }
  }

  // Yardımcı: int parse
  static int? parseInt(dynamic d) {
    if (d == null) return null;
    if (d is int) return d;
    return int.tryParse(d.toString());
  }

  Map<String, dynamic> _vehicleFromApi(dynamic item) {
    final v = item as Map<String, dynamic>;
    final rawId = v['id'] ?? v['vehicleId'];
    int? vid;
    if (rawId is int) { vid = rawId; }
    if (rawId is String) { vid = int.tryParse(rawId); }

    return {
      'id': vid,
      'marka': (v['brand'] ?? v['marka'] ?? '').toString(),
      'model': (v['model'] ?? '').toString(),
      'yil': (v['year'] ?? v['yil'] ?? '').toString(),
      'plaka': (v['plate'] ?? v['plaka'] ?? '').toString(),
      'yakit': (v['fuelType'] ?? v['yakit'] ?? '').toString(),
      'km': parseInt(v['mileage'] ?? v['km'] ?? v['kilometer']) ?? 0,
      // Bakım tarihleri
      'lastOilChangeDate':     parseDate(v['lastOilChangeDate']?.toString()),
      'lastOilChangeKm':       parseInt(v['lastOilChangeKm']),
      'lastBrakeServiceDate':  parseDate(v['lastBrakeServiceDate']?.toString()),
      'lastBrakeServiceKm':    parseInt(v['lastBrakeServiceKm']),
      'lastEngineServiceDate': parseDate(v['lastEngineServiceDate']?.toString()),
      'lastEngineServiceKm':   parseInt(v['lastEngineServiceKm']),
      'lastTireServiceDate':   parseDate(v['lastTireServiceDate']?.toString()),
      'lastTireServiceKm':     parseInt(v['lastTireServiceKm']),
      'lastClutchServiceDate': parseDate(v['lastClutchServiceDate']?.toString()),
      'lastClutchServiceKm':   parseInt(v['lastClutchServiceKm']),
      'lastGeneralServiceDate':parseDate(v['lastGeneralServiceDate']?.toString()),
      'lastGeneralServiceKm':  parseInt(v['lastGeneralServiceKm']),
    };
  }

  // ─── KM güncelleme ───────────────────────────────────────────────────────
  Future<void> _showKmUpdateSheet(Map<String, dynamic> vehicle) async {
    final ctrl = TextEditingController(text: vehicle['km'].toString());
    bool saving = false;

    await showModalBottomSheet(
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
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(
                width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              )),
              Row(children: [
                Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: const Color(0xFF2F80ED).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.speed_rounded, color: Color(0xFF2F80ED), size: 24)),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Kilometre Güncelle', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
                  Text('${vehicle['marka']} ${vehicle['model']}', style: const TextStyle(fontSize: 12, color: Color(0xFF8A8FA8))),
                ]),
              ]),
              const SizedBox(height: 20),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofocus: true,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  labelText: 'Güncel Kilometre',
                  suffixText: 'km',
                  filled: true, fillColor: const Color(0xFFF5F7FA),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2F80ED), width: 1.5)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(width: double.infinity, child: ElevatedButton.icon(
                onPressed: saving ? null : () async {
                  final newKm = int.tryParse(ctrl.text.trim());
                  if (newKm == null) return;
                  setModal(() => saving = true);
                  final id = vehicle['id'] as int?;
                  if (id != null) {
                    final ok = await ApiService.updateVehicleMileage(id, newKm);
                    if (ok) {
                      if (ctx.mounted) Navigator.pop(ctx);
                      await _loadVehicles();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('✅ Kilometre güncellendi! Bakım durumunuz yenilendi.'),
                          backgroundColor: Color(0xFF27AE60), behavior: SnackBarBehavior.floating,
                        ));
                      }
                    }
                  }
                  setModal(() => saving = false);
                },
                icon: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check_rounded),
                label: const Text('Güncelle', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F80ED), foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0,
                ),
              )),
            ]),
          ),
        ),
      ),
    );
  }

  // ─── Araç Ekle/Düzenle Sheet ──────────────────────────────────────────────
  void _showVehicleForm({Map<String, dynamic>? existing}) {
    Navigator.of(context).push(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _VehicleFormPage(
        userId: _userId!,
        existing: existing,
        onSaved: _loadVehicles,
      ),
    ));
  }

  // ─── Sil ─────────────────────────────────────────────────────────────────
  Future<void> _confirmDelete(Map<String, dynamic> vehicle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Aracı Sil'),
        content: Text('${vehicle['marka']} ${vehicle['model']} ${vehicle['plaka']} aracını silmek istiyor musunuz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE74C3C)),
            child: const Text('Sil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ApiService.deleteVehicle(vehicle['id'] as int);
      await _loadVehicles();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Silinemedi: $e')));
    }
  }

  // ─── BUILD ───────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        title: Text('Garajım', style: TextStyle(
          fontSize: 18, fontWeight: FontWeight.w800,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        )),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: Color(0xFF2F80ED)),
            onPressed: _userId != null ? () => _showVehicleForm() : null,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2F80ED)))
          : RefreshIndicator(
              onRefresh: _loadVehicles,
              color: const Color(0xFF2F80ED),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  if (_vehicles.isEmpty) _buildEmpty(),
                  ..._vehicles.map((v) => _buildVehicleCard(v)),
                  _buildAddButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildEmpty() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.directions_car_outlined, size: 72, color: Colors.grey.shade300),
      const SizedBox(height: 12),
      const Text('Henüz araç eklenmemiş', style: TextStyle(fontSize: 16, color: Color(0xFF8A8FA8), fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      const Text('Araçlarınızı ekleyerek bakımlarını takip edin', style: TextStyle(fontSize: 13, color: Color(0xFFB0B0C8))),
    ]),
  );

  Widget _buildAddButton() => GestureDetector(
    onTap: _userId != null ? () => _showVehicleForm() : null,
    child: Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2F80ED).withValues(alpha: 0.3), width: 2),
      ),
      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.add_rounded, color: Color(0xFF2F80ED)),
        SizedBox(width: 8),
        Text('Araç Ekle', style: TextStyle(color: Color(0xFF2F80ED), fontWeight: FontWeight.w700, fontSize: 15)),
      ]),
    ),
  );

  Widget _buildVehicleCard(Map<String, dynamic> v) {
    final int currentKm = v['km'] as int? ?? 0;

    // Her bakım için uyarı seviyesi hesapla
    final alerts = <_MaintenanceItem, _AlertLevel>{};

    DateTime? dateOf(String key) => v['last${_capKey(key)}Date'] as DateTime?;
    int? kmOf(String key) => v['last${_capKey(key)}Km'] as int?;

    for (final def in _maintenanceDefs) {
      alerts[def] = _calcAlert(def, dateOf(def.key), kmOf(def.key), currentKm);
    }

    final dangerCount = alerts.values.where((a) => a == _AlertLevel.danger).length;
    final warnCount   = alerts.values.where((a) => a == _AlertLevel.warn).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(children: [
        // ── Araç başlığı ──────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF1A1A2E), Color(0xFF16213E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(children: [
            Row(children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${v['marka']} ${v['model']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 2),
                Text('${v['plaka']} · ${v['yil']} · ${v['yakit']}'.replaceAll(' ·  ·', '').trim(),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
              ])),
              // Uyarı rozeti
              if (dangerCount > 0)
                _alertBadge('$dangerCount Alarm', const Color(0xFFE74C3C))
              else if (warnCount > 0)
                _alertBadge('$warnCount Uyarı', const Color(0xFFE67E22))
              else
                _alertBadge('Sağlıklı ✓', const Color(0xFF27AE60)),
            ]),
            const SizedBox(height: 12),
            // KM satırı
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Icon(Icons.speed_rounded, color: Colors.white70, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Güncel Kilometre', style: TextStyle(fontSize: 11, color: Colors.white54)),
                  Text('${currentKm.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')} km',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                ])),
                GestureDetector(
                  onTap: () => _showKmUpdateSheet(v),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2F80ED), borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.edit_rounded, size: 13, color: Colors.white),
                      SizedBox(width: 4),
                      Text('Güncelle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                    ]),
                  ),
                ),
              ]),
            ),
          ]),
        ),

        // ── Bakım Durumu ─────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Bakım Durumu', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
              const Spacer(),
              GestureDetector(
                onTap: () => _showVehicleForm(existing: v),
                child: const Text('Bakım Tarihlerini Güncelle', style: TextStyle(fontSize: 11, color: Color(0xFF2F80ED), fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 12),

            // Bakım uyarı satırları
            ...alerts.entries.map((entry) {
              final def = entry.key;
              final level = entry.value;
              final desc = _alertDescription(def, dateOf(def.key), kmOf(def.key), currentKm);
              return _buildMaintenanceRow(def, level, desc);
            }),

            const SizedBox(height: 8),

            // Butonlar
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: () => _showVehicleForm(existing: v),
                icon: const Icon(Icons.edit_rounded, size: 15),
                label: const Text('Düzenle'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2F80ED), side: const BorderSide(color: Color(0xFF2F80ED)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              )),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE74C3C).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE74C3C).withValues(alpha: 0.25)),
                ),
                child: IconButton(
                  onPressed: () => _confirmDelete(v),
                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE74C3C), size: 20),
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _alertBadge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
  );

  Widget _buildMaintenanceRow(_MaintenanceItem def, _AlertLevel level, String desc) {
    final color = level == _AlertLevel.danger
        ? const Color(0xFFE74C3C)
        : level == _AlertLevel.warn
            ? const Color(0xFFE67E22)
            : const Color(0xFF27AE60);

    final statusText = level == _AlertLevel.danger
        ? '⚠ Acil Bakım!'
        : level == _AlertLevel.warn
            ? '! Bakım Yakın'
            : '✓ İyi';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: level == _AlertLevel.ok ? 0.1 : 0.25)),
      ),
      child: Row(children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
          child: Icon(def.icon, size: 17, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(def.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyLarge?.color)),
          Text(desc, style: const TextStyle(fontSize: 11, color: Color(0xFF8A8FA8))),
        ])),
        Text(statusText, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}

// ─── YARDIMCI ─────────────────────────────────────────────────────────────────
String _capKey(String key) {
  final map = {
    'oil': 'OilChange', 'brake': 'BrakeService', 'engine': 'EngineService',
    'tire': 'TireService', 'clutch': 'ClutchService', 'general': 'GeneralService',
  };
  return map[key] ?? key;
}

// ─── ARAÇ FORM SAYFASI ────────────────────────────────────────────────────────
class _VehicleFormPage extends StatefulWidget {
  final int userId;
  final Map<String, dynamic>? existing;
  final Future<void> Function() onSaved;

  const _VehicleFormPage({required this.userId, this.existing, required this.onSaved});

  @override
  State<_VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<_VehicleFormPage> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  // Temel bilgiler
  late final TextEditingController _markaCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _yilCtrl;
  late final TextEditingController _plakaCtrl;
  late final TextEditingController _kmCtrl;
  String _yakit = 'BENZIN';

  // Bakım km controller'ları
  final Map<String, TextEditingController> _bakimKmCtrls = {};
  // Bakım tarihleri
  final Map<String, DateTime?> _bakimDates = {};

  final _yakitOptions = ['BENZIN', 'DIZEL', 'LPG', 'ELEKTRIK', 'HIBRIT'];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _markaCtrl = TextEditingController(text: e?['marka'] ?? '');
    _modelCtrl = TextEditingController(text: e?['model'] ?? '');
    _yilCtrl   = TextEditingController(text: e?['yil']?.toString() ?? '');
    _plakaCtrl = TextEditingController(text: e?['plaka'] ?? '');
    _kmCtrl    = TextEditingController(text: e != null ? (e['km'] ?? 0).toString() : '');
    _yakit     = e?['yakit'] ?? 'BENZIN';

    for (final def in _maintenanceDefs) {
      final kmKey   = 'last${_capKey(def.key)}Km';
      final dateKey = 'last${_capKey(def.key)}Date';
      _bakimKmCtrls[def.key] = TextEditingController(text: e?[kmKey]?.toString() ?? '');
      _bakimDates[def.key] = e?[dateKey] as DateTime?;
    }
  }

  @override
  void dispose() {
    _markaCtrl.dispose(); _modelCtrl.dispose(); _yilCtrl.dispose();
    _plakaCtrl.dispose(); _kmCtrl.dispose();
    for (final c in _bakimKmCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate(String key) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _bakimDates[key] ?? now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked != null) setState(() => _bakimDates[key] = picked);
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return 'Tarih seç';
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  }

  String? _isoDate(DateTime? d) {
    if (d == null) return null;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final marka = _markaCtrl.text.trim();
    final model = _modelCtrl.text.trim();
    final yil   = int.tryParse(_yilCtrl.text.trim()) ?? 0;
    final plaka = _plakaCtrl.text.trim();
    final km    = int.tryParse(_kmCtrl.text.trim());

    try {
      if (widget.existing == null) {
        // Yeni araç ekle
        await ApiService.addVehicle(
          userId: widget.userId, marka: marka, model: model, yil: yil, plaka: plaka,
          yakit: _yakit, km: km,
          lastOilChangeDate:     _isoDate(_bakimDates['oil']),
          lastOilChangeKm:       int.tryParse(_bakimKmCtrls['oil']!.text),
          lastBrakeServiceDate:  _isoDate(_bakimDates['brake']),
          lastBrakeServiceKm:    int.tryParse(_bakimKmCtrls['brake']!.text),
          lastEngineServiceDate: _isoDate(_bakimDates['engine']),
          lastEngineServiceKm:   int.tryParse(_bakimKmCtrls['engine']!.text),
          lastTireServiceDate:   _isoDate(_bakimDates['tire']),
          lastTireServiceKm:     int.tryParse(_bakimKmCtrls['tire']!.text),
          lastClutchServiceDate: _isoDate(_bakimDates['clutch']),
          lastClutchServiceKm:   int.tryParse(_bakimKmCtrls['clutch']!.text),
          lastGeneralServiceDate:_isoDate(_bakimDates['general']),
          lastGeneralServiceKm:  int.tryParse(_bakimKmCtrls['general']!.text),
        );
      } else {
        // Araç güncelle
        await ApiService.updateVehicle(
          vehicleId: widget.existing!['id'] as int,
          userId: widget.userId, marka: marka, model: model, yil: yil, plaka: plaka,
          yakit: _yakit, km: km,
          lastOilChangeDate:     _isoDate(_bakimDates['oil']),
          lastOilChangeKm:       int.tryParse(_bakimKmCtrls['oil']!.text),
          lastBrakeServiceDate:  _isoDate(_bakimDates['brake']),
          lastBrakeServiceKm:    int.tryParse(_bakimKmCtrls['brake']!.text),
          lastEngineServiceDate: _isoDate(_bakimDates['engine']),
          lastEngineServiceKm:   int.tryParse(_bakimKmCtrls['engine']!.text),
          lastTireServiceDate:   _isoDate(_bakimDates['tire']),
          lastTireServiceKm:     int.tryParse(_bakimKmCtrls['tire']!.text),
          lastClutchServiceDate: _isoDate(_bakimDates['clutch']),
          lastClutchServiceKm:   int.tryParse(_bakimKmCtrls['clutch']!.text),
          lastGeneralServiceDate:_isoDate(_bakimDates['general']),
          lastGeneralServiceKm:  int.tryParse(_bakimKmCtrls['general']!.text),
        );
      }

      await widget.onSaved();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(widget.existing == null ? '✅ Araç eklendi!' : '✅ Araç güncellendi!'),
          backgroundColor: const Color(0xFF27AE60), behavior: SnackBarBehavior.floating,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: Theme.of(context).textTheme.bodyLarge?.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(isEdit ? 'Araç Düzenle' : 'Araç Ekle',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Theme.of(context).textTheme.bodyLarge?.color)),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF2F80ED)))
                : const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2F80ED), fontSize: 15)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          children: [
            // ── TEMEL BİLGİLER ──────────────────────────────────────────
            _sectionTitle('🚗 Araç Bilgileri'),
            _inputRow([
              _field('Marka *', _markaCtrl, hint: 'Toyota', validator: (v) => v!.isEmpty ? 'Zorunlu' : null),
              _field('Model *', _modelCtrl, hint: 'Corolla', validator: (v) => v!.isEmpty ? 'Zorunlu' : null),
            ]),
            _inputRow([
              _field('Yıl *', _yilCtrl, hint: '2020', type: TextInputType.number,
                validator: (v) => int.tryParse(v ?? '') == null ? 'Geçersiz' : null),
              _field('Plaka *', _plakaCtrl, hint: '34 ABC 123',
                validator: (v) => v!.isEmpty ? 'Zorunlu' : null),
            ]),
            _inputRow([
              _field('Güncel Kilometre', _kmCtrl, hint: '85000', type: TextInputType.number),
              _yakitDropdown(),
            ]),
            const SizedBox(height: 24),

            // ── BAKIM BİLGİLERİ ─────────────────────────────────────────
            _sectionTitle('🔧 Bakım Bilgileri'),
            const Text(
              'Son bakım tarihlerini ve yapıldığı kilometreyi girin. Uygulama size bakım zamanı geldiğinde uyarı verecek.',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF8A8FA8), height: 1.5),
            ),
            const SizedBox(height: 14),

            ..._maintenanceDefs.map((def) => _buildMaintenanceInputSection(def)),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E))),
  );

  Widget _inputRow(List<Widget> children) => Row(
    children: children.map((c) => Expanded(child: c)).toList(),
  );

  Widget _field(String label, TextEditingController ctrl, {
    String? hint, TextInputType type = TextInputType.text, String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(right: 8, bottom: 12),
    child: TextFormField(
      controller: ctrl,
      keyboardType: type,
      inputFormatters: type == TextInputType.number ? [FilteringTextInputFormatter.digitsOnly] : [],
      validator: validator,
      decoration: InputDecoration(
        labelText: label, hintText: hint,
        filled: true, fillColor: const Color(0xFFF5F7FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2F80ED), width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: const TextStyle(fontSize: 13),
      ),
    ),
  );

  Widget _yakitDropdown() => Padding(
    padding: const EdgeInsets.only(right: 0, bottom: 12),
    child: DropdownButtonFormField<String>(
      value: _yakitOptions.contains(_yakit) ? _yakit : _yakitOptions[0],
      decoration: InputDecoration(
        labelText: 'Yakıt',
        filled: true, fillColor: const Color(0xFFF5F7FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2F80ED), width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      items: _yakitOptions.map((y) => DropdownMenuItem(value: y, child: Text(y, style: const TextStyle(fontSize: 13)))).toList(),
      onChanged: (v) { if (v != null) setState(() => _yakit = v); },
    ),
  );

  Widget _buildMaintenanceInputSection(_MaintenanceItem def) {
    final date = _bakimDates[def.key];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: def.color.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: def.color.withValues(alpha: 0.15)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: def.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(def.icon, size: 16, color: def.color),
          ),
          const SizedBox(width: 10),
          Text(def.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          // Tarih seçici
          Expanded(
            child: GestureDetector(
              onTap: () => _pickDate(def.key),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: date != null ? def.color.withValues(alpha: 0.4) : const Color(0xFFE8E8F0)),
                ),
                child: Row(children: [
                  Icon(Icons.calendar_today_rounded, size: 15, color: date != null ? def.color : Colors.grey),
                  const SizedBox(width: 6),
                  Text(_fmtDate(date), style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: date != null ? def.color : Colors.grey,
                  )),
                ]),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // KM girişi
          Expanded(
            child: TextFormField(
              controller: _bakimKmCtrls[def.key],
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: 'Yapıldığı km',
                suffixText: 'km',
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE8E8F0))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE8E8F0))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: def.color, width: 1.5)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFB0B0C8)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}
