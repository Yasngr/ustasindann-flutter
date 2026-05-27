import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.0.2.2:8080";

  static Map<String, dynamic> _decodeMap(http.Response response) {
    if (response.body.isEmpty) {
      return {"success": response.statusCode >= 200 && response.statusCode < 300};
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded;
    return {"data": decoded};
  }

  static Future<Map<String, dynamic>> registerUser({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
  }) async {
    final url = Uri.parse("$baseUrl/api/auth/register");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "password": password,
        "fullName": fullName,
        "phone": phone,
        "role": role,
      }),
    );
    return _decodeMap(response);
  }

  static Future<Map<String, dynamic>> loginUser({
    required String emailOrPhone,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/api/auth/login");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"emailOrPhone": emailOrPhone, "password": password}),
    );
    return _decodeMap(response);
  }

  // ─── VEHICLES ──────────────────────────────────────────────────────────────

  static Future<List<dynamic>> getVehiclesByUserId(int userId) async {
    final url = Uri.parse("$baseUrl/api/vehicles/user/$userId");
    final response = await http.get(url, headers: {"Content-Type": "application/json"});

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Araçlar getirilemedi: ${response.statusCode}");
    }
    if (response.body.isEmpty) return [];
    final decoded = jsonDecode(response.body);
    if (decoded is List) return decoded;
    if (decoded is Map && decoded["vehicles"] is List) return decoded["vehicles"] as List;
    if (decoded is Map && decoded["data"] is List) return decoded["data"] as List;
    return [];
  }

  static Future<Map<String, dynamic>> addVehicle({
    required int userId,
    required String marka,
    required String model,
    required int yil,
    required String plaka,
    String? yakit,
    int? km,
    // Bakım tarihleri
    String? lastOilChangeDate,
    int? lastOilChangeKm,
    String? lastBrakeServiceDate,
    int? lastBrakeServiceKm,
    String? lastEngineServiceDate,
    int? lastEngineServiceKm,
    String? lastTireServiceDate,
    int? lastTireServiceKm,
    String? lastClutchServiceDate,
    int? lastClutchServiceKm,
    String? lastGeneralServiceDate,
    int? lastGeneralServiceKm,
  }) async {
    final url = Uri.parse("$baseUrl/api/vehicles");

    final body = <String, dynamic>{
      "userId": userId,
      "brand": marka,
      "model": model,
      "year": yil,
      "plate": plaka,
      if (yakit != null) "fuelType": yakit,
      if (km != null) "mileage": km,
      if (lastOilChangeDate != null) "lastOilChangeDate": lastOilChangeDate,
      if (lastOilChangeKm != null) "lastOilChangeKm": lastOilChangeKm,
      if (lastBrakeServiceDate != null) "lastBrakeServiceDate": lastBrakeServiceDate,
      if (lastBrakeServiceKm != null) "lastBrakeServiceKm": lastBrakeServiceKm,
      if (lastEngineServiceDate != null) "lastEngineServiceDate": lastEngineServiceDate,
      if (lastEngineServiceKm != null) "lastEngineServiceKm": lastEngineServiceKm,
      if (lastTireServiceDate != null) "lastTireServiceDate": lastTireServiceDate,
      if (lastTireServiceKm != null) "lastTireServiceKm": lastTireServiceKm,
      if (lastClutchServiceDate != null) "lastClutchServiceDate": lastClutchServiceDate,
      if (lastClutchServiceKm != null) "lastClutchServiceKm": lastClutchServiceKm,
      if (lastGeneralServiceDate != null) "lastGeneralServiceDate": lastGeneralServiceDate,
      if (lastGeneralServiceKm != null) "lastGeneralServiceKm": lastGeneralServiceKm,
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(response.body.isNotEmpty ? response.body : "Araç eklenemedi");
    }
    return _decodeMap(response);
  }

  static Future<Map<String, dynamic>> updateVehicle({
    required int vehicleId,
    required int userId,
    required String marka,
    required String model,
    required int yil,
    required String plaka,
    String? yakit,
    int? km,
    // Bakım tarihleri
    String? lastOilChangeDate,
    int? lastOilChangeKm,
    String? lastBrakeServiceDate,
    int? lastBrakeServiceKm,
    String? lastEngineServiceDate,
    int? lastEngineServiceKm,
    String? lastTireServiceDate,
    int? lastTireServiceKm,
    String? lastClutchServiceDate,
    int? lastClutchServiceKm,
    String? lastGeneralServiceDate,
    int? lastGeneralServiceKm,
  }) async {
    final url = Uri.parse("$baseUrl/api/vehicles/$vehicleId");

    final body = <String, dynamic>{
      "userId": userId,
      "brand": marka,
      "model": model,
      "year": yil,
      "plate": plaka,
      if (yakit != null) "fuelType": yakit,
      if (km != null) "mileage": km,
      if (lastOilChangeDate != null) "lastOilChangeDate": lastOilChangeDate,
      if (lastOilChangeKm != null) "lastOilChangeKm": lastOilChangeKm,
      if (lastBrakeServiceDate != null) "lastBrakeServiceDate": lastBrakeServiceDate,
      if (lastBrakeServiceKm != null) "lastBrakeServiceKm": lastBrakeServiceKm,
      if (lastEngineServiceDate != null) "lastEngineServiceDate": lastEngineServiceDate,
      if (lastEngineServiceKm != null) "lastEngineServiceKm": lastEngineServiceKm,
      if (lastTireServiceDate != null) "lastTireServiceDate": lastTireServiceDate,
      if (lastTireServiceKm != null) "lastTireServiceKm": lastTireServiceKm,
      if (lastClutchServiceDate != null) "lastClutchServiceDate": lastClutchServiceDate,
      if (lastClutchServiceKm != null) "lastClutchServiceKm": lastClutchServiceKm,
      if (lastGeneralServiceDate != null) "lastGeneralServiceDate": lastGeneralServiceDate,
      if (lastGeneralServiceKm != null) "lastGeneralServiceKm": lastGeneralServiceKm,
    };

    final response = await http.put(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(response.body.isNotEmpty ? response.body : "Araç güncellenemedi");
    }
    return _decodeMap(response);
  }

  /// Sadece km güncelle (PATCH)
  static Future<bool> updateVehicleMileage(int vehicleId, int mileage) async {
    final url = Uri.parse("$baseUrl/api/vehicles/$vehicleId/mileage");
    final response = await http.patch(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"mileage": mileage}),
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  static Future<void> deleteVehicle(int vehicleId) async {
    final url = Uri.parse("$baseUrl/api/vehicles/$vehicleId");
    final response = await http.delete(url, headers: {"Content-Type": "application/json"});
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Araç silinemedi: ${response.statusCode}");
    }
  }
}
