import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

// ============================================================
//  نموذج الجهاز
// ============================================================
class Device {
  final String name;
  final String ip;
  final bool isOnline;
  final bool isHost;

  Device({
    required this.name,
    required this.ip,
    this.isOnline = true,
    this.isHost = false,
  });
}

// ============================================================
//  خدمة الشبكة
// ============================================================
class NetworkService extends ChangeNotifier {
  String _deviceName = '';
  String _localIp = '';
  String _roomCode = '';
  bool _isHost = false;

  String get deviceName => _deviceName;
  String get localIp => _localIp;
  String get roomCode => _roomCode;
  bool get isHost => _isHost;

  NetworkService() {
    _initNetworkInfo();
  }

  Future<void> _initNetworkInfo() async {
    await _getDeviceName();
    await _getLocalIp();
  }

  Future<void> _getDeviceName() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        _deviceName = androidInfo.model;
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        _deviceName = iosInfo.model;
      } else {
        _deviceName = 'Unknown Device';
      }
      notifyListeners();
    } catch (e) {
      _deviceName = 'Unknown Device';
    }
  }

  Future<void> _getLocalIp() async {
    try {
      final info = NetworkInfo();
      String? ip = await info.getWifiIP();
      _localIp = ip ?? '0.0.0.0';
      notifyListeners();
    } catch (e) {
      _localIp = '0.0.0.0';
    }
  }

  void setRoomCode(String code) {
    _roomCode = code;
    notifyListeners();
  }

  void setHost(bool host) {
    _isHost = host;
    notifyListeners();
  }

  String generateRoomCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    String code = '';
    for (int i = 0; i < 6; i++) {
      code += chars[DateTime.now().millisecondsSinceEpoch % chars.length];
    }
    return code;
  }

  // محاكاة بدء الخادم
  void startHost() {
    setHost(true);
    _roomCode = generateRoomCode();
    notifyListeners();
  }
}

// ============================================================
//  خدمة اكتشاف الأجهزة (محاكاة)
// ============================================================
class DiscoveryService extends ChangeNotifier {
  List<Device> _devices = [];
  Timer? _scanTimer;

  List<Device> get devices => _devices;

  DiscoveryService() {
    _startAutoScan();
  }

  void _startAutoScan() {
    _scanTimer = Timer.periodic(Duration(seconds: 5), (timer) {
      scanDevices();
    });
  }

  void scanDevices() {
    _devices = [
      Device(name: 'كمبيوتر أحمد (خادم)', ip: '192.168.1.101', isOnline: true, isHost: true),
      Device(name: 'لاب توب سارة', ip: '192.168.1.102', isOnline: true),
      Device(name: 'كمبيوتر خالد', ip: '192.168.1.103', isOnline: true),
      Device(name: 'لاب توب نورة', ip: '192.168.1.104', isOnline: false),
    ];
    notifyListeners();
  }

  void addDevice(String name, String ip) {
    _devices.add(Device(name: name, ip: ip, isOnline: true));
    notifyListeners();
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    super.dispose();
  }
}

// ============================================================
//  بطاقة الجهاز
// ============================================================
class DeviceCard extends StatelessWidget {
  final Device device;

  const DeviceCard({Key? key, required this.device}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: device.isHost ? Colors.grey[400]! : Colors.grey[300]!,
          width: device.isHost ? 2 : 1,
        ),
      ),
      color: device.isOnline ? Colors.grey[900] : Colors.grey[800],
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: device.isHost ? Colors.grey[600] : Colors.grey[800],
          child: Icon(
            device.isHost ? Icons.star : Icons.computer,
            color: Colors.white,
            size: 22,
          ),
        ),
        title: Text(
          device.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          device.ip,
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 12,
          ),
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: device.isOnline ? Colors.grey[700] : Colors.grey[600],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            device.isOnline ? (device.isHost ? '🌟 خادم' : '🟢 متصل') : '🔴 غير متصل',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        onTap: device.isOnline
            ? () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('🔗 جاري الاتصال بـ ${device.name}...'),
                    backgroundColor: Colors.grey[800],
                  ),
                );
                // محاكاة الاتصال
                Future.delayed(Duration(seconds: 2), () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: Colors.grey[900],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: Colors.grey[600]!),
                      ),
                      title: Text(
                        '✅ تم الاتصال!',
                        style: TextStyle(color: Colors.white),
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: Colors.grey[400], size: 50),
                          SizedBox(height: 10),
                          Text(
                            'أنت الآن متصل بـ ${device.name}',
                            style: TextStyle(color: Colors.grey[300]),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'يمكنك بدء اللعب في ماينكرافت',
                            style: TextStyle(color: Colors.grey[500], fontSize: 13),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(
                            'حسناً',
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                        ),
                      ],
                    ),
                  );
                });
              }
            : null,
      ),
    );
  }
}

