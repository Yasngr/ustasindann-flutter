import 'package:flutter/material.dart';

class MechanicYardimDestekPage extends StatelessWidget {
  const MechanicYardimDestekPage({super.key});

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
          'Yardım & Destek',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFFA726)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: const Color(0xFFFF6B35).withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8)),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.support_agent_rounded, color: Colors.white, size: 48),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Size nasıl destek olabiliriz?', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                        SizedBox(height: 6),
                        Text('Ustalarımız için özel destek hattı.', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text('Sıkça Sorulan Sorular', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey)),
            const SizedBox(height: 12),
            _buildFAQItem(context, 'Nasıl daha fazla talep alırım?', 'Profilinizi güncel tutarak, uzmanlık alanlarınızı eksiksiz doldurarak ve müşteri yorumlarına önem vererek görünürlüğünüzü artırabilirsiniz.'),
            const SizedBox(height: 10),
            _buildFAQItem(context, 'Kazançlarım ne zaman yatar?', 'Tamamladığınız işlerin ödemeleri her hafta Cuma günü kayıtlı banka hesabınıza otomatik olarak aktarılır.'),
            const SizedBox(height: 10),
            _buildFAQItem(context, 'Ustalık belgemi nasıl güncellerim?', 'Profil > Belgelerim sekmesinden mevcut belgelerinizi görüntüleyebilir ve yeni belge yüklemesi yapabilirsiniz.'),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Usta destek hattına bağlanılıyor...')),
                  );
                },
                icon: Icon(Icons.chat_rounded, color: Colors.white),
                label: Text('Canlı Desteğe Bağlan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF27AE60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(BuildContext context, String question, String answer) {
    return Container(
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ExpansionTile(
        title: Text(question, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey)),
        iconColor: const Color(0xFFFF6B35),
        collapsedIconColor: const Color(0xFFB0B0C8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(answer, style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey, height: 1.5)),
        ],
      ),
    );
  }
}
