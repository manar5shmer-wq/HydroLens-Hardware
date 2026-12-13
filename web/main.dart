import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_web_bluetooth/flutter_web_bluetooth.dart';

void main() {
  runApp(const HydroLensApp());
}

class HydroLensApp extends StatefulWidget {
  const HydroLensApp({super.key});

  @override
  State<HydroLensApp> createState() => _HydroLensAppState();
}

class _HydroLensAppState extends State<HydroLensApp> {
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() => isDarkMode = !isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HydroLens - Smart Eyewear Platform',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        fontFamily: 'Roboto',
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        cardColor: Colors.white,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        fontFamily: 'Roboto',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        cardColor: const Color(0xFF1E293B),
        useMaterial3: true,
      ),
      home: LandingScreen(
        isDarkMode: isDarkMode,
        onToggleTheme: toggleTheme,
      ),
    );
  }
}

class LandingScreen extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const LandingScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = Theme.of(context).cardColor;
    final primaryColor = const Color(0xFF5B61F4);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 1,
        title: Row(
          children: [
            buildBrandLogo(size: 38, fontSize: 20),
            const SizedBox(width: 10),
            const Text('HydroLens', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.wb_sunny : Icons.nightlight_round, color: Colors.amber),
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(isDarkMode: isDarkMode, onToggleTheme: onToggleTheme),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              ),
              icon: const Icon(Icons.dashboard, color: Colors.white, size: 16),
              label: const Text('لوحة التحكم', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [const Color(0xFF1E1B4B), const Color(0xFF0F172A)]
                      : [const Color(0xFFEEF2FF), const Color(0xFFF8FAFC)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  buildBrandLogo(size: 90, fontSize: 45),
                  const SizedBox(height: 24),
                  const Text('النظارة الذكية لحماية صحة العين', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 650),
                    child: const Text(
                      'منظومة تقنية متكاملة لتشخيص وحماية صحة البصر، تجمع بين وحدات استشعار متطورة (ESP32) لمنع جفاف العين ومراقبة الإضاءة المحيطة، مدعومة بمنصة ويب تفاعلية ومساعد ذكي لتحليل البيانات بشكل لحظي.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.6),
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LoginScreen(isDarkMode: isDarkMode, onToggleTheme: onToggleTheme),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.login, color: Colors.white),
                    label: const Text('الدخول للنظام وربط النظارة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              color: isDarkMode ? const Color(0xFF090D16) : const Color(0xFFE2E8F0),
              width: double.infinity,
              child: const Center(
                child: Text('حقوق الطبع محفوظة ©️ 2026 | مشروع تخرج HydroLens الذكي', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const LoginScreen({super.key, required this.isDarkMode, required this.onToggleTheme});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'user@hydrolens.com');
  final _passwordController = TextEditingController(text: '123456');
  final _glassesIdController = TextEditingController(text: 'GL-SYS-9021');

  void _handleAuthAction() {
    if (_formKey.currentState!.validate()) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HydroLensMainController(
            userEmail: _emailController.text.trim(),
            glassesId: _glassesIdController.text.trim(),
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = Theme.of(context).cardColor;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(24)),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buildBrandLogo(size: 70, fontSize: 36),
                  const SizedBox(height: 16),
                  const Text('منصة HydroLens الذكية', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _glassesIdController,
                    decoration: InputDecoration(labelText: 'معرف النظارة (Glasses ID)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _handleAuthAction,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5B61F4), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text('دخول لوحة التحكم', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget buildBrandLogo({required double size, required double fontSize}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * 0.28),
      gradient: const LinearGradient(colors: [Color(0xFF8B88E8), Color(0xFF63C5D6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
    ),
    child: Center(child: Text('H', style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w900, color: Colors.white))),
  );
}

class SensorRecord {
  final DateTime time;
  final int blinks;
  final int light;

  SensorRecord({required this.time, required this.blinks, required this.light});
}

class HydroLensMainController extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final String userEmail;
  final String glassesId;

  const HydroLensMainController({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.userEmail,
    required this.glassesId,
  });

  @override
  State<HydroLensMainController> createState() => _HydroLensMainControllerState();
}

class _HydroLensMainControllerState extends State<HydroLensMainController> {
  static const String serviceUuid = '4fafc201-1fb5-459e-8fcc-c5c9c331914b';
  static const String notifyCharUuid = 'beb5483e-36e1-4688-b7f5-ea07361b26a8';
  static const String writeCharUuid = 'cba1d466-344c-4be3-ab3f-189f80dd7518';

  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _writeCharacteristic;
  StreamSubscription<ByteData>? _notifySub;

  int? blinkRateCount;
  int? lightLux;
  bool isBluetoothConnected = false;
  DateTime? lastUpdate;

  bool isAwaitingSprayAck = false;
  bool isSprayCooldown = false;
  String sprayBtnLabel = 'إصدار أمر ترطيب للنظارة 💧';

  List<SensorRecord> sensorHistory = [];
  List<dynamic> notifications = [];

  Future<void> _connectToGlassesBLE() async {
    try {
      final isSupported = await FlutterWebBluetooth.instance.isBluetoothApiSupported;
      if (!isSupported) {
        _showSnackBar('المتصفح لا يدعم Web Bluetooth. استخدم Google Chrome.');
        return;
      }

      final requestOptions = RequestOptionsBuilder([
        RequestFilterBuilder(services: [serviceUuid]),
      ]);

      final device = await FlutterWebBluetooth.instance.requestDevice(requestOptions);
      await device.connect();

      final services = await device.discoverServices();
      final targetService = services.firstWhere((s) => s.uuid.toLowerCase() == serviceUuid);
      final characteristics = await targetService.getCharacteristics();

      final notifyChar = characteristics.firstWhere((c) => c.uuid.toLowerCase() == notifyCharUuid);
      _writeCharacteristic = characteristics.firstWhere((c) => c.uuid.toLowerCase() == writeCharUuid);

      await notifyChar.startNotifications();
      _notifySub = notifyChar.value.listen((byteData) {
        final jsonStr = utf8.decode(byteData.buffer.asUint8List());
        _handleIncomingBLEData(jsonStr);
      });

      setState(() {
        _connectedDevice = device;
        isBluetoothConnected = true;
      });
      _showSnackBar('تم ربط النظارة (${device.name ?? widget.glassesId}) بنجاح! 🟢');
    } catch (e) {
      _showSnackBar('فشل الاتصال بالبلوتوث: تأكد من تشغيل النظارة والبلوتوث.');
    }
  }

  void _handleIncomingBLEData(String jsonStr) {
    try {
      final data = jsonDecode(jsonStr);
      final int blinks = data['blinks'] ?? 0;
      final int lux = data['lux'] ?? 0;
      final int spray = data['spray'] ?? 0;

      setState(() {
        blinkRateCount = blinks;
        lightLux = lux;
        lastUpdate = DateTime.now();
        sensorHistory.insert(0, SensorRecord(time: DateTime.now(), blinks: blinks, light: lux));
        if (spray == 1) {
          notifications.insert(0, {
            'title': 'ترطيب تلقائي نشط',
            'desc': 'تم تشغيل الرذاذ لحماية العين (البربشات: $blinks).',
            'time': '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
          });
        }
      });
    } catch (_) {}
  }

  Future<void> _triggerManualSpray() async {
    if (!isBluetoothConnected || _writeCharacteristic == null) {
      _showSnackBar('يرجى ربط النظارة عبر البلوتوث أولاً!');
      return;
    }
    if (isSprayCooldown || isAwaitingSprayAck) return;

    setState(() {
      isAwaitingSprayAck = true;
      sprayBtnLabel = 'جاري إرسال أمر الرش... 🔄';
    });

    try {
      await _writeCharacteristic!.writeValueWithoutResponse(Uint8List.fromList(utf8.encode('SPRAY')));
      setState(() {
        isAwaitingSprayAck = false;
        isSprayCooldown = true;
        sprayBtnLabel = 'تم تشغيل الرذاذ في النظارة 💧';
      });
      _showSnackBar('تم إرسال أمر الرش للنظارة بنجاح 💧');

      Timer(const Duration(seconds: 10), () {
        if (mounted) {
          setState(() {
            isSprayCooldown = false;
            sprayBtnLabel = 'إصدار أمر ترطيب للنظارة 💧';
          });
        }
      });
    } catch (e) {
      setState(() {
        isAwaitingSprayAck = false;
        sprayBtnLabel = 'إصدار أمر ترطيب للنظارة 💧';
      });
      _showSnackBar('تعذر إرسال الأمر للنظارة.');
    }
  }

  void _showSnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 3)));
  }

  @override
  void dispose() {
    _notifySub?.cancel();
    _connectedDevice?.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = Theme.of(context).cardColor;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            buildBrandLogo(size: 32, fontSize: 18),
            const SizedBox(width: 10),
            const Text('HydroLens', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isBluetoothConnected ? Colors.teal.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isBluetoothConnected ? '${widget.glassesId} 🟢' : 'غير متصل 🔴',
                style: TextStyle(fontSize: 10, color: isBluetoothConnected ? Colors.teal : Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.wb_sunny : Icons.nightlight_round, color: Colors.amber),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: isBluetoothConnected ? null : _connectToGlassesBLE,
              style: ElevatedButton.styleFrom(
                backgroundColor: isBluetoothConnected ? Colors.teal : const Color(0xFF5B61F4),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.bluetooth_searching, color: Colors.white),
              label: Text(
                isBluetoothConnected ? 'النظارة متصلة بالبلوتوث (${widget.glassesId})' : 'ربط النظارة عبر البلوتوث (ESP32-C3)',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildOverviewCard(
                    cardBg,
                    'معدل البربشة (كل 5 ث)',
                    blinkRateCount != null ? '$blinkRateCount بربشة' : 'بانتظار النظارة...',
                    blinkRateCount == null ? 'غير متصل' : (blinkRateCount! < 10 ? 'جفاف (ترطيب نشط)' : 'معدل طبيعي'),
                    Icons.remove_red_eye,
                    Colors.teal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildOverviewCard(
                    cardBg,
                    'الإضاءة المحيطة (LDR)',
                    lightLux != null ? '$lightLux Lux' : 'بانتظار النظارة...',
                    lightLux == null ? 'غير متصل' : (lightLux! < 150 ? 'إضاءة منخفضة' : 'إضاءة مناسبة'),
                    Icons.light_mode,
                    Colors.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('التحكم المباشر بالرذاذ 💧', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: (isSprayCooldown || isAwaitingSprayAck) ? null : _triggerManualSpray,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5B61F4),
                      minimumSize: const Size(double.infinity, 45),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.water, color: Colors.white, size: 16),
                    label: Text(sprayBtnLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(Color cardBg, String title, String val, String sub, IconData icon, Color col) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: col, size: 18),
              Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Text(val, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(sub, style: TextStyle(fontSize: 9, color: col, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
