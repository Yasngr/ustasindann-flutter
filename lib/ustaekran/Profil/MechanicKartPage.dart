import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MechanicKartPage extends StatefulWidget {
  const MechanicKartPage({super.key});

  @override
  State<MechanicKartPage> createState() => _MechanicKartPageState();
}

class _MechanicKartPageState extends State<MechanicKartPage>
    with SingleTickerProviderStateMixin {
  // Kayıtlı kartlar (gerçek uygulamada backend'den gelir)
  final List<Map<String, dynamic>> _kartlar = [
    {
      'id': 1,
      'banka': 'Garanti BBVA',
      'numara': '•••• •••• •••• 4521',
      'sahip': 'Ahmet Yılmaz',
      'son': '08/27',
      'renk1': const Color(0xFF27AE60),
      'renk2': const Color(0xFF2ECC71),
      'varsayilan': true,
    },
  ];

  bool _kartEklemeAcik = false;

  // Form alanları
  final _kartNoCtrl     = TextEditingController();
  final _kartSahipCtrl  = TextEditingController();
  final _sonKulCtrl     = TextEditingController();
  final _cvvCtrl        = TextEditingController();
  final _formKey        = GlobalKey<FormState>();

  final List<Map<String, dynamic>> _bankaRenkleri = [
    {'banka': 'Garanti BBVA', 'renk1': const Color(0xFF27AE60), 'renk2': const Color(0xFF2ECC71)},
    {'banka': 'İş Bankası',   'renk1': const Color(0xFF1A3A6B), 'renk2': const Color(0xFF2F80ED)},
    {'banka': 'Ziraat',       'renk1': const Color(0xFF1A1A2E), 'renk2': const Color(0xFF16213E)},
    {'banka': 'Yapı Kredi',   'renk1': const Color(0xFF8E24AA), 'renk2': const Color(0xFFBA68C8)},
    {'banka': 'Vakıfbank',    'renk1': const Color(0xFFC62828), 'renk2': const Color(0xFFEF5350)},
    {'banka': 'Diğer',        'renk1': const Color(0xFF37474F), 'renk2': const Color(0xFF546E7A)},
  ];
  int _seciliBankaIdx = 0;

  @override
  void dispose() {
    _kartNoCtrl.dispose();
    _kartSahipCtrl.dispose();
    _sonKulCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  void _kartEkle() {
    if (!_formKey.currentState!.validate()) return;

    final rawNo = _kartNoCtrl.text.replaceAll(' ', '');
    final maskedNo = '•••• •••• •••• ${rawNo.substring(rawNo.length - 4)}';
    final banka = _bankaRenkleri[_seciliBankaIdx];

    setState(() {
      _kartlar.add({
        'id': DateTime.now().millisecondsSinceEpoch,
        'banka': banka['banka'],
        'numara': maskedNo,
        'sahip': _kartSahipCtrl.text.trim().toUpperCase(),
        'son': _sonKulCtrl.text.trim(),
        'renk1': banka['renk1'],
        'renk2': banka['renk2'],
        'varsayilan': _kartlar.isEmpty,
      });
      _kartEklemeAcik = false;
      _kartNoCtrl.clear();
      _kartSahipCtrl.clear();
      _sonKulCtrl.clear();
      _cvvCtrl.clear();
      _seciliBankaIdx = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Kart başarıyla eklendi'),
        backgroundColor: Color(0xFF27AE60),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _varsayilanYap(int kartId) {
    setState(() {
      for (var k in _kartlar) {
        k['varsayilan'] = k['id'] == kartId;
      }
    });
  }

  void _kartSil(int kartId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Kartı Sil', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Bu kartı silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _kartlar.removeWhere((k) => k['id'] == kartId));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kart silindi'), backgroundColor: Color(0xFFE74C3C), behavior: SnackBarBehavior.floating),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE74C3C)),
            child: const Text('Sil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Banka Kartlarım',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF1A1A2E)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ─── Bilgi Kartı ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFF6B35).withValues(alpha: 0.25)),
            ),
            child: const Row(children: [
              Icon(Icons.info_outline_rounded, color: Color(0xFFFF6B35), size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Kazancınızı çekmek için en az bir banka kartı eklemeniz gerekmektedir.',
                  style: TextStyle(fontSize: 12, color: Color(0xFFFF6B35), fontWeight: FontWeight.w600),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // ─── Kayıtlı Kartlar ─────────────────────────────────────────
          if (_kartlar.isNotEmpty) ...[
            const Text('Kayıtlı Kartlarım',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 14),
            ..._kartlar.map((k) => _buildKartWidget(k)),
            const SizedBox(height: 8),
          ],

          // ─── Yeni Kart Ekle Butonu ───────────────────────────────────
          if (!_kartEklemeAcik)
            GestureDetector(
              onTap: () => setState(() => _kartEklemeAcik = true),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFF6B35).withValues(alpha: 0.4), style: BorderStyle.solid, width: 1.5),
                ),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.add_card_rounded, color: Color(0xFFFF6B35), size: 22),
                  SizedBox(width: 10),
                  Text('Yeni Kart Ekle', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFFFF6B35))),
                ]),
              ),
            ),

          // ─── Kart Ekleme Formu ───────────────────────────────────────
          if (_kartEklemeAcik) _buildKartForm(),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildKartWidget(Map<String, dynamic> k) {
    final isDefault = k['varsayilan'] == true;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          // Kart görseli
          Container(
            width: double.infinity,
            height: 190,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [k['renk1'] as Color, k['renk2'] as Color],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: (k['renk1'] as Color).withValues(alpha: 0.4), blurRadius: 18, offset: const Offset(0, 8)),
              ],
            ),
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(k['banka'] as String,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                  if (isDefault)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('Varsayılan', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  const Icon(Icons.credit_card, color: Colors.white, size: 30),
                ]),
                const Spacer(),
                Text(k['numara'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 20, letterSpacing: 2.5, fontFamily: 'monospace', fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Kart Sahibi', style: TextStyle(color: Colors.white60, fontSize: 10)),
                    Text(k['sahip'] as String, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                  ]),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Son Kullanma', style: TextStyle(color: Colors.white60, fontSize: 10)),
                    Text(k['son'] as String, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                  ]),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Butonlar
          Row(children: [
            if (!isDefault)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _varsayilanYap(k['id'] as int),
                  icon: const Icon(Icons.star_rounded, size: 16),
                  label: const Text('Varsayılan Yap', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF6B35),
                    side: const BorderSide(color: Color(0xFFFF6B35)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            if (!isDefault) const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _kartSil(k['id'] as int),
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: const Text('Kartı Sil', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE74C3C),
                  side: const BorderSide(color: Color(0xFFE74C3C)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildKartForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Yeni Kart Bilgileri',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 18),

            // Banka seçimi
            const Text('Banka', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF7B7B9D))),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _bankaRenkleri.length,
                itemBuilder: (_, i) {
                  final selected = _seciliBankaIdx == i;
                  final b = _bankaRenkleri[i];
                  return GestureDetector(
                    onTap: () => setState(() => _seciliBankaIdx = i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? (b['renk1'] as Color) : const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        b['banka'] as String,
                        style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : const Color(0xFF7B7B9D),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Kart No
            _buildFormField(
              ctrl: _kartNoCtrl,
              label: 'Kart Numarası',
              hint: '0000 0000 0000 0000',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _CardNumberFormatter(),
              ],
              maxLength: 19,
              validator: (v) {
                if (v == null || v.replaceAll(' ', '').length < 16) return 'Geçerli bir kart numarası girin';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Kart Sahibi
            _buildFormField(
              ctrl: _kartSahipCtrl,
              label: 'Kart Sahibinin Adı',
              hint: 'AHMET YILMAZ',
              keyboardType: TextInputType.name,
              inputFormatters: [UpperCaseTextFormatter()],
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Ad Soyad zorunlu';
                return null;
              },
            ),
            const SizedBox(height: 12),

            Row(children: [
              // Son Kullanma
              Expanded(
                child: _buildFormField(
                  ctrl: _sonKulCtrl,
                  label: 'Son Kullanma',
                  hint: 'AA/YY',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _ExpiryFormatter(),
                  ],
                  maxLength: 5,
                  validator: (v) {
                    if (v == null || v.length < 5) return 'Geçersiz tarih';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              // CVV
              Expanded(
                child: _buildFormField(
                  ctrl: _cvvCtrl,
                  label: 'CVV',
                  hint: '•••',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  maxLength: 3,
                  obscureText: true,
                  validator: (v) {
                    if (v == null || v.length < 3) return 'Geçersiz CVV';
                    return null;
                  },
                ),
              ),
            ]),
            const SizedBox(height: 20),

            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _kartEklemeAcik = false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF7B7B9D),
                    side: const BorderSide(color: Color(0xFFE0E0F0)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('İptal', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _kartEkle,
                  icon: const Icon(Icons.add_card_rounded, size: 18),
                  label: const Text('Kartı Ekle', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B35),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF7B7B9D))),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFBDBDC8), fontSize: 14),
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFF8F9FC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFFF6B35), width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE74C3C), width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
      ],
    );
  }
}

// ─── Formatter Helpers ─────────────────────────────────────────────────────

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return newValue.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll('/', '');
    if (digits.length >= 3) {
      final text = '${digits.substring(0, 2)}/${digits.substring(2)}';
      return newValue.copyWith(text: text, selection: TextSelection.collapsed(offset: text.length));
    }
    return newValue;
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