// ============================================================
//  شاشة إنشاء غرفة
// ============================================================
class CreateRoomScreen extends StatefulWidget {
  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  String _roomName = '';
  String _roomCode = '';

  @override
  void initState() {
    super.initState();
    final networkService = Provider.of<NetworkService>(context, listen: false);
    networkService.startHost();
    _roomCode = networkService.roomCode;
  }

  @override
  Widget build(BuildContext context) {
    final networkService = Provider.of<NetworkService>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          '🚀 إنشاء غرفة',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.grey[900],
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📝 تفاصيل الغرفة',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'أنشئ غرفة للعب مع أصدقائك',
                style: TextStyle(color: Colors.grey[500]),
              ),
              SizedBox(height: 30),

              // اسم الغرفة
              TextFormField(
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'اسم الغرفة',
                  labelStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: Icon(Icons.gamepad, color: Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey[700]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey[700]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey[500]!),
                  ),
                  filled: true,
                  fillColor: Colors.grey[900],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال اسم الغرفة';
                  }
                  return null;
                },
                onSaved: (value) => _roomName = value!,
              ),
              SizedBox(height: 20),

              // رمز الغرفة
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[700]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '🔑 رمز الغرفة',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      _roomCode,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 4,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'شارك هذا الرمز مع أصدقائك',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),

              // معلومات الجهاز
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[700]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.phone_android, color: Colors.grey[400]),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '📱 جهازك',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          networkService.deviceName,
                          style: TextStyle(color: Colors.white),
                        ),
                        Text(
                          'IP: ${networkService.localIp}',
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey[400], size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '⏳ في انتظار انضمام لاعبين...',
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              Spacer(),

              // زر بدء الغرفة
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      _startRoom(context, _roomName);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Text(
                      '🚀 بدء الغرفة',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey[600]!),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startRoom(BuildContext context, String roomName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.grey[600]!),
        ),
        title: Text('✅ تم إنشاء الغرفة!', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.grey[400], size: 64),
            SizedBox(height: 12),
            Text('الغرفة: $roomName', style: TextStyle(color: Colors.white)),
            Text(
              'في انتظار انضمام اللاعبين...',
              style: TextStyle(color: Colors.grey[500]),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '🎮 يمكنك الآن فتح ماينكرافت واللعب',
                style: TextStyle(color: Colors.grey[300]),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('رجوع', style: TextStyle(color: Colors.grey[400])),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  شاشة الانضمام للغرفة
// ============================================================
class JoinRoomScreen extends StatefulWidget {
  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  String _roomCode = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          '🔗 انضمام إلى غرفة',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.grey[900],
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📝 أدخل رمز الغرفة',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'اطلب رمز الغرفة من صاحبها',
                style: TextStyle(color: Colors.grey[500]),
              ),
              SizedBox(height: 30),

              TextFormField(
                style: TextStyle(color: Colors.white, fontSize: 20, letterSpacing: 2),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  labelText: 'رمز الغرفة',
                  labelStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: Icon(Icons.key, color: Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey[700]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey[700]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey[500]!),
                  ),
                  filled: true,
                  fillColor: Colors.grey[900],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال رمز الغرفة';
                  }
                  if (value.length != 6) {
                    return 'الرمز يجب أن يكون 6 أحرف';
                  }
                  return null;
                },
                onSaved: (value) => _roomCode = value!,
              ),
              SizedBox(height: 30),

              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[700]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey[400], size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '💡 الرمز مكون من 6 أحرف وأرقام',
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              Spacer(),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      _joinRoom(context, _roomCode);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Text(
                      '🔗 انضمام',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey[600]!),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _joinRoom(BuildContext context, String roomCode) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.grey[600]!),
        ),
        title: Text('⏳ جاري الانضمام...', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.grey[400]),
            SizedBox(height: 12),
            Text(
              'جاري الانضمام إلى الغرفة: $roomCode',
              style: TextStyle(color: Colors.grey[300]),
            ),
          ],
        ),
      ),
    );

    Future.delayed(Duration(seconds: 2), () {
      Navigator.pop(context);
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.grey[600]!),
          ),
          title: Text('✅ تم الانضمام!', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: Colors.grey[400], size: 50),
              SizedBox(height: 10),
              Text(
                'أنت الآن متصل بالغرفة',
                style: TextStyle(color: Colors.grey[300]),
              ),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '🎮 يمكنك الآن فتح ماينكرافت واللعب',
                  style: TextStyle(color: Colors.grey[300]),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('حسناً', style: TextStyle(color: Colors.grey[400])),
            ),
          ],
        ),
      );
    });
  }
}

