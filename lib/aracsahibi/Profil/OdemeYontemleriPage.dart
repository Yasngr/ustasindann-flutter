import 'package:flutter/material.dart';

class OdemeYontemleriPage extends StatelessWidget {
  const OdemeYontemleriPage({super.key});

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
          'Ödeme Yöntemleri',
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
              'Kayıtlı Kartlarım',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey),
            ),
            const SizedBox(height: 16),
            _buildCreditCard(
              bankName: 'Garanti BBVA',
              cardNumber: '**** **** **** 4589',
              expiry: '12/25',
              cardHolder: 'AHMET YASİN UĞUR',
              color1: const Color(0xFF27AE60),
              color2: const Color(0xFF2ECC71),
            ),
            const SizedBox(height: 16),
            _buildCreditCard(
              bankName: 'Ziraat Bankası',
              cardNumber: '**** **** **** 1245',
              expiry: '08/26',
              cardHolder: 'AHMET YASİN UĞUR',
              color1: const Color(0xFFE74C3C),
              color2: const Color(0xFFC0392B),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Yeni kart ekleme formu açılıyor...')),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF2F80ED).withValues(alpha: 0.3), width: 2),
                ),
                child: Column(
                  children: [
                    Icon(Icons.add_circle_outline_rounded, color: Color(0xFF2F80ED), size: 32),
                    SizedBox(height: 8),
                    Text(
                      'Yeni Kart Ekle',
                      style: TextStyle(color: Color(0xFF2F80ED), fontSize: 15, fontWeight: FontWeight.w700),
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
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: color1.withValues(alpha: 0.4), blurRadius: 15, offset: const Offset(0, 8)),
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
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1),
              ),
              Icon(Icons.credit_card_rounded, color: Colors.white, size: 28),
            ],
          ),
          const SizedBox(height: 30),
          Text(
            cardNumber,
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 2),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('KART SAHİBİ', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 10, letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text(cardHolder, style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('S.K.T', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 10, letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text(expiry, style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
