import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';

void main() {
  runApp(const OrchidApp());
}

class OrchidApp extends StatelessWidget {
  const OrchidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orchid AIoT',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        textTheme: GoogleFonts.outfitTextTheme(
          Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
        ),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String temperature = "--";
  String humidity = "--";
  String light = "--";
  String soil = "--";
  bool isPumpOn = false;
  bool isFanOn = false;
  bool isConnected = false;
  String? errorMessage;
  Timer? _timer;

  static const String apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8000',
  );

  @override
  void initState() {
    super.initState();
    fetchSensorData();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      fetchSensorData();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> toggleActuator(String actuator, bool currentState) async {
    final newState = !currentState;

    setState(() {
      if (actuator == 'pump') isPumpOn = newState;
      if (actuator == 'fan') isFanOn = newState;
    });

    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api/actuators/control'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'actuator': actuator,
          'state': newState,
          'mode': 'manual',
          'pwm': 255
        }),
      );

      if (response.statusCode != 200) {
        setState(() {
          if (actuator == 'pump') isPumpOn = currentState;
          if (actuator == 'fan') isFanOn = currentState;
        });
        _showError('Control failed: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        if (actuator == 'pump') isPumpOn = currentState;
        if (actuator == 'fan') isFanOn = currentState;
      });
      _showError('Connection error');
    }
  }

  Future<void> fetchSensorData() async {
    try {
      final response = await http.get(
        Uri.parse('$apiBaseUrl/api/sensors/latest'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final data = jsonResponse['data'];

        if (data != null && data is Map && data.isNotEmpty) {
          setState(() {
            temperature = data['temperature'] != null
                ? (data['temperature'] as num).toStringAsFixed(1)
                : "--";
            humidity = data['humidity'] != null
                ? (data['humidity'] as num).toStringAsFixed(1)
                : "--";
            light = data['light'] != null
                ? (data['light'] as num).toInt().toString()
                : "--";
            soil = data['soil_moisture'] != null
                ? (data['soil_moisture'] as num).toStringAsFixed(1)
                : "--";
            isConnected = true;
            errorMessage = null;
          });
        }
      } else {
        _setDisconnected('Server error: ${response.statusCode}');
      }
    } catch (e) {
      _setDisconnected('Cannot connect to server');
    }
  }

  void _setDisconnected(String message) {
    setState(() {
      isConnected = false;
      errorMessage = message;
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Orchid AIoT',
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.greenAccent,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              'Live Monitor',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isConnected ? Colors.green : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    CircleAvatar(
                      backgroundColor:
                          isConnected ? Colors.white12 : Colors.red.withOpacity(0.2),
                      child: Icon(
                        Icons.wifi_tethering,
                        color: isConnected ? Colors.greenAccent : Colors.redAccent,
                      ),
                    ),
                  ],
                ),
                if (errorMessage != null && !isConnected) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 40),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Current Temperature',
                            style: TextStyle(fontSize: 16, color: Colors.white70),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                temperature,
                                style: GoogleFonts.outfit(
                                  fontSize: 64,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(top: 10.0),
                                child: Text(
                                  '°C',
                                  style: TextStyle(fontSize: 24, color: Colors.greenAccent),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildSubMetric(Icons.water_drop, 'Humidity', '$humidity%'),
                              _buildSubMetric(Icons.wb_sunny, 'Light', '$light lx'),
                              _buildSubMetric(Icons.grass, 'Soil', '$soil%'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'Quick Control',
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildControlButton(
                        'Water Pump',
                        Icons.water,
                        Colors.blueAccent,
                        isPumpOn,
                        () => toggleActuator('pump', isPumpOn),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildControlButton(
                        'Mist Fan',
                        Icons.air,
                        Colors.cyan,
                        isFanOn,
                        () => toggleActuator('fan', isFanOn),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubMetric(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white54, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white54),
        ),
      ],
    );
  }

  Widget _buildControlButton(
    String title,
    IconData icon,
    Color color,
    bool isOn,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isOn ? color.withOpacity(0.2) : color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isOn ? color : color.withOpacity(0.1),
            width: isOn ? 2 : 1,
          ),
          boxShadow: isOn
              ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 15, spreadRadius: 1)]
              : [],
        ),
        child: Column(
          children: [
            Icon(icon, color: isOn ? color : Colors.white38, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isOn ? Colors.white : Colors.white54,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isOn ? "ON" : "OFF",
              style: TextStyle(
                fontSize: 10,
                color: isOn ? color : Colors.white38,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
