import 'package:flutter/material.dart';
import 'package:ustasindann_app/core/services/api_service.dart';
import 'package:ustasindann_app/widgets/weekly_top_mechanic_card.dart'; // ✅ YENİ
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

// ✅ Türkiye için doğru koordinat tablosu (geocoding paketi yanlış sonuç verdiğinde fallback)
const Map<String, List<double>> _turkishCityCoords = {
  'adana': [37.0000, 35.3213],
  'adiyaman': [37.7648, 38.2786],
  'afyon': [38.7507, 30.5567],
  'afyonkarahisar': [38.7507, 30.5567],
  'agri': [39.7191, 43.0503],
  'aksaray': [38.3687, 34.0370],
  'amasya': [40.6499, 35.8353],
  'ankara': [39.9334, 32.8597],
  'antalya': [36.8841, 30.7056],
  'ardahan': [41.1105, 42.7022],
  'artvin': [41.1828, 41.8183],
  'aydin': [37.8444, 27.8458],
  'balikesir': [39.6484, 27.8826],
  'bartin': [41.6344, 32.3375],
  'batman': [37.8812, 41.1351],
  'bayburt': [40.2552, 40.2249],
  'bilecik': [40.1506, 29.9792],
  'bingol': [38.8854, 40.4981],
  'bitlis': [38.3938, 42.1232],
  'bolu': [40.7359, 31.6068],
  'burdur': [37.7261, 30.2900],
  'bursa': [40.1826, 29.0665],
  'canakkale': [40.1553, 26.4142],
  'cankiri': [40.6013, 33.6134],
  'corum': [40.5506, 34.9556],
  'denizli': [37.7765, 29.0864],
  'diyarbakir': [37.9144, 40.2306],
  'duzce': [40.8438, 31.1565],
  'düzce': [40.8438, 31.1565],
  'edirne': [41.6818, 26.5623],
  'elazig': [38.6810, 39.2264],
  'erzincan': [39.7500, 39.5000],
  'erzurum': [39.9043, 41.2679],
  'eskisehir': [39.7767, 30.5206],
  'eskişehir': [39.7767, 30.5206],
  'gaziantep': [37.0662, 37.3833],
  'giresun': [40.9128, 38.3895],
  'gumushane': [40.4386, 39.5086],
  'hakkari': [37.5744, 43.7408],
  'hatay': [36.4018, 36.3498],
  'igdir': [39.9167, 44.0333],
  'isparta': [37.7648, 30.5566],
  'istanbul': [41.0082, 28.9784],
  'İstanbul': [41.0082, 28.9784],
  'izmir': [38.4192, 27.1287],
  'İzmir': [38.4192, 27.1287],
  'kahramanmaras': [37.5858, 36.9371],
  'karabuk': [41.2061, 32.6204],
  'karaman': [37.1759, 33.2287],
  'kars': [40.6013, 43.0975],
  'kastamonu': [41.3887, 33.7827],
  'kayseri': [38.7312, 35.4787],
  'kilis': [36.7184, 37.1212],
  'kirikkale': [39.8468, 33.5153],
  'kirklareli': [41.7333, 27.2167],
  'kirsehir': [39.1425, 34.1709],
  'kocaeli': [40.8533, 29.8815],
  'konya': [37.8746, 32.4932],
  'kutahya': [39.4242, 29.9833],
  'malatya': [38.3552, 38.3095],
  'manisa': [38.6191, 27.4289],
  'mardin': [37.3212, 40.7245],
  'mersin': [36.8000, 34.6333],
  'mugla': [37.2153, 28.3636],
  'muş': [38.9462, 41.4912],
  'mus': [38.9462, 41.4912],
  'nevsehir': [38.6939, 34.6857],
  'nig̀de': [37.9667, 34.6833],
  'nigde': [37.9667, 34.6833],
  'ordu': [40.9839, 37.8764],
  'osmaniye': [37.0744, 36.2464],
  'rize': [41.0201, 40.5234],
  'sakarya': [40.7569, 30.3781],
  'samsun': [41.2867, 36.3300],
  'siirt': [37.9333, 41.9500],
  'sinop': [42.0231, 35.1531],
  'sirnak': [37.5164, 42.4611],
  'sivas': [39.7477, 37.0179],
  'tekirdag': [40.9781, 27.5115],
  'tekirdăg': [40.9781, 27.5115],
  'tokat': [40.3167, 36.5500],
  'trabzon': [41.0015, 39.7178],
  'tunceli': [39.1079, 39.5481],
  'sanliurfa': [37.1591, 38.7969],
  'şanlıurfa': [37.1591, 38.7969],
  'usak': [38.6823, 29.4082],
  'van': [38.4891, 43.4089],
  'yalova': [40.6500, 29.2667],
  'yozgat': [39.8181, 34.8147],
  'zonguldak': [41.4564, 31.7987],
};

class NearbyMechanicsPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const NearbyMechanicsPage({super.key, required this.user});

  @override
  State<NearbyMechanicsPage> createState() => _NearbyMechanicsPageState();
}

class _NearbyMechanicsPageState extends State<NearbyMechanicsPage> {
  String _selectedFilter = 'Tümü';
  String _sortBy = 'Mesafe';
  String _searchQuery = '';
  bool _loading = true;
  bool _locationDenied = false;
  Position? _userPosition;
  String _userCity = ''; // ✅ Kullanıcının şehir adı

  final TextEditingController _searchCtrl = TextEditingController();

  // Backend'den çekilen usta listesi
  List<Map<String, dynamic>> _mechanics = [];

  // ✅ YENİ: Haftanın ustası ID'leri (rozet için)
  final Set<int> _weeklyTopMechanicIds = {};

  final List<String> _filters = ['Tümü', 'Motor', 'Elektrik', 'Fren', 'Lastik', 'Kaporta'];
  final List<String> _sortOptions = ['Mesafe', 'Puan', 'Fiyat']; // ✅ Mesafe en başta

  @override
  void initState() {
    super.initState();
    _initialize(); // ✅ Sayfa açılır açılmaz otomatik konum + usta yükleme
    _searchCtrl.addListener(() {
      setState(() => _searchQuery = _searchCtrl.text.toLowerCase().trim());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// ✅ YENİ: Sayfa açılınca önce konum al, sonra ustaları yükle
  Future<void> _initialize() async {
    setState(() => _loading = true);
    // Önce konumu almaya çalış (hata olsa da listeyi yükle)
    await _fetchUserLocation(showSnackBar: false);
    // Sonra ustaları yükle
    await _loadMechanics();
  }

  /// ✅ YENİ: Kullanıcının konumunu alır. Hata olsa bile akış devam eder.
  Future<bool> _fetchUserLocation({bool showSnackBar = true}) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (showSnackBar && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Konum servisleri kapalı. Lütfen açın.')),
          );
        }
        setState(() => _locationDenied = true);
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (showSnackBar && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Konum izni reddedildi.')),
            );
          }
          setState(() => _locationDenied = true);
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (showSnackBar && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Konum izni kalıcı reddedildi. Ayarlardan açın.')),
          );
        }
        setState(() => _locationDenied = true);
        return false;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      debugPrint('[NearbyMechanics] ✅ Konum alındı: ${position.latitude}, ${position.longitude}');

      // ✅ Türkiye sınırları kontrolü (Enlem: 35.8-42.3, Boylam: 25.7-44.9)
      final bool inTurkey = position.latitude >= 35.8 &&
          position.latitude <= 42.3 &&
          position.longitude >= 25.7 &&
          position.longitude <= 44.9;

      if (!inTurkey) {
        debugPrint('[NearbyMechanics] ⚠️ Konum Türkiye dışında: ${position.latitude}, ${position.longitude}');
        // EmülatOr veya sahte konum — manuel şehir seçimi
        if (mounted) {
          await _showManualCityDialog();
        }
        setState(() => _loading = false);
        return true; // Akış devam etsin
      }

