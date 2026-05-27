import 'package:flutter/material.dart';
import 'package:ustasindann_app/core/services/api_service.dart';

class UzmanlikAlanlariPage extends StatefulWidget {
  final int? mechanicProfileId;
  const UzmanlikAlanlariPage({super.key, this.mechanicProfileId});

  @override
  State<UzmanlikAlanlariPage> createState() => _UzmanlikAlanlariPageState();
}

class _UzmanlikAlanlariPageState extends State<UzmanlikAlanlariPage> {
  final List<Map<String, dynamic>> _categories = [
    {'name': 'Motor',         'icon': Icons.settings_rounded,       'color': const Color(0xFFE74C3C)},
    {'name': 'Elektrik',      'icon': Icons.bolt_rounded,            'color': const Color(0xFFF39C12)},
    {'name': 'Fren',          'icon': Icons.album_rounded,           'color': const Color(0xFF8E44AD)},
    {'name': 'Lastik',        'icon': Icons.tire_repair_rounded,     'color': const Color(0xFF27AE60)},
    {'name': 'Kaporta',       'icon': Icons.directions_car_rounded,  'color': const Color(0xFF2F80ED)},
    {'name': 'Periyodik Bakım','icon': Icons.build_circle_rounded,   'color': const Color(0xFFFF6B35)},
    {'name': 'Klima',         'icon': Icons.ac_unit_rounded,         'color': const Color(0xFF00BCD4)},
    {'name': 'Egzoz',         'icon': Icons.filter_vintage_rounded,  'color': const Color(0xFF795548)},
  ];

  Set<String> _selected = {};
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    if (widget.mechanicProfileId == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final list = await ApiService.getMechanicSpecialties(widget.mechanicProfileId!);
      if (mounted) setState(() { _selected = Set.from(list); _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En az bir alan seçin'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (widget.mechanicProfileId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil ID bulunamadı — lütfen yeniden giriş yapın'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      // saveSpecialties başarısızsa artık Exception fırlatıyor
      await ApiService.saveSpecialties(
          widget.mechanicProfileId!, _selected.toList());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${_selected.length} uzmanlık alanı kaydedildi!'),
            backgroundColor: const Color(0xFF27AE60),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kayıt hatası: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
        title: const Text('Uzmanlık Alanlarım',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : Column(
        children: [
          // Bilgi banner
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFF6B35).withValues(alpha: 0.2)),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded, color: Color(0xFFFF6B35), size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Hizmet verdiğiniz kategorileri seçin. Araç sahipleri bu kategorilere göre sizi bulacak.',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodyMedium?.color, height: 1.4),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Kategoriler',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                      color: Theme.of(context).textTheme.bodyLarge?.color)),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.8,
              ),
              itemCount: _categories.length,
              itemBuilder: (_, i) {
                final cat = _categories[i];
                final name = cat['name'] as String;
                final color = cat['color'] as Color;
                final icon = cat['icon'] as IconData;
                final isSelected = _selected.contains(name);

                return GestureDetector(
                  onTap: () => setState(() {
                    if (isSelected) _selected.remove(name);
                    else _selected.add(name);
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected ? color.withValues(alpha: 0.12) : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? color : Theme.of(context).dividerColor,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 3))] : [],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(children: [
                        Icon(icon, color: isSelected ? color : Theme.of(context).textTheme.labelLarge?.color, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? color : Theme.of(context).textTheme.bodyLarge?.color,
                              )),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle_rounded, color: color, size: 18),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),

          // Seçilenler özeti
          if (_selected.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Seçilen (${_selected.length})',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF8A8FA8), fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6, runSpacing: 6,
                      children: _selected.map((s) {
                        final cat = _categories.firstWhere(
                              (c) => c['name'] == s,
                          orElse: () => {'color': const Color(0xFF8A8FA8)},
                        );
                        final color = cat['color'] as Color;
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: color.withValues(alpha: 0.3)),
                          ),
                          child: Text(s, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

          // Kaydet butonu
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selected.isEmpty || _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  disabledBackgroundColor: const Color(0xFFE8E8F0),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _saving
                    ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(
                  _selected.isEmpty
                      ? 'En az bir alan seçin'
                      : 'Kaydet (${_selected.length} alan)',
                  style: TextStyle(
                    color: _selected.isEmpty ? const Color(0xFFB0B0C8) : Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}