import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:ui';

void main() {
  runApp(const WeatherArchitectApp());
}

class WeatherArchitectApp extends StatelessWidget {
  const WeatherArchitectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF00E5FF), // Electric Blue
      ),
      home: const WeatherDashboard(),
    );
  }
}

class WeatherDashboard extends StatefulWidget {
  const WeatherDashboard({super.key});

  @override
  State<WeatherDashboard> createState() => _WeatherDashboardState();
}

class _WeatherDashboardState extends State<WeatherDashboard> {
  final TextEditingController _cityController = TextEditingController();
  String _city = "Manila";
  String _temp = "--";
  String _desc = "Enter a city to begin";
  String _aiAdvice = "Waiting for data...";
  bool _isLoading = false;

  // Replace with your local IP if testing on a physical device
  final String _baseUrl = "http://127.0.0.1:8000";

  Future<void> fetchWeather() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/ai-weather?city=${_cityController.text}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _city = data['city'];
          _temp = "${data['weather']['temperature']}°C";
          _desc = data['weather']['description'].toString().toUpperCase();
          _aiAdvice = data['ai_recommendation'];
        });
      }
    } catch (e) {
      setState(() => _aiAdvice = "Connection error: Ensure FastAPI is running.");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21), // Deep Space Navy
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0E21), Color(0xFF002B36)], // Navy to Teal depth
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                _buildHeader(),
                const SizedBox(height: 30),
                _buildSearchInput(),
                const SizedBox(height: 40),
                _isLoading 
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)))
                  : _buildWeatherGlassCard(),
                const SizedBox(height: 24),
                _buildAIInsightSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "WEATHER",
          style: TextStyle(
            color: const Color(0xFFFFD700).withOpacity(0.8), // Gold Accent
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          "ARCHITECT",
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: _cityController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Search City...",
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF00E5FF)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
        onSubmitted: (_) => fetchWeather(),
      ),
    );
  }

  Widget _buildWeatherGlassCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_city, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w300)),
                  const SizedBox(height: 10),
                  Text(_temp, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF00E5FF))),
                  Text(_desc, style: TextStyle(color: Colors.white.withOpacity(0.6), letterSpacing: 1.5)),
                ],
              ),
              const Icon(Icons.cloud_queue, size: 80, color: Colors.white24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAIInsightSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFFFFD700), size: 18),
            SizedBox(width: 8),
            Text("AI INSIGHT", style: TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          _aiAdvice,
          style: const TextStyle(
            fontSize: 16,
            height: 1.6,
            color: Colors.white,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}