      // ✅ Ters geocoding: koordinattan şehir adı çıkar
      String cityName = '';
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          cityName = p.administrativeArea ?? p.subAdministrativeArea ?? p.locality ?? '';
          debugPrint('[NearbyMechanics] Şehir: $cityName');
        }
      } catch (e) {
        debugPrint('[NearbyMechanics] Ters geocoding hatası: $e');
      }

      setState(() {
        _userPosition = position;
        _userCity = cityName;
        _locationDenied = false;
      });
      return true;
    } catch (e) {
      debugPrint('[NearbyMechanics] ❌ Konum alınamadı: $e');
      if (showSnackBar && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Konum alınamadı: $e')),
        );
      }
      setState(() => _locationDenied = true);
      return false;
    }
  }

  /// Türkiye şehirlerini alfabetik gösteren manuel seçim dialogı
  Future<void> _showManualCityDialog() async {
    final List<String> cities = [
      'Adana', 'Adıyaman', 'Afyonkarahisar', 'Ağrı', 'Aksaray', 'Amasya', 'Ankara',
      'Antalya', 'Artvin', 'Aydın', 'Balıkesir', 'Bartın', 'Batman', 'Bayburt',
      'Bilecik', 'Bingöl', 'Bitlis', 'Bolu', 'Burdur', 'Bursa', 'Çanakkale',
      'Çankırı', 'Çorum', 'Denizli', 'Diyarbakır', 'Düzce', 'Edirne', 'Elazığ',
      'Erzincan', 'Erzurum', 'Eskişehir', 'Gaziantep', 'Giresun', 'Gümüşhane',
      'Hakkari', 'Hatay', 'Iğdır', 'Isparta', 'İstanbul', 'İzmir',
      'Kahramanmaraş', 'Karabük', 'Karaman', 'Kars', 'Kastamonu', 'Kayseri',
      'Kilis', 'Kırıkkale', 'Kırklareli', 'Kırşehir', 'Kocaeli', 'Konya',
      'Kütahya', 'Malatya', 'Manisa', 'Mardin', 'Mersin', 'Muğla', 'Muş',
      'Nevşehir', 'Niğde', 'Ordu', 'Osmaniye', 'Rize', 'Sakarya', 'Samsun',
      'Siirt', 'Sinop', 'Şırnak', 'Sivas', 'Tekirdağ', 'Tokat', 'Trabzon',
      'Tunceli', 'Şanlıurfa', 'Uşak', 'Van', 'Yalova', 'Yozgat', 'Zonguldak',
    ];

    String? selected = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        String? chosen;
        return StatefulBuilder(
          builder: (ctx, setDlg) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.location_city_rounded, color: Color(0xFF2F80ED)),
                SizedBox(width: 8),
                Text('Bulunduğunuz Şehir',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GPS konumunuz doğrulanamadı. Lütfen bulunduğunuz şehri seçin:',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: chosen,
                  decoration: InputDecoration(
                    labelText: 'Şehir seçin',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.location_on_rounded),
                  ),
                  items: cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setDlg(() => chosen = v),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, null),
                child: const Text('Vazgeç', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: chosen != null ? () => Navigator.pop(ctx, chosen) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F80ED),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Onayla'),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      _setManualCity(selected);
    }
  }

  /// Seçilen şehre göre konum ve mesafeleri ayarla
  void _setManualCity(String cityName) {
    final key = cityName.toLowerCase()
        .replaceAll('ç', 'c').replaceAll('ğ', 'g').replaceAll('ı', 'i')
        .replaceAll('ö', 'o').replaceAll('ş', 's').replaceAll('ü', 'u')
        .replaceAll('â', 'a').replaceAll('î', 'i').replaceAll('û', 'u');

    // İlk önce orijinal adıyla dene, yoksa normalize edilmiş haliyle
    List<double>? coords = _turkishCityCoords[cityName.toLowerCase()];
    coords ??= _turkishCityCoords[key];

    if (coords != null) {
      final fakeLat = coords[0];
      final fakeLng = coords[1];
      setState(() {
        _userCity = cityName;
        _userPosition = Position(
          latitude: fakeLat,
          longitude: fakeLng,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
        _sortBy = 'Mesafe';
      });
      _calculateDistances();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('✅ Konumunuz $cityName olarak ayarlandı'),
          backgroundColor: const Color(0xFF27AE60),
          duration: const Duration(seconds: 2),
        ));
      }
    }
  }

  /// Kullanıcı yeşil konum butonuna basınca tetiklenir
  Future<void> _getLocationAndSort() async {
    setState(() => _loading = true);
    final ok = await _fetchUserLocation(showSnackBar: true);
    if (ok) {
      _calculateDistances();
      setState(() => _sortBy = 'Mesafe');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Konum alındı, ustalar mesafeye göre sıralandı'),
            backgroundColor: Color(0xFF27AE60),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
    setState(() => _loading = false);
  }

  void _calculateDistances() {
    if (_userPosition == null) return;
    for (var m in _mechanics) {
      final lat = m['latitude'];
      final lng = m['longitude'];
      if (lat is double && lng is double) {
        // (0,0) koordinatları geçersiz say
        if (lat == 0.0 && lng == 0.0) {
          m['distance'] = -1.0;
          continue;
        }
        final distanceInMeters = Geolocator.distanceBetween(
          _userPosition!.latitude,
          _userPosition!.longitude,
          lat,
          lng,
        );
        m['distance'] = distanceInMeters / 1000.0; // km
      } else {
        m['distance'] = -1.0; // bilinmeyen
      }
    }
  }

  Future<void> _loadMechanics() async {
    try {
      // ✅ Backend'den tüm mechanic_profiles çek
      final profiles = await ApiService.getAllMechanicProfiles();
      debugPrint('[NearbyMechanics] Toplam profil sayısı: ${profiles.length}');

      final List<Map<String, dynamic>> mechanics = [];

      for (final profile in profiles) {
        try {
          final userId = profile['userId'] is int
              ? profile['userId'] as int
              : int.tryParse(profile['userId']?.toString() ?? '');

          final int profileId = profile['id'] is int
              ? profile['id'] as int
              : int.tryParse(profile['id']?.toString() ?? '') ?? 0;

          String userName = 'Usta';
          if (userId != null) {
            final user = await ApiService.getUserById(userId);
            if (user != null) {
              userName = user['fullName'] as String? ?? 'Usta';
            }
          }

          final List<String> tags = await ApiService.getMechanicSpecialties(profileId);
          final effectiveTags = tags.isEmpty ? ['Genel'] : tags;
          final String primarySpecialty = effectiveTags.length == 1 && effectiveTags.first == 'Genel'
              ? 'Genel Bakım & Onarım'
              : effectiveTags.join(' · ');

          double minPrice = 250.0;
          final rawPrice = profile['minPrice'];
          if (rawPrice != null) {
            if (rawPrice is num) {
              minPrice = rawPrice.toDouble();
            } else {
              minPrice = double.tryParse(rawPrice.toString()) ?? 250.0;
            }
          }

          double rating = 4.5;
          final rawRating = profile['averageRating'];
          if (rawRating != null) {
            if (rawRating is num) {
              rating = rawRating.toDouble();
            } else {
              rating = double.tryParse(rawRating.toString()) ?? 4.5;
            }
          }

          double? lat;
          double? lng;
          if (profile['latitude'] != null) {
            lat = double.tryParse(profile['latitude'].toString());
          }
          if (profile['longitude'] != null) {
            lng = double.tryParse(profile['longitude'].toString());
          }

          // ✅ (0,0) geçersiz, NULL gibi davran
          if (lat != null && lng != null && lat == 0.0 && lng == 0.0) {
            lat = null;
            lng = null;
          }

          // ✅ Koordinat yok — Türk şehir tablosundan bul
          if (lat == null && lng == null) {
            final cityStr = (profile['city'] as String? ?? '').trim().toLowerCase();
            final coords = _turkishCityCoords[cityStr];
            if (coords != null) {
              lat = coords[0];
              lng = coords[1];
              debugPrint('[Geocoding] ✅ Tablo: $cityStr → $lat, $lng');
            } else if (cityStr.isNotEmpty) {
              // Tablo yoksa geocoding paketi dene
              try {
                List<Location> locations = await locationFromAddress("$cityStr, Turkey");
                if (locations.isNotEmpty) {
                  lat = locations.first.latitude;
                  lng = locations.first.longitude;
                  debugPrint('[Geocoding] ✅ API: $cityStr → $lat, $lng');
                }
              } catch (e) {
                debugPrint('[Geocoding] ❌ $cityStr: $e');
              }
            }
          }

          // ✅ Mesafeyi şimdi hesapla (konum varsa)
          double distance = -1.0;
          if (_userPosition != null && lat != null && lng != null) {
            final meters = Geolocator.distanceBetween(
              _userPosition!.latitude,
              _userPosition!.longitude,
              lat,
              lng,
            );
            distance = meters / 1000.0;
          }

          // ✅ YENİ: Bu usta haftanın ustası mı kontrol et
          bool isWeeklyTop = false;
          try {
            final check = await ApiService.checkWeeklyTopMechanic(profileId);
            if (check != null && check['isTop'] == true) {
              isWeeklyTop = true;
              _weeklyTopMechanicIds.add(profileId);
            }
          } catch (_) {}

          mechanics.add({
            'dbId': profileId,
            'userId': userId ?? 0,
            'name': userName,
            'specialty': primarySpecialty,
            'tags': effectiveTags,
            'rating': rating,
            'reviews': profile['totalReviews'] as int? ?? 0,
            'distance': distance,
            'latitude': lat,
            'longitude': lng,
            'price': minPrice.toInt(),
            'available': true,
            'completedJobs': profile['totalJobs'] as int? ?? 0,
            'responseTime': '~20 dk',
            'guarantee': '1 ay',
            'city': profile['city'] as String? ?? '',
            'isWeeklyTop': isWeeklyTop, // ✅ YENİ
          });
        } catch (profileError) {
          debugPrint('[NearbyMechanics] Profil parse hatası: $profileError');
        }
      }

      debugPrint('[NearbyMechanics] Yüklenen usta sayısı: ${mechanics.length}');
      debugPrint('[NearbyMechanics] Haftanın ustaları: ${_weeklyTopMechanicIds.length}');
      if (mounted) {
        setState(() {
          _mechanics = mechanics;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('[NearbyMechanics] HATA: $e');
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ustalar yüklenemedi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  List<Map<String, dynamic>> get _filteredMechanics {
    var list = _mechanics.where((m) {
      // Kategori filtresi
      if (_selectedFilter != 'Tümü') {
        final tags = (m['tags'] as List<dynamic>)
            .map((t) => t.toString().toLowerCase().trim())
            .toList();
        final filterLower = _selectedFilter.toLowerCase().trim();
        final tagMatch = tags.any((t) => t == filterLower || t.contains(filterLower) || filterLower.contains(t));
        if (!tagMatch) return false;
      }

      // Arama filtresi
      if (_searchQuery.isNotEmpty) {
        final name = (m['name'] as String? ?? '').toLowerCase();
        final specialty = (m['specialty'] as String? ?? '').toLowerCase();
        final tags = (m['tags'] as List<dynamic>)
            .map((t) => t.toString().toLowerCase())
            .join(' ');
        final city = (m['city'] as String? ?? '').toLowerCase();
        final haystack = '$name $specialty $tags $city';
        if (!haystack.contains(_searchQuery)) return false;
      }

      return true;
    }).toList();

    list.sort((a, b) {
      // ✅ YENİ: Haftanın ustaları her zaman üstte
      final aTop = a['isWeeklyTop'] == true;
      final bTop = b['isWeeklyTop'] == true;
      if (aTop && !bTop) return -1;
      if (!aTop && bTop) return 1;

      if (_sortBy == 'Puan') return (b['rating'] as double).compareTo(a['rating'] as double);
      if (_sortBy == 'Mesafe') {
        final dA = a['distance'] as double;
        final dB = b['distance'] as double;
        // Bilinmeyen (-1.0) mesafeleri sona at
        if (dA < 0 && dB >= 0) return 1;
        if (dA >= 0 && dB < 0) return -1;
        return dA.compareTo(dB);
      }
      if (_sortBy == 'Fiyat') return (a['price'] as int).compareTo(b['price'] as int);
      return 0;
    });
    return list;
  }

  // ─── Teklif gönder ───────────────────────────────────────────────────────
  void _showTeklifDialog(BuildContext context, Map<String, dynamic> mechanic) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedCategory = 'Motor';
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Text('Teklif Gönder',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).textTheme.bodyLarge?.color)),
                const SizedBox(height: 4),
                Text(mechanic['name'] as String,
                    style: const TextStyle(color: Color(0xFF2F80ED), fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Sorun Başlığı *',
                    hintText: 'Örn: Motor arıza sesi geliyor',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.build_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Açıklama (isteğe bağlı)',
                    hintText: 'Sorunu detaylı açıklayın...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.description_outlined),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: ['Motor', 'Elektrik', 'Fren', 'Lastik', 'Kaporta', 'Genel']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setModal(() => selectedCategory = v ?? selectedCategory),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: sending ? null : () async {
                      if (titleCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Lütfen sorun başlığı girin')));
                        return;
                      }
                      setModal(() => sending = true);
                      try {
                        final int userId = widget.user['id'] as int? ?? 1;
                        final int mechanicProfileId = mechanic['dbId'] as int;

                        await ApiService.createServiceRequest(
                          customerId: userId,
                          title: titleCtrl.text.trim(),
                          description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                          category: selectedCategory,
                          targetMechanicId: mechanicProfileId,
                        );

                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('✅ Teklif ${mechanic['name']} ustasına gönderildi!'),
                            backgroundColor: const Color(0xFF27AE60),
                            behavior: SnackBarBehavior.floating,
                          ));
                        }
                      } catch (e) {
                        setModal(() => sending = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2F80ED), foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0,
                    ),
                    child: sending
                        ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Teklif Gönder',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sıralama', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                color: Theme.of(context).textTheme.bodyLarge?.color)),
            const SizedBox(height: 16),
            ..._sortOptions.map((opt) {
              final bool needsLocation = opt == 'Mesafe' && _userPosition == null;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(opt, style: TextStyle(fontSize: 15, color: Theme.of(context).textTheme.bodyLarge?.color)),
                subtitle: needsLocation
                    ? const Text('Konum izni gerekli', style: TextStyle(fontSize: 11, color: Colors.orange))
                    : null,
                trailing: _sortBy == opt ? const Icon(Icons.check_rounded, color: Color(0xFF2F80ED)) : null,
                onTap: () async {
                  Navigator.pop(context);
                  if (opt == 'Mesafe' && _userPosition == null) {
                    await _getLocationAndSort();
                  } else {
                    setState(() => _sortBy = opt);
                  }
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, size: 20, color: Theme.of(context).textTheme.bodyLarge?.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Yakındaki Ustalar',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                color: Theme.of(context).textTheme.bodyLarge?.color)),
        // ✅ Kullanıcının şehri AppBar'da göster
        bottom: _userCity.isNotEmpty
            ? PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on_rounded, size: 13, color: Color(0xFF27AE60)),
                const SizedBox(width: 4),
                Text(
                  'Konumunuz: $_userCity',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF27AE60), fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2F80ED)),
            onPressed: () async {
              setState(() => _loading = true);
              await _loadMechanics();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // ✅ Konum durumu uyarı bandı
          if (_locationDenied && _userPosition == null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: const Color(0xFFFFF3CD),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: Color(0xFF856404)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Konuma göre sıralama için izin gerekli',
                      style: TextStyle(fontSize: 12.5, color: Color(0xFF856404)),
                    ),
                  ),
                  TextButton(
                    onPressed: _getLocationAndSort,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF856404),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('İzin Ver', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          _buildSearchAndSort(),
          _buildFilterChips(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF2F80ED)))
                : _filteredMechanics.isEmpty
                ? _buildEmpty()
                : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                // ✅ YENİ: Listenin en üstüne Haftanın Ustası kartı
                // Şimdilik Düzce/Merkez sabit — ileride kullanıcının ili/ilçesine bağlanabilir
                const WeeklyTopMechanicCard(
                  city: 'Düzce',
                  district: 'Merkez',
                ),
                const SizedBox(height: 4),
                // Usta listesi
                ..._filteredMechanics.map((m) => _buildMechanicCard(m)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndSort() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _searchQuery.isNotEmpty
                      ? const Color(0xFF2F80ED).withValues(alpha: 0.5)
                      : const Color(0xFFE8E8F0),
                ),
              ),
              child: Row(children: [
                const SizedBox(width: 12),
                Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: _searchQuery.isNotEmpty
                      ? const Color(0xFF2F80ED)
                      : const Color(0xFFB0B0C8),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Usta adı veya uzmanlık ara...',
                      hintStyle: TextStyle(fontSize: 13, color: Color(0xFFB0B0C8)),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    textAlignVertical: TextAlignVertical.center,
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchCtrl.clear();
                      setState(() => _searchQuery = '');
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: Icon(Icons.close_rounded, size: 16, color: Color(0xFFB0B0C8)),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(width: 8),
          // ✅ Konum butonu — aktifse yeşil, değilse gri
          GestureDetector(
            onTap: _getLocationAndSort,
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: _userPosition != null
                    ? const Color(0xFF27AE60).withValues(alpha: 0.15)
                    : const Color(0xFFE67E22).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _userPosition != null
                      ? const Color(0xFF27AE60).withValues(alpha: 0.3)
                      : const Color(0xFFE67E22).withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                _userPosition != null ? Icons.my_location_rounded : Icons.location_searching_rounded,
                size: 20,
                color: _userPosition != null ? const Color(0xFF27AE60) : const Color(0xFFE67E22),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _showSortSheet,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF2F80ED).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                const Icon(Icons.sort_rounded, size: 16, color: Color(0xFF2F80ED)),
                const SizedBox(width: 6),
                Text(_sortBy, style: const TextStyle(fontSize: 13, color: Color(0xFF2F80ED), fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      color: Colors.white,
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        itemBuilder: (_, i) {
          final isSelected = _selectedFilter == _filters[i];
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = _filters[i]),
            child: Container(
              margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF2F80ED) : const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? const Color(0xFF2F80ED) : const Color(0xFFE8E8F0)),
              ),
              child: Text(_filters[i],
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color)),
            ),
          );
        },
      ),
    );
  }

  /// ✅ Mesafeyi okunabilir formata çevirir
  String _formatDistance(double km) {
    if (km < 0) return 'Bilinmiyor';
    if (km < 1) return '${(km * 1000).toStringAsFixed(0)} m';
    if (km < 10) return '${km.toStringAsFixed(1)} km';
    return '${km.toStringAsFixed(0)} km';
  }

  Widget _buildMechanicCard(Map<String, dynamic> m) {
    final bool available = m['available'] as bool;
    final double distance = m['distance'] as double;
    final bool isWeeklyTop = m['isWeeklyTop'] == true; // ✅ YENİ

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => MechanicDetailPage(
          mechanic: m,
          userId: widget.user['id'] as int? ?? 1,
          onTeklifGonder: (mechanic) => _showTeklifDialog(context, mechanic),
        ),
      )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          // ✅ Haftanın ustasının kartına altın çerçeve
          border: isWeeklyTop
              ? Border.all(color: const Color(0xFFFFB800), width: 2)
              : null,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Row(children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF2F80ED), Color(0xFF56CCF2)]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.handyman_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(m['name'] as String,
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15,
                          color: Theme.of(context).textTheme.bodyLarge?.color))),
                  // ✅ YENİ: Haftanın ustası rozeti
                  if (isWeeklyTop) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFB800), Color(0xFFFF6F00)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.emoji_events_rounded, color: Colors.white, size: 11),
                        SizedBox(width: 2),
                        Text('Zirvede',
                            style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                      ]),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Container(width: 8, height: 8,
                      decoration: BoxDecoration(
                          color: available ? const Color(0xFF27AE60) : const Color(0xFFE74C3C),
                          shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  Text(available ? 'Müsait' : 'Meşgul',
                      style: TextStyle(fontSize: 11,
                          color: available ? const Color(0xFF27AE60) : const Color(0xFFE74C3C),
                          fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 3),
                Text(m['specialty'] as String,
                    style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.labelLarge?.color)),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFFB800)),
                  const SizedBox(width: 3),
                  Text('${m['rating']}',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                          color: Theme.of(context).textTheme.bodyLarge?.color)),
                  Text(' (${m['reviews']})',
                      style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.labelLarge?.color)),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.location_on_rounded,
                    size: 12,
                    color: distance < 0
                        ? Theme.of(context).textTheme.labelLarge?.color
                        : const Color(0xFF27AE60),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    _formatDistance(distance),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: distance < 0
                          ? Theme.of(context).textTheme.labelLarge?.color
                          : const Color(0xFF27AE60),
                      fontWeight: distance < 0 ? FontWeight.normal : FontWeight.w600,
                    ),
                  ),
                ]),
              ])),
            ]),
            // Uzmanlık etiketleri
            if ((m['tags'] as List).isNotEmpty && !(m['tags'] as List).contains('Genel'))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: (m['tags'] as List<dynamic>).map((tag) {
                    final tagStr = tag as String;
                    final tagColor = _tagColor(tagStr);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: tagColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: tagColor.withValues(alpha: 0.35), width: 1),
                      ),
                      child: Text(tagStr,
                          style: TextStyle(fontSize: 10.5, color: tagColor, fontWeight: FontWeight.w700)),
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 12),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            const SizedBox(height: 12),
            Row(children: [
              _chip(Icons.check_circle_outline_rounded, '${m['completedJobs']} iş', const Color(0xFF27AE60)),
              const SizedBox(width: 8),
              _chip(Icons.timer_outlined, m['responseTime'] as String, const Color(0xFF9B59B6)),
              const SizedBox(width: 8),
              _chip(Icons.verified_outlined, m['guarantee'] as String, const Color(0xFFE67E22)),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${m['price']} ₺/saat',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15,
                        color: Theme.of(context).textTheme.bodyLarge?.color)),
                const SizedBox(height: 5),
                GestureDetector(
                  onTap: available ? () => _showTeklifDialog(context, m) : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: available ? const Color(0xFF2F80ED) : const Color(0xFFE8E8F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(available ? 'Teklif Al' : 'Meşgul',
                        style: TextStyle(
                            color: available ? Colors.white : const Color(0xFFB0B0C8),
                            fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Color _tagColor(String tag) {
    switch (tag) {
      case 'Motor':   return const Color(0xFFE74C3C);
      case 'Elektrik': return const Color(0xFFF39C12);
      case 'Fren':    return const Color(0xFF8E44AD);
      case 'Lastik':  return const Color(0xFF27AE60);
      case 'Kaporta': return const Color(0xFF2F80ED);
      default:        return const Color(0xFF7F8C8D);
    }
  }

  Widget _buildEmpty() {
    final bool hasFilter = _selectedFilter != 'Tümü';
    final bool hasSearch = _searchQuery.isNotEmpty;
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(
          hasFilter || hasSearch ? Icons.search_off_rounded : Icons.handyman_outlined,
          size: 64,
          color: const Color(0xFFD0D0E8),
        ),
        const SizedBox(height: 12),
        Text(
          hasFilter || hasSearch
              ? '"${hasSearch ? _searchQuery : _selectedFilter}" için usta bulunamadı'
              : 'Usta bulunamadı',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).textTheme.labelLarge?.color,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (hasFilter || hasSearch) ...[
          const SizedBox(height: 8),
          Text(
            'Farklı bir kategori veya arama terimi deneyin',
            style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.labelLarge?.color),
          ),
          const SizedBox(height: 16),
          Row(mainAxisSize: MainAxisSize.min, children: [
            if (hasSearch)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: OutlinedButton.icon(
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                  icon: const Icon(Icons.close_rounded, size: 14),
                  label: const Text('Aramayı Temizle'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2F80ED),
                    side: const BorderSide(color: Color(0xFF2F80ED)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            if (hasFilter)
              OutlinedButton.icon(
                onPressed: () => setState(() => _selectedFilter = 'Tümü'),
                icon: const Icon(Icons.filter_alt_off_rounded, size: 14),
                label: const Text('Filtreyi Kaldır'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2F80ED),
                  side: const BorderSide(color: Color(0xFF2F80ED)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
          ]),
        ] else ...[
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              setState(() => _loading = true);
              await _loadMechanics();
            },
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Yenile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2F80ED),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ]),
    );
  }
}


// ══════════════════════════════════════════════════════════════════
// USTA DETAY SAYFASI
// ══════════════════════════════════════════════════════════════════
class MechanicDetailPage extends StatelessWidget {
  final Map<String, dynamic> mechanic;
  final int userId;
  final void Function(Map<String, dynamic>) onTeklifGonder;

  const MechanicDetailPage({
    super.key,
    required this.mechanic,
    required this.userId,
    required this.onTeklifGonder,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildHeader(context),
          SliverToBoxAdapter(child: _buildStats(context)),
          SliverToBoxAdapter(child: _buildInfo(context)),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200, pinned: true,
      backgroundColor: const Color(0xFF1A1A2E),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF1A1A2E), Color(0xFF2F80ED)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: SafeArea(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
            child: Row(children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                ),
                child: const Icon(Icons.handyman_rounded, color: Colors.white, size: 36),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(mechanic['name'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(mechanic['specialty'] as String,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.star_rounded, size: 15, color: Color(0xFFFFB800)),
                  const SizedBox(width: 4),
                  Text('${mechanic['rating']} · ${mechanic['reviews']} yorum',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                ]),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (mechanic['available'] as bool) ? const Color(0xFF27AE60) : const Color(0xFFE74C3C),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text((mechanic['available'] as bool) ? 'Müsait' : 'Meşgul',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ]),
          )),
        ),
      ),
    );
  }

  Widget _buildStats(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        _statCard(context, '${mechanic['completedJobs']}', 'Tamamlanan İş', Icons.check_circle_outline_rounded, const Color(0xFF27AE60)),
        const SizedBox(width: 10),
        _statCard(context, mechanic['responseTime'] as String, 'Yanıt Süresi', Icons.timer_outlined, const Color(0xFF9B59B6)),
        const SizedBox(width: 10),
        _statCard(context, mechanic['guarantee'] as String, 'Garanti', Icons.verified_outlined, const Color(0xFFE67E22)),
      ]),
    );
  }

  Widget _statCard(BuildContext context, String value, String label, IconData icon, Color color) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3))]),
      child: Column(children: [
        Icon(icon, color: color, size: 22), const SizedBox(height: 6),
        Text(value, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color)),
        Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: Theme.of(context).textTheme.labelLarge?.color)),
      ]),
    ));
  }

  Widget _buildInfo(BuildContext context) {
    final double distance = (mechanic['distance'] as double?) ?? -1.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Bilgiler', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyLarge?.color)),
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.location_on_rounded, size: 16, color: Theme.of(context).textTheme.labelLarge?.color),
            const SizedBox(width: 6),
            Text(mechanic['city'] as String? ?? 'Belirtilmedi',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.labelLarge?.color)),
            const Spacer(),
            Icon(Icons.access_time_rounded, size: 16, color: Theme.of(context).textTheme.labelLarge?.color),
            const SizedBox(width: 6),
            Text('Pzt-Cts: 08:00-18:00',
                style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.labelLarge?.color)),
          ]),
          if (distance >= 0) ...[
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.directions_car_rounded, size: 16, color: Color(0xFF27AE60)),
              const SizedBox(width: 6),
              Text(
                distance < 1
                    ? '${(distance * 1000).toStringAsFixed(0)} m uzaklıkta'
                    : '${distance.toStringAsFixed(1)} km uzaklıkta',
                style: const TextStyle(fontSize: 13, color: Color(0xFF27AE60), fontWeight: FontWeight.w600),
              ),
            ]),
          ],
        ]),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(color: Theme.of(context).cardColor,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -4))]),
      child: Row(children: [
        Expanded(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${mechanic['price']} ₺/saat',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Theme.of(context).textTheme.bodyLarge?.color)),
          Text('başlangıç fiyatı', style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.labelLarge?.color)),
        ])),
        const SizedBox(width: 12),
        Expanded(child: ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            onTeklifGonder(mechanic);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2F80ED),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0,
          ),
          child: const Text('Teklif İste', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
        )),
      ]),
    );
  }
}