// ============================================================
//  الشاشة الرئيسية
// ============================================================
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final networkService = Provider.of<NetworkService>(context);
    final discoveryService = Provider.of<DiscoveryService>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          '🎮 شبكة LAN وهمية',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.grey[900],
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline, color: Colors.grey[400]),
            onPressed: () {
              _showInfoDialog(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // === بطاقة الجهاز الحالي ===
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[700]!),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.grey[700],
                    child: Icon(Icons.phone_android, color: Colors.white),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '📱 جهازي',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          networkService.deviceName,
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                        Text(
                          networkService.localIp,
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.wifi, color: Colors.grey[400]),
                ],
              ),
            ),
            SizedBox(height: 16),

            // === الأجهزة المكتشفة ===
            Row(
              children: [
                Text(
                  '📡 الأجهزة المكتشفة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Spacer(),
                IconButton(
                  icon: Icon(Icons.refresh, color: Colors.grey[400]),
                  onPressed: () {
                    discoveryService.scanDevices();
                  },
                ),
              ],
            ),
            SizedBox(height: 8),

            Expanded(
              child: discoveryService.devices.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_off, size: 64, color: Colors.grey[600]),
                          SizedBox(height: 12),
                          Text(
                            '🔍 جاري البحث عن الأجهزة...',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'تأكد من أن الشبكة مفعلة',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: discoveryService.devices.length,
                      itemBuilder: (context, index) {
                        final device = discoveryService.devices[index];
                        return DeviceCard(device: device);
                      },
                    ),
            ),

            SizedBox(height: 16),

            // === أزرار الإجراءات (أسود وفضي) ===
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CreateRoomScreen(),
                        ),
                      );
                    },
                    icon: Icon(Icons.add, color: Colors.white),
                    label: Text(
                      'إنشاء غرفة',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey[600]!),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => JoinRoomScreen(),
                        ),
                      );
                    },
                    icon: Icon(Icons.login, color: Colors.white),
                    label: Text(
                      'انضمام',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[700],
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey[500]!),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[700]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.grey[500], size: 14),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '⚠️ تأكد من منح صلاحيات الشبكة للجهازين',
                      style: TextStyle(color: Colors.grey[500], fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.grey[600]!),
        ),
        title: Text('ℹ️ عن التطبيق', style: TextStyle(color: Colors.white)),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '🎮 شبكة LAN وهمية للعب ماينكرافت',
              style: TextStyle(color: Colors.grey[300]),
            ),
            SizedBox(height: 12),
            Text('🔹 إنشاء غرفة للعب مع الأصدقاء', style: TextStyle(color: Colors.grey[400])),
            Text('🔹 الانضمام إلى غرفة موجودة', style: TextStyle(color: Colors.grey[400])),
            Text('🔹 اكتشاف الأجهزة تلقائياً', style: TextStyle(color: Colors.grey[400])),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '⚠️ تأكد من منح صلاحيات الشبكة',
                style: TextStyle(color: Colors.grey[300], fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('حسناً', style: TextStyle(color: Colors.grey[400])),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  التشغيل الرئيسي
// ============================================================
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NetworkService()),
        ChangeNotifierProvider(create: (_) => DiscoveryService()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '🎮 شبكة LAN وهمية',
      debugShowCheckedMaterialGrid: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.grey[900],
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[900],
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white),
        ),
      ),
      home: HomeScreen(),
    );
  }
}