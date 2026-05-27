import 'package:flutter/material.dart';

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];

  bool _isTyping = false;
  late AnimationController _typingAnimController;

  @override
  void initState() {
    super.initState();

    _typingAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    Future.delayed(const Duration(milliseconds: 300), () {
      _addBotMessage(
        'Merhaba! 👋 Ben USTASINDAN yapay zeka arıza asistanıyım.\n\n'
            'Aracınızda yaşadığınız sorunu yazın. Size olası nedenleri, yapılabilecek kontrolleri ve tahmini maliyeti söyleyeyim.\n\n'
            'Örnek: “Silecekler çalışmıyor”, “Motor arıza lambası yanıyor”, “Araç marş basmıyor”.',
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _typingAnimController.dispose();
    super.dispose();
  }

  void _addBotMessage(String text) {
    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: false));
    });
    _scrollToBottom();
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();
    _addUserMessage(text);

    setState(() => _isTyping = true);
    _scrollToBottom();

    await Future.delayed(const Duration(seconds: 1));

    setState(() => _isTyping = false);

    final response = _generateResponse(text);
    _addBotMessage(response);
  }

  String _generateResponse(String input) {
    final lower = input.toLowerCase();

    bool hasAny(List<String> words) {
      return words.any((word) => lower.contains(word));
    }

    if (hasAny(['silecek', 'cam sil', 'yağmurda silmiyor', 'sileceğim çalışmıyor', 'silecekler çalışmıyor'])) {
      return '🌧️ Silecek Sistemi Analizi\n\n'
          'Sileceklerin çalışmaması genelde şu nedenlerden kaynaklanır:\n\n'
          '1. Silecek motoru arızası\n'
          '2. Sigorta atması\n'
          '3. Silecek kolu veya röle problemi\n'
          '4. Silecek mekanizmasının sıkışması\n'
          '5. Silecek lastiklerinin eskimesi\n\n'
          '✅ İlk kontrol:\n'
          '• Silecek çalışırken motor sesi geliyor mu?\n'
          '• Cam suyu geliyor mu?\n'
          '• Sigorta kutusunda silecek sigortası sağlam mı?\n\n'
          '⚠️ Yağmurlu havada kullanmanız güvenli değildir.\n\n'
          '💰 Tahmini maliyet: 300 - 2.500 TL';
    }

    if (hasAny(['ikaz', 'uyarı lambası', 'lamba yanıyor', 'arıza lambası', 'check engine', 'motor ışığı', 'motor lambası'])) {
      return '⚠️ Uyarı Lambası Analizi\n\n'
          'Gösterge panelinde yanan lambanın rengi çok önemlidir:\n\n'
          '🔴 Kırmızı lamba: Aracı durdurun. Devam etmek motora zarar verebilir.\n'
          '🟡 Sarı lamba: Araç çalışabilir ama kısa sürede kontrol edilmelidir.\n\n'
          'Olası nedenler:\n'
          '• Motor sensörü arızası\n'
          '• Yağ basıncı problemi\n'
          '• Hararet problemi\n'
          '• Lastik basıncı düşüklüğü\n'
          '• Akü veya şarj sistemi sorunu\n\n'
          '✅ Öneri:\n'
          'Lambanın fotoğrafını çekip ustaya göstermeniz veya arıza tespit cihazına bağlatmanız gerekir.\n\n'
          '💰 Arıza tespit maliyeti: 300 - 800 TL';
    }

    if (hasAny(['lastik', 'basınç', 'tpms', 'hava düşük', 'lastik uyarısı', 'teker'])) {
      return '🛞 Lastik Basıncı / TPMS Analizi\n\n'
          'Lastik uyarısı genellikle basınç düşüklüğünden kaynaklanır.\n\n'
          'Yapmanız gerekenler:\n'
          '1. Benzinlikte lastik hava basınçlarını kontrol edin.\n'
          '2. Kapı içindeki etikette yazan PSI değerine göre ayarlayın.\n'
          '3. Basınç doğruysa ama uyarı sönmüyorsa TPMS sensörü arızalı olabilir.\n\n'
          '⚠️ Düşük lastik basıncı yol tutuşunu azaltır ve yakıt tüketimini artırır.\n\n'
          '💰 Tahmini maliyet: Ücretsiz hava basımı - 1.500 TL sensör değişimi';
    }

    if (hasAny(['akü', 'aku', 'marş basmıyor', 'çalışmıyor', 'start almıyor', 'tık tık', 'farlar zayıf', 'araç çalışmıyor'])) {
      return '🔋 Akü / Marş Sistemi Analizi\n\n'
          'Bu belirti genelde akü veya marş sistemiyle ilgilidir.\n\n'
          'Olası nedenler:\n'
          '1. Akü bitmiş veya zayıflamış olabilir.\n'
          '2. Akü kutup başları gevşek veya oksitli olabilir.\n'
          '3. Marş motoru arızalı olabilir.\n'
          '4. Alternatör aküyü şarj etmiyor olabilir.\n\n'
          '✅ Kontrol:\n'
          '• Farlar zayıf yanıyorsa akü ihtimali yüksektir.\n'
          '• Marşa basınca “tık tık” sesi geliyorsa akü zayıf olabilir.\n'
          '• Takviye ile çalışıyorsa akü kontrol edilmelidir.\n\n'
          '💰 Tahmini maliyet: 500 - 4.500 TL';
    }

    if (hasAny(['motor sesi', 'motordan ses', 'ses geliyor', 'gürültü', 'tıkırtı', 'vuruntu', 'cızırtı', 'motor çok sesli'])) {
      return '🔊 Motor Sesi Analizi\n\n'
          'Motordan gelen ses farklı parçalardan kaynaklanabilir:\n\n'
          '• Tıkırtı sesi: Supap, zincir veya yağlama problemi\n'
          '• Cızırtı sesi: Kayış veya kasnak sorunu\n'
          '• Vuruntu sesi: Motor içi ciddi problem olabilir\n'
          '• Egzoz gibi ses: Egzoz kaçağı olabilir\n\n'
          '✅ Kontrol:\n'
          '• Ses soğukken mi sıcakken mi geliyor?\n'
          '• Gaza basınca ses artıyor mu?\n'
          '• Yağ seviyesi normal mi?\n\n'
          '⚠️ Vuruntu sesi varsa aracı zorlamayın.\n\n'
          '💰 Tahmini maliyet: 500 - 10.000 TL+';
    }

    if (hasAny(['fren', 'balata', 'disk', 'gıcırtı', 'fren tutmuyor', 'abs'])) {
      return '🛑 Fren Sistemi Analizi\n\n'
          'Fren sorunu güvenlik açısından çok önemlidir.\n\n'
          'Olası nedenler:\n'
          '• Balata aşınması\n'
          '• Fren diski eğilmesi\n'
          '• Fren hidroliği azalması\n'
          '• ABS sensörü arızası\n\n'
          '✅ Kontrol:\n'
          '• Fren yapınca ses geliyorsa balata kontrol edilmeli.\n'
          '• Pedal yumuşaksa hidrolik seviyesi kontrol edilmeli.\n'
          '• Direksiyon titriyorsa disk problemi olabilir.\n\n'
          '💰 Tahmini maliyet: 800 - 4.000 TL';
    }

    if (hasAny(['yağ', 'yağ lambası', 'motor yağı', 'yağ eksiltiyor', 'yağ kaçağı'])) {
      return '🛢️ Motor Yağı Analizi\n\n'
          'Motor yağı aracın en kritik bakım noktalarından biridir.\n\n'
          'Olası durumlar:\n'
          '• Yağ seviyesi düşük olabilir.\n'
          '• Yağ filtresi tıkanmış olabilir.\n'
          '• Motorda yağ kaçağı olabilir.\n'
          '• Yağ pompası basınç üretmiyor olabilir.\n\n'
          '🔴 Yağ lambası kırmızı yanıyorsa aracı hemen durdurun.\n\n'
          '✅ Öneri:\n'
          'Yağ çubuğundan yağ seviyesini kontrol edin. Eksikse uygun yağ ekleyin ama kaçağın sebebini de kontrol ettirin.\n\n'
          '💰 Tahmini maliyet: 700 - 2.000 TL';
    }

    if (hasAny(['hararet', 'ısındı', 'su kaynattı', 'fan çalışmıyor', 'radyatör', 'motor ısınıyor'])) {
      return '🌡️ Hararet / Soğutma Sistemi Analizi\n\n'
          'Hararet ciddi motor hasarına yol açabilir.\n\n'
          'Olası nedenler:\n'
          '1. Soğutma suyu eksikliği\n'
          '2. Radyatör kaçağı\n'
          '3. Fan motoru arızası\n'
          '4. Termostat arızası\n'
          '5. Devirdaim pompası sorunu\n\n'
          '🚨 Hararet yükseldiyse aracı kenara çekip stop edin.\n'
          '⚠️ Motor sıcakken radyatör kapağını açmayın.\n\n'
          '💰 Tahmini maliyet: 500 - 6.000 TL';
    }

    if (hasAny(['klima', 'soğutmuyor', 'ısıtmıyor', 'üflemiyor', 'koku geliyor'])) {
      return '❄️ Klima Sistemi Analizi\n\n'
          'Klima sorunu şu sebeplerden olabilir:\n\n'
          '• Klima gazı eksilmiş olabilir.\n'
          '• Polen filtresi tıkalı olabilir.\n'
          '• Klima kompresörü arızalı olabilir.\n'
          '• Fan motoru çalışmıyor olabilir.\n\n'
          '✅ Kontrol:\n'
          '• Hava geliyor ama soğutmuyorsa gaz veya kompresör olabilir.\n'
          '• Hiç hava gelmiyorsa fan sistemi kontrol edilmeli.\n\n'
          '💰 Tahmini maliyet: 700 - 7.000 TL';
    }

    if (hasAny(['vites', 'şanzıman', 'geçmiyor', 'otomatik vites', 'debriyaj'])) {
      return '⚙️ Vites / Şanzıman Analizi\n\n'
          'Vites geçiş problemi mekanik veya hidrolik kaynaklı olabilir.\n\n'
          'Olası nedenler:\n'
          '• Debriyaj baskı balata aşınması\n'
          '• Şanzıman yağı eksikliği\n'
          '• Vites halatı veya mekanizması sorunu\n'
          '• Otomatik şanzıman beyni veya yağ problemi\n\n'
          '⚠️ Vites geçişlerinde vuruntu varsa aracı zorlamayın.\n\n'
          '💰 Tahmini maliyet: 1.500 - 25.000 TL';
    }

    if (hasAny(['titreme', 'sarsıntı', 'direksiyon titriyor', 'araç sallanıyor'])) {
      return '🚗 Titreme / Sarsıntı Analizi\n\n'
          'Araçta titreme farklı sebeplerden olabilir:\n\n'
          '• Lastik balans ayarı bozuk olabilir.\n'
          '• Rot ayarı gerekebilir.\n'
          '• Motor kulakları yıpranmış olabilir.\n'
          '• Fren disklerinde eğilme olabilir.\n\n'
          '✅ Kontrol:\n'
          '• Hızlanınca titriyorsa lastik/balans olabilir.\n'
          '• Fren yapınca titriyorsa disk problemi olabilir.\n'
          '• Rölantide titriyorsa motor kulağı veya ateşleme sistemi olabilir.\n\n'
          '💰 Tahmini maliyet: 500 - 5.000 TL';
    }

    if (hasAny(['çekiş düşüklüğü', 'çekmiyor', 'performans düştü', 'gaz yemiyor', 'boğuluyor'])) {
      return '🚙 Çekiş Düşüklüğü Analizi\n\n'
          'Araç çekişten düştüyse şu parçalar kontrol edilmeli:\n\n'
          '• Hava filtresi\n'
          '• Yakıt filtresi\n'
          '• Buji / bobin\n'
          '• Turbo sistemi\n'
          '• Enjektörler\n\n'
          '✅ Kontrol:\n'
          '• Gaza basınca boğuluyorsa yakıt veya ateşleme sistemi olabilir.\n'
          '• Siyah duman varsa yakıt/hava karışımı bozuk olabilir.\n\n'
          '💰 Tahmini maliyet: 500 - 12.000 TL';
    }

    if (hasAny(['far', 'aydınlatma', 'ampul', 'sinyal', 'stop lambası'])) {
      return '💡 Aydınlatma Sistemi Analizi\n\n'
          'Far veya sinyal çalışmıyorsa olası nedenler:\n\n'
          '• Ampul patlamış olabilir.\n'
          '• Sigorta atmış olabilir.\n'
          '• Far rölesi arızalı olabilir.\n'
          '• Soket veya kablo bağlantısı kopmuş olabilir.\n\n'
          '✅ Kontrol:\n'
          '• Tek taraf çalışmıyorsa ampul ihtimali yüksektir.\n'
          '• Hiçbiri çalışmıyorsa sigorta/röle kontrol edilmeli.\n\n'
          '💰 Tahmini maliyet: 150 - 2.000 TL';
    }

    if (hasAny(['duman', 'egzoz dumanı', 'siyah duman', 'beyaz duman', 'mavi duman'])) {
      return '💨 Egzoz Dumanı Analizi\n\n'
          'Egzozdan çıkan dumanın rengi arızayı anlamada önemlidir:\n\n'
          '• Siyah duman: Yakıt/hava karışımı bozuk olabilir.\n'
          '• Beyaz duman: Soğutma suyu yanma odasına karışıyor olabilir.\n'
          '• Mavi duman: Motor yağ yakıyor olabilir.\n\n'
          '⚠️ Sürekli duman varsa motor kontrolü geciktirilmemeli.\n\n'
          '💰 Tahmini maliyet: 500 - 15.000 TL+';
    }

    if (hasAny(['yakıt çok yakıyor', 'fazla yakıyor', 'benzin çok gidiyor', 'mazot çok gidiyor', 'yakıt tüketimi'])) {
      return '⛽ Yakıt Tüketimi Analizi\n\n'
          'Aracın fazla yakıt yakmasının olası nedenleri:\n\n'
          '• Hava filtresi kirli olabilir.\n'
          '• Lastik basınçları düşük olabilir.\n'
          '• Buji veya bobin zayıflamış olabilir.\n'
          '• Enjektörler kirli olabilir.\n'
          '• Oksijen sensörü arızalı olabilir.\n\n'
          '✅ İlk kontrol:\n'
          'Lastik basıncı, hava filtresi ve buji durumu kontrol edilmeli.\n\n'
          '💰 Tahmini maliyet: 300 - 5.000 TL';
    }

    return '🤔 Sorununuzu daha net anlayabilmem için biraz daha detay verir misiniz?\n\n'
        'Örnek olarak şöyle yazabilirsiniz:\n'
        '• Arabamın silecekleri çalışmıyor\n'
        '• Motor arıza lambası yanıyor\n'
        '• Motordan tıkırtı sesi geliyor\n'
        '• Lastik basınç uyarısı veriyor\n'
        '• Araç marş basmıyor\n'
        '• Fren yapınca ses geliyor\n'
        '• Araç hararet yapıyor\n\n'
        'Bu bilgilerle size daha net arıza nedeni ve çözüm önerebilirim. 🔍';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            size: 20,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2F80ED), Color(0xFF56CCF2)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.psychology_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YZ Arıza Asistanı',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                  ),
                ),
                Text(
                  'Çevrimiçi',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF27AE60),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildQuickSuggestions(),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildQuickSuggestions() {
    final suggestions = [
      '🔊 Motordan ses geliyor',
      '🛑 Fren sorunu',
      '🔋 Araç çalışmıyor',
      '🌧️ Silecekler çalışmıyor',
      '⚠️ Uyarı lambası yanıyor',
      '🛞 Lastik basınç uyarısı',
      '🌡️ Araç hararet yapıyor',
      '❄️ Klima soğutmuyor',
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: suggestions.map((s) {
            return GestureDetector(
              onTap: () {
                final cleanText = s.substring(2).trim();
                _controller.text = cleanText;
                _sendMessage();
              },
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F6FF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF2F80ED).withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  s,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF2F80ED),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(_ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
        message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isUser) ...[
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2F80ED), Color(0xFF56CCF2)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.psychology_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: message.isUser ? const Color(0xFF2F80ED) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(message.isUser ? 18 : 4),
                  bottomRight: Radius.circular(message.isUser ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: message.isUser
                      ? Colors.white
                      : Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (message.isUser) ...[
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2F80ED).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.person_rounded,
                size: 16,
                color: Color(0xFF2F80ED),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2F80ED), Color(0xFF56CCF2)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.psychology_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _typingAnimController,
                  builder: (_, _) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2F80ED).withValues(
                          alpha: 0.3 +
                              (_typingAnimController.value *
                                  0.7 *
                                  (i == 1 ? 1.0 : 0.6)),
                        ),
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              _addBotMessage(
                '📸 Fotoğraf analiz özelliği yakında aktif edilecek. Şimdilik arıza belirtisini yazarak analiz alabilirsiniz.',
              );
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.camera_alt_rounded,
                color: Color(0xFF2F80ED),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE8E8F0)),
              ),
              child: TextField(
                controller: _controller,
                maxLines: null,
                onSubmitted: (_) => _sendMessage(),
                decoration: const InputDecoration(
                  hintText: 'Aracınızın sorununu yazın...',
                  hintStyle: TextStyle(
                    color: Color(0xFFB0B0C8),
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2F80ED), Color(0xFF1266D6)],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2F80ED).withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;

  _ChatMessage({
    required this.text,
    required this.isUser,
  });
}