import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sfw_app/services/database.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ViewActivitiesPage extends StatefulWidget {
  const ViewActivitiesPage({super.key});

  @override
  State<ViewActivitiesPage> createState() => _ViewActivitiesPageState();
}

class _ViewActivitiesPageState extends State<ViewActivitiesPage> {
  final _storage = const FlutterSecureStorage();
  late Future<List<Map<String, dynamic>>> _activitiesFuture;

  @override
  void initState() {
    super.initState();
    _activitiesFuture = _loadActivities();
  }

  Future<List<Map<String, dynamic>>> _loadActivities() async {
    final String? userId = await _storage.read(key: 'id');
    if (userId == null) return [];
    return await DatabaseHelper.instance.getActivitiesForUser(userId);
  }

  // UPDATED REVERSE GEOCODING ENGINE: Captures Street, Ward, District, City, and Country
  Future<String> _getOSMLocation(double? lat, double? lon, String fallback) async {
    if (lat == null || lon == null || (lat == 0.0 && lon == 0.0)) {
      return fallback.isNotEmpty ? fallback : "No coordinates captured";
    }

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lon'
      );
      
      final response = await http.get(url, headers: {
        'User-Agent': 'SFW_Fieldwork_Attendance_App/1.0',
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final addressData = data['address'] as Map<String, dynamic>?;

        if (addressData != null) {
          // 1. Street / Road Mapping
          String street = addressData['road'] ?? addressData['suburb'] ?? ''; 

          // 2. Ward (Kata) Extraction Sequence
          String ward = addressData['neighbourhood'] ?? addressData['hamlet'] ?? addressData['village'] ?? ''; 
          if (ward.isNotEmpty && !ward.toLowerCase().contains('ward')) {
            ward = "$ward Ward";
          }

          // 3. District (Wilaya) Extraction Mappings
          String district = addressData['city_district'] ?? addressData['county'] ?? '';
          if (district.isNotEmpty && !district.toLowerCase().contains('district')) {
            district = "$district District";
          }

          // 4. City / Region Fallback Structures
          String city = addressData['city'] ?? addressData['town'] ?? addressData['state'] ?? addressData['region'] ?? '';
          
          // 5. Country Extraction
          String country = addressData['country'] ?? '';

          // Assemble elements into a clean hierarchical sequence
          List<String> components = [];
          if (street.isNotEmpty) components.add(street);
          if (ward.isNotEmpty) components.add(ward);
          if (district.isNotEmpty) components.add(district);
          if (city.isNotEmpty) components.add(city);
          if (country.isNotEmpty) components.add(country);

          if (components.isNotEmpty) {
            return components.join(', ');
          }
        }
      }
    } catch (e) {
      print("OSM Reverse Lookup Error: $e");
    }

    return fallback.isNotEmpty ? fallback : "Location data unavailable";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Activity History",
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _activitiesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text("No records found", style: TextStyle(color: Colors.white54)));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) => _buildGlassCard(snapshot.data![index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCard(Map<String, dynamic> item) {
    final String rawTimestamp = item['timestamp']?.toString() ?? '';
    final String formattedTime = rawTimestamp.isNotEmpty
        ? rawTimestamp.replaceFirst('T', ' ').substring(0, 16)
        : 'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ExpansionTile(
        iconColor: Colors.white,
        collapsedIconColor: Colors.white70,
        title: Text(item['title'] ?? 'No Title', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text("${item['username'] ?? 'User'} • $formattedTime", style: TextStyle(color: Colors.white.withOpacity(0.5))),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow("Username", item['username'] ?? 'N/A'),
                _buildDetailRow("Email", item['email'] ?? 'N/A'),
                const Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Divider(color: Colors.white24)),
                _buildDetailRow("Description", item['description'] ?? 'N/A'),
                
                // ASYNC OSM TRANSLATION LAYER
                FutureBuilder<String>(
                  future: _getOSMLocation(
                    item['latitude'] is num ? (item['latitude'] as num).toDouble() : null,
                    item['longitude'] is num ? (item['longitude'] as num).toDouble() : null,
                    item['resolved_address']?.toString() ?? '',
                  ),
                  builder: (context, snap) {
                    String loc = "Resolving location details...";
                    if (snap.connectionState == ConnectionState.done) {
                      loc = snap.data ?? 'Unknown Location';
                    }
                    return _buildDetailRow("Location", loc);
                  },
                ),
                
                _buildDetailRow("Timestamp", formattedTime),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label: ", style: TextStyle(color: Colors.white.withOpacity(0.7), fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
}