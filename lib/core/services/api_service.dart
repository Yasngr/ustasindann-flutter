import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _base = 'http://10.0.2.2:8080/api';


  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ─── AUTH ────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> loginUser({
    required String emailOrPhone,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$_base/auth/login'),
      headers: _headers,
      body: jsonEncode({'emailOrPhone': emailOrPhone, 'password': password}),
    );
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    throw Exception('Login hatası: ${res.statusCode}');
  }

  // ─── SERVICE REQUESTS ────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> createServiceRequest({
    required int customerId,
    int? vehicleId,
    required String title,
    String? description,
    required String category,
    required int targetMechanicId,
  }) async {
    final body = jsonEncode({
      'customerId': customerId,
      if (vehicleId != null) 'vehicleId': vehicleId,
      'title': title,
      if (description != null) 'description': description,
      'category': category,
      'status': 'PENDING',
    });

    final res = await http.post(
      Uri.parse('$_base/service-requests'),
      headers: _headers,
      body: body,
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Servis talebi oluşturulamadı: ${res.statusCode} - ${res.body}');
    }

    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) data = decoded;
    } catch (_) {}

    final srRaw = data['serviceRequest'];
    final sr = srRaw is Map<String, dynamic> ? srRaw : data;
    final serviceRequestId = sr['id'] as int?;

    if (serviceRequestId != null) {
      await http.post(
        Uri.parse('$_base/service-requests/targets'),
        headers: _headers,
        body: jsonEncode({
          'serviceRequestId': serviceRequestId,
          'mechanicId': targetMechanicId,
        }),
      );
    }
    return data;
  }

  static Future<List<Map<String, dynamic>>> getRequestsByCustomer(int customerId) async {
    final res = await http.get(
      Uri.parse('$_base/service-requests/customer/$customerId'),
      headers: _headers,
    );
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  static Future<bool> updateServiceRequestStatus(int id, String status) async {
    return updateServiceRequestStatusWithNotes(id, status, null);
  }

  static Future<bool> updateServiceRequestStatusWithNotes(
      int id, String status, String? completionNotes) async {
    try {
      final Map<String, String> bodyMap = {'status': status};
      if (completionNotes != null && completionNotes.isNotEmpty) {
        bodyMap['completionNotes'] = completionNotes;
      }
      final res = await http.put(
        Uri.parse('$_base/service-requests/$id/status'),
        headers: _headers,
        body: jsonEncode(bodyMap),
      );
      print('[updateStatus] id=$id status=$status => HTTP ${res.statusCode}');
      if (res.statusCode != 200) {
        print('[updateStatus] ❌ Hata body: ${res.body}');
        return false;
      }
      try {
        final body = jsonDecode(res.body);
        if (body is Map && body.containsKey('error')) {
          print('[updateStatus] ❌ Backend hatasi: ${body['error']}');
          return false;
        }
      } catch (_) {}
      return true;
    } catch (e) {
      print('[updateStatus] ❌ Exception: $e');
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getTargetsByServiceRequest(int serviceRequestId) async {
    final res = await http.get(
      Uri.parse('$_base/service-requests/$serviceRequestId/targets'),
      headers: _headers,
    );
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  // ─── PAYMENTS ────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>?> getPaymentByServiceRequest(int serviceRequestId) async {
    final res = await http.get(
      Uri.parse('$_base/payments/service-request/$serviceRequestId'),
      headers: _headers,
    );
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      if (body is Map<String, dynamic> && body.containsKey('id')) return body;
    }
    return null;
  }

  static Future<Map<String, dynamic>?> createPaymentForRequest({
    required int serviceRequestId,
    required int customerId,
    required int mechanicId,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/payments'),
        headers: _headers,
        body: jsonEncode({
          'serviceRequestId': serviceRequestId,
          'customerId': customerId,
          'userId': customerId,
          'mechanicId': mechanicId,
          'amount': 500,
          'commissionAmount': 50,
          'netAmount': 450,
          'status': 'PENDING',
          'paymentMethod': 'WALLET',
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = jsonDecode(res.body);
        print('Payment creation response: $body');
        if (body is Map<String, dynamic> && body['payment'] is Map) {
          return body['payment'] as Map<String, dynamic>;
        }
        if (body is Map<String, dynamic> && body.containsKey('id')) return body;
      } else {
        print('Payment creation failed with status: ${res.statusCode}, body: ${res.body}');
      }
    } catch (e) {
      print('Payment Creation Exception: $e');
    }
    return null;
  }

  static Future<bool> confirmPayment(int paymentId) async {
    final res = await http.put(
      Uri.parse('$_base/payments/$paymentId/confirm'),
      headers: _headers,
    );
    if (res.statusCode == 200) {
      try {
        final body = jsonDecode(res.body);
        // success: true ya da message 'onaylandi'/'tamamlandi' ise başarılı say
        if (body is Map<String, dynamic>) {
          if (body['success'] == true) return true;
          final msg = (body['message'] ?? '').toString().toLowerCase();
          if (msg.contains('onaylandi') || msg.contains('tamamlandi')) return true;
        }
      } catch (_) {}
      return true; // 200 dönüyorsa genel olarak başarılı say
    }
    return false;
  }

  static Future<bool> disputePayment(int paymentId) async {
    final res = await http.put(
      Uri.parse('$_base/payments/$paymentId/dispute'),
      headers: _headers,
    );
    return res.statusCode == 200;
  }

  static Future<List<Map<String, dynamic>>> getPaymentsByMechanic(int mechanicId) async {
    final res = await http.get(
      Uri.parse('$_base/payments/mechanic/$mechanicId'),
      headers: _headers,
    );
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  // ─── MECHANICS ───────────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getAllMechanicProfiles() async {
    final res = await http.get(Uri.parse('$_base/mechanics/profiles'), headers: _headers);
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// ✅ YENİ: Konuma göre yakındaki ustaları getirir (backend mesafeyi hesaplar).
  ///
  /// [lat] ve [lng] — kullanıcının konumu
  /// [maxKm] — opsiyonel, sadece bu kadar km içindeki ustaları getir
  ///
  /// Dönüş: Her usta için profil bilgisi + 'distanceKm' alanı (null olabilir).
  /// Liste mesafeye göre artan sırada (en yakın önce) gelir.
  static Future<List<Map<String, dynamic>>> getNearbyMechanics({
    required double lat,
    required double lng,
    double? maxKm,
  }) async {
    final qp = <String, String>{
      'lat': lat.toString(),
      'lng': lng.toString(),
    };
    if (maxKm != null) qp['maxKm'] = maxKm.toString();

    final uri = Uri.parse('$_base/mechanics/nearby').replace(queryParameters: qp);
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  static Future<Map<String, dynamic>?> getMechanicByUserId(int userId) async {
    final res = await http.get(Uri.parse('$_base/mechanics/profile/$userId'), headers: _headers);
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      if (body is Map<String, dynamic> && body.containsKey('id')) return body;
    }
    return null;
  }

  // ✅ Mechanic profil ID'sinden direkt usta adını çek (tek API çağrısı)
  static Future<String?> getMechanicNameByProfileId(int mechanicProfileId) async {
    try {
      final res = await http.get(
        Uri.parse('$_base/mechanics/profile-by-id/$mechanicProfileId/user-info'),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        if (body is Map<String, dynamic>) {
          final name = body['fullName'] as String?;
          if (name != null && name.isNotEmpty) return name;
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<List<Map<String, dynamic>>> getRequestsByMechanic(int mechanicProfileId) async {
    final res = await http.get(
      Uri.parse('$_base/service-requests/by-mechanic/$mechanicProfileId'),
      headers: _headers,
    );
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  static Future<List<String>> getMechanicSpecialties(int mechanicProfileId) async {
    final res = await http.get(
      Uri.parse('$_base/mechanics/specialties/$mechanicProfileId/categories'),
      headers: _headers,
    );
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      if (body is List) return body.cast<String>();
    }
    return [];
  }

  static Future<bool> saveSpecialties(int mechanicProfileId, List<String> categories) async {
    final res = await http.post(
      Uri.parse('$_base/mechanics/specialties/bulk/$mechanicProfileId'),
      headers: _headers,
      body: jsonEncode(categories),
    );
    return res.statusCode == 200 || res.statusCode == 201;
  }

  // ─── USERS ───────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>?> getUserById(int userId) async {
    final res = await http.get(Uri.parse('$_base/users/$userId'), headers: _headers);
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return null;
  }

  // ─── NOTIFICATIONS ───────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getNotifications(int userId) async {
    final res = await http.get(Uri.parse('$_base/notifications/user/$userId'), headers: _headers);
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  static Future<List<Map<String, dynamic>>> getUnreadNotifications(int userId) async {
    final res = await http.get(Uri.parse('$_base/notifications/user/$userId/unread'), headers: _headers);
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  static Future<bool> markNotificationRead(int notificationId) async {
    final res = await http.put(Uri.parse('$_base/notifications/$notificationId/read'), headers: _headers);
    return res.statusCode == 200;
  }

  // ─── WEEKLY TOP MECHANIC ─────────────────────────────────────────────────

  /// Bir ilçenin bu haftaki zirvedeki ustasını getirir.
  static Future<Map<String, dynamic>?> getWeeklyTopMechanic({
    required String city,
    required String district,
  }) async {
    try {
      final uri = Uri.parse('$_base/weekly-top').replace(queryParameters: {
        'city': city,
        'district': district,
      });
      final res = await http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        if (body is Map<String, dynamic> && body.containsKey('mechanicId')) {
          return body;
        }
      }
    } catch (e) {
      print('[getWeeklyTopMechanic] Hata: $e');
    }
    return null;
  }

  /// Bir usta şu an haftanın ustası mı? Rozet göstermek için kullanılır.
  static Future<Map<String, dynamic>?> checkWeeklyTopMechanic(int mechanicId) async {
    try {
      final res = await http.get(
        Uri.parse('$_base/weekly-top/check/$mechanicId'),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      print('[checkWeeklyTopMechanic] Hata: $e');
    }
    return null;
  }

  /// Manuel olarak haftanın ustalarını yeniden hesapla (geliştirme amaçlı).
  static Future<Map<String, dynamic>?> triggerWeeklyTopCalculation() async {
    try {
      final res = await http.post(
        Uri.parse('$_base/weekly-top/calculate'),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      print('[triggerWeeklyTopCalculation] Hata: $e');
    }
    return null;
  }

  // ─── WORKING HOURS ──────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getWorkingHours(int mechanicProfileId) async {
    try {
      final res = await http.get(
        Uri.parse('$_base/mechanics/working-hours/$mechanicProfileId'),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('[getWorkingHours] Hata: $e');
    }
    return [];
  }

  static Future<bool> saveWorkingHours(
      int mechanicProfileId, List<Map<String, dynamic>> hours) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/mechanics/working-hours/$mechanicProfileId/bulk'),
        headers: _headers,
        body: jsonEncode(hours),
      );
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      print('[saveWorkingHours] Hata: $e');
      return false;
    }
  }
}