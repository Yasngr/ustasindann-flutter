import 'package:flutter/material.dart';
import 'package:ustasindann_app/core/services/api_service.dart';

class BildirimlerPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const BildirimlerPage({super.key, required this.user});

  @override
  State<BildirimlerPage> createState() => _BildirimlerPageState();
}

class _BildirimlerPageState extends State<BildirimlerPage> {
  List<Map<String, dynamic>> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _loading = true);
    try {
      final int userId = widget.user['id'] as int? ?? 1;
      final data = await ApiService.getNotifications(userId);
      if (mounted) {
        setState(() {
          // En yeni önce
          _notifications = data.reversed.toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markAllRead() async {
    final int userId = widget.user['id'] as int? ?? 1;
    final unread = _notifications.where((n) => n['isRead'] == false).toList();
    for (final n in unread) {
      await ApiService.markNotificationRead(n['id'] as int);
    }
    await _loadNotifications();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tüm bildirimler okundu olarak işaretlendi'),
          backgroundColor: Color(0xFF27AE60),
        ),
      );
    }
  }

  Future<void> _markRead(int id) async {
    await ApiService.markNotificationRead(id);
    setState(() {
      final idx = _notifications.indexWhere((n) => n['id'] == id);
      if (idx != -1) _notifications[idx]['isRead'] = true;
    });
  }

  // Bildirim tipine göre ikon ve renk
  IconData _getIcon(String? type, String title) {
    if (type == 'SERVICE_REQUEST') {
      if (title.contains('Kabul')) return Icons.check_circle_outline_rounded;
      if (title.contains('Redd')) return Icons.cancel_outlined;
      if (title.contains('Tamamlandı')) return Icons.done_all_rounded;
      return Icons.build_outlined;
    }
    return Icons.notifications_outlined;
  }

  Color _getColor(String? type, String title) {
    if (type == 'SERVICE_REQUEST') {
      if (title.contains('Kabul') || title.contains('Tamamlandı')) return const Color(0xFF27AE60);
      if (title.contains('Redd')) return const Color(0xFFE74C3C);
      return const Color(0xFF2F80ED);
    }
    return const Color(0xFF9B59B6);
  }

  String _timeAgo(String? createdAt) {
    if (createdAt == null) return '';
    try {
      final dt = DateTime.parse(createdAt);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
      if (diff.inHours < 24) return '${diff.inHours} saat önce';
      return '${diff.inDays} gün önce';
    } catch (_) {
      return '';
    }
  }

  int get _unreadCount => _notifications.where((n) => n['isRead'] == false).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, size: 20,
              color: Theme.of(context).textTheme.bodyLarge?.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Bildirimler',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyLarge?.color)),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                    color: const Color(0xFFE74C3C), borderRadius: BorderRadius.circular(10)),
                child: Text('$_unreadCount',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Tümünü Oku',
                  style: TextStyle(color: Color(0xFF2F80ED), fontSize: 13, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2F80ED)))
          : _notifications.isEmpty
          ? _buildEmpty()
          : RefreshIndicator(
        onRefresh: _loadNotifications,
        color: const Color(0xFF2F80ED),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _notifications.length,
          itemBuilder: (_, i) => _buildCard(_notifications[i]),
        ),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> n) {
    final isRead = n['isRead'] as bool? ?? true;
    final title = n['title'] as String? ?? '';
    final message = n['message'] as String? ?? '';
    final type = n['type'] as String?;
    final createdAt = n['createdAt'] as String?;
    final id = n['id'] as int;

    final color = _getColor(type, title);
    final icon = _getIcon(type, title);
    final timeStr = _timeAgo(createdAt);

    return GestureDetector(
      onTap: () {
        if (!isRead) _markRead(id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRead
              ? Theme.of(context).cardColor
              : color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isRead ? Theme.of(context).dividerColor : color.withValues(alpha: 0.25)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: isRead ? 0.03 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 22),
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
                        child: Text(title,
                            style: TextStyle(
                              fontWeight: isRead ? FontWeight.w600 : FontWeight.w800,
                              fontSize: 14,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            )),
                      ),
                      if (!isRead)
                        Container(
                          width: 8, height: 8,
                          decoration: const BoxDecoration(
                              color: Color(0xFF2F80ED), shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(message,
                      style: TextStyle(fontSize: 13,
                          color: Theme.of(context).textTheme.bodyMedium?.color, height: 1.4)),
                  const SizedBox(height: 8),
                  Text(timeStr,
                      style: TextStyle(fontSize: 11,
                          color: Theme.of(context).textTheme.labelLarge?.color,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
              color: const Color(0xFF2F80ED).withValues(alpha: 0.08),
              shape: BoxShape.circle),
          child: const Icon(Icons.notifications_off_outlined, size: 40, color: Color(0xFFB0B0C8)),
        ),
        const SizedBox(height: 16),
        const Text('Henüz bildirim yok',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 8),
        const Text('Teklif durumları burada görünecek',
            style: TextStyle(fontSize: 13, color: Color(0xFF8A8FA8))),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: _loadNotifications,
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Yenile'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2F80ED),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
        ),
      ]),
    );
  }
}