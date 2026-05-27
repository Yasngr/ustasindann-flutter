import 'package:flutter/material.dart';

class BelgelerimPage extends StatelessWidget {
  const BelgelerimPage({super.key});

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
          'Belgelerim',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Yüklenen Belgeler',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey),
            ),
            const SizedBox(height: 16),
            _buildDocumentItem(context, 'Ustalık Belgesi', 'Onaylandı', Icons.verified_rounded, const Color(0xFF27AE60)),
            const SizedBox(height: 12),
            _buildDocumentItem(context, 'Vergi Levhası', 'Onaylandı', Icons.request_quote_rounded, const Color(0xFF27AE60)),
            const SizedBox(height: 12),
            _buildDocumentItem(context, 'İşyeri Açma Ruhsatı', 'Bekliyor', Icons.storefront_rounded, const Color(0xFFE67E22)),
            const SizedBox(height: 30),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Dosya seçici açılıyor...')),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFF6B35).withValues(alpha: 0.3), width: 2, style: BorderStyle.solid),
                ),
                child: Column(
                  children: [
                    Icon(Icons.upload_file_rounded, color: Color(0xFFFF6B35), size: 36),
                    SizedBox(height: 12),
                    Text(
                      'Yeni Belge Yükle',
                      style: TextStyle(color: Color(0xFFFF6B35), fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'PDF, JPG veya PNG (Maks 5MB)',
                      style: TextStyle(color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentItem(BuildContext context, String title, String status, IconData icon, Color statusColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey)),
                const SizedBox(height: 4),
                Text(status, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: statusColor)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.more_vert_rounded, color: Color(0xFFB0B0C8)),
          ),
        ],
      ),
    );
  }
}
