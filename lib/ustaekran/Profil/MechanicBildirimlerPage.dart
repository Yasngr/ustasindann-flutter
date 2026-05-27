import 'package:flutter/material.dart';

class MechanicBildirimlerPage extends StatelessWidget {
  const MechanicBildirimlerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {
        'title': 'Yeni İş Talebi',
        'desc': 'Yakınınızda bir BMW 320i için motor onarım talebi var.',
        'time': '5 dk önce',
        'isRead': false,
        'icon': Icons.car_repair_rounded,
        'color': const Color(0xFFFF6B35),
      },
      {
        'title': 'Teklif Kabul Edildi',
        'desc': 'Ahmet K. fren balata değişimi teklifinizi kabul etti.',
        'time': '1 saat önce',
        'isRead': false,
        'icon': Icons.check_circle_outline_rounded,
        'color': const Color(0xFF27AE60),
      },
      {
        'title': 'Yeni Yorum',
        'desc': 'Son tamamladığınız iş için 5 yıldızlı bir yorum aldınız.',
        'time': '1 gün önce',
        'isRead': true,
        'icon': Icons.star_border_rounded,
        'color': const Color(0xFFFFB800),
      },
      {
        'title': 'Haftalık Kazanç Raporu',
        'desc': 'Bu haftaki kazanç raporunuz hazır, inceleyebilirsiniz.',
        'time': '2 gün önce',
        'isRead': true,
        'icon': Icons.account_balance_wallet_outlined,
        'color': const Color(0xFF2F80ED),
      },
    ];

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
          'Bildirimler',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tüm bildirimler okundu olarak işaretlendi')),
              );
            },
            child: Text('Tümünü Oku', style: TextStyle(color: Color(0xFFFF6B35), fontSize: 13)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final n = notifications[index];
          final isRead = n['isRead'] as bool;
          final color = n['color'] as Color;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isRead ? Colors.white : color.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isRead ? Colors.transparent : color.withValues(alpha: 0.2)),
              boxShadow: [
                if (isRead)
                  BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(n['icon'] as IconData, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              n['title'] as String,
                              style: TextStyle(
                                fontWeight: isRead ? FontWeight.w600 : FontWeight.w800,
                                fontSize: 15,
                                color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                              ),
                            ),
                          ),
                          if (!isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Color(0xFFFF6B35),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n['desc'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        n['time'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).textTheme.labelLarge?.color ?? Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
