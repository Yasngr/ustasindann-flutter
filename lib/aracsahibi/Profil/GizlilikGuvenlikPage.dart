import 'package:flutter/material.dart';

class GizlilikGuvenlikPage extends StatefulWidget {
  const GizlilikGuvenlikPage({super.key});

  @override
  State<GizlilikGuvenlikPage> createState() => _GizlilikGuvenlikPageState();
}

class _GizlilikGuvenlikPageState extends State<GizlilikGuvenlikPage> {
  bool _konumPaylas = true;
  bool _bildirimIzin = true;
  bool _ikiFaktorlu = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, size: 20, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Gizlilik ve Güvenlik',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'İzinler',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
          ),
          const SizedBox(height: 12),
          _buildSettingContainer(
            children: [
              _buildSwitchItem(
                title: 'Konum Paylaşımı',
                subtitle: 'Yakındaki ustaları görebilmeniz için gereklidir.',
                icon: Icons.location_on_outlined,
                color: const Color(0xFF2F80ED),
                value: _konumPaylas,
                onChanged: (val) => setState(() => _konumPaylas = val),
              ),
              Divider(height: 1, indent: 56),
              _buildSwitchItem(
                title: 'Anlık Bildirimler',
                subtitle: 'Teklif ve randevu bildirimlerini alırsınız.',
                icon: Icons.notifications_outlined,
                color: const Color(0xFF9B59B6),
                value: _bildirimIzin,
                onChanged: (val) => setState(() => _bildirimIzin = val),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Güvenlik',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey),
          ),
          const SizedBox(height: 12),
          _buildSettingContainer(
            children: [
              _buildSwitchItem(
                title: 'İki Faktörlü Doğrulama',
                subtitle: 'Hesabınızın güvenliğini artırmak için SMS ile doğrulama.',
                icon: Icons.security_rounded,
                color: const Color(0xFF27AE60),
                value: _ikiFaktorlu,
                onChanged: (val) => setState(() => _ikiFaktorlu = val),
              ),
              Divider(height: 1, indent: 56),
              ListTile(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Şifre değiştirme sayfası açılıyor...')),
                  );
                },
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFE67E22).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.password_rounded, color: Color(0xFFE67E22)),
                ),
                title: Text('Şifre Değiştir', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                trailing: Icon(Icons.chevron_right_rounded, color: Color(0xFFB0B0C8)),
              ),
              Divider(height: 1, indent: 56),
              ListTile(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Hesap silme işlemi başlatılıyor...')),
                  );
                },
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFE74C3C).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.delete_outline_rounded, color: Color(0xFFE74C3C)),
                ),
                title: Text('Hesabı Sil', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Color(0xFFE74C3C))),
                trailing: Icon(Icons.chevron_right_rounded, color: Color(0xFFB0B0C8)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingContainer({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: color,
        activeTrackColor: color.withValues(alpha: 0.3),
      ),
    );
  }
}
