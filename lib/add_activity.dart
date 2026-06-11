import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sfw_app/services/database.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// SECURE PERSISTENT SESSION SERVICE LAYER
class SessionService {
  static const _storage = FlutterSecureStorage();

  static Future<String?> getUserId() async {
    return await _storage.read(key: 'id');
  }

  static Future<String?> getEmail() async {
    return await _storage.read(key: 'email');
  }

  static Future<String?> getUsername() async {
    return await _storage.read(key: 'username');
  }

  static Future<String?> getRole() async {
    return await _storage.read(key: 'role');
  }
}

class AddActivityPage extends StatefulWidget {
  const AddActivityPage({super.key});

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // GEOLOCATION ENGINE: Extracts Street, Ward, District, City, and Country
  Future<Map<String, dynamic>> _captureHiddenTelemetry() async {
    try {
      // 1. Capture spatial coordinate markers
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      String address = "Offline/Stored Locally";
      
      // 2. Query OpenStreetMap Nominatim API core
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${position.latitude}&lon=${position.longitude}'
      );
      
      final response = await http.get(url, headers: {
        'User-Agent': 'SFW_Fieldwork_App_Client/1.0',
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final addressData = data['address'] as Map<String, dynamic>?;

        if (addressData != null) {
          // Extract structural localized nodes
          String street = addressData['road'] ?? addressData['suburb'] ?? ''; 

          // Ward (Kata) formatting logic
          String ward = addressData['neighbourhood'] ?? addressData['hamlet'] ?? addressData['village'] ?? ''; 
          if (ward.isNotEmpty && !ward.toLowerCase().contains('ward')) {
            ward = "$ward Ward";
          }

          // District (Wilaya) formatting logic
          String district = addressData['city_district'] ?? addressData['county'] ?? '';
          if (district.isNotEmpty && !district.toLowerCase().contains('district')) {
            district = "$district District";
          }

          // City / Regional fallback mapping
          String city = addressData['city'] ?? addressData['town'] ?? addressData['state'] ?? addressData['region'] ?? '';
          
          // Sovereign Country indicator
          String country = addressData['country'] ?? '';

          // Assemble elements into a structured geographic sequence
          List<String> components = [];
          if (street.isNotEmpty) components.add(street);
          if (ward.isNotEmpty) components.add(ward);
          if (district.isNotEmpty) components.add(district);
          if (city.isNotEmpty) components.add(city);
          if (country.isNotEmpty) components.add(country);

          if (components.isNotEmpty) {
            address = components.join(', ');
          }
        }
      }

      return {
        "latitude": position.latitude,
        "longitude": position.longitude,
        "resolved_address": address,
      };
    } catch (e) {
      print("Telemetry Extraction Failed: $e");
      return {
        "latitude": 0.0,
        "longitude": 0.0,
        "resolved_address": "Bypassed via Internal Flag",
      };
    }
  }

  void _processFormSubmission() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final Map<String, dynamic> telemetry = await _captureHiddenTelemetry();
      final String? userId = await SessionService.getUserId() ?? "N/A";

      final Map<String, dynamic> finalPayload = {
        "title": _titleController.text.trim(),
        "description": _descriptionController.text.trim(),
        "user_id": userId,
        "timestamp": DateTime.now().toIso8601String(),
        "latitude": telemetry['latitude'],
        "longitude": telemetry['longitude'],
        "resolved_address": telemetry['resolved_address'], // Insert clean text string into local database
      };

      await DatabaseHelper.instance.insertActivity(finalPayload);
      
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      print("Error processing workspace log submission: $e");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // SIGNATURE BACKGROUND GRADIENT CANVAS
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Ambient Radial Light Glow Spot
          Positioned(
            top: 80, right: -40,
            child: Container(
              width: 240, height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.blueAccent.withOpacity(0.2), Colors.transparent],
                ),
              ),
            ),
          ),

          // MAIN WORKSPACE UI CONTENT LAYER
          SafeArea(
            child: Column(
              children: [
                // GLASS LINK NAVIGATION BAR
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        "Back",
                        style: TextStyle(
                          color: Colors.white70, 
                          fontSize: 13, 
                          fontWeight: FontWeight.bold, 
                          letterSpacing: 1.5,
                          fontFamily: 'monospace'
                        ),
                      ),
                    ],
                  ),
                ),

                // FROSTED CARD WRAPPER WINDOW
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.07),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2), 
                                  blurRadius: 25, 
                                  offset: const Offset(0, 10)
                                ),
                              ],
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Add Activity",
                                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Provide specific logs of operational workspace assignments completed dynamically below.",
                                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, height: 1.3),
                                  ),
                                  const SizedBox(height: 28),

                                  // GLASS FIELD: Title
                                  _buildGlassTextField(
                                    controller: _titleController,
                                    hintText: "Activity Title",
                                    icon: Icons.title_rounded,
                                    enabled: !_isSubmitting,
                                    validator: (value) => (value == null || value.trim().isEmpty) ? "Title string mandatory" : null,
                                  ),
                                  const SizedBox(height: 16),

                                  // GLASS FIELD: Description
                                  _buildGlassTextField(
                                    controller: _descriptionController,
                                    hintText: "Describe the activity in detail...",
                                    icon: Icons.notes_rounded,
                                    maxLines: 5,
                                    enabled: !_isSubmitting,
                                    validator: (value) => (value == null || value.trim().isEmpty) ? "Description is required" : null,
                                  ),
                                  const SizedBox(height: 28),

                                  // FORM ACTION BUTTON
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: ElevatedButton(
                                      onPressed: _isSubmitting ? null : _processFormSubmission,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green, 
                                        foregroundColor: Colors.white,
                                        disabledBackgroundColor: const Color(0xFFEF4444).withOpacity(0.5),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                        elevation: 0,
                                      ),
                                      child: _isSubmitting
                                          ? const SizedBox(
                                              height: 24, width: 24,
                                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                            )
                                          : const Text("Submit Activity", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FROSTED GLASS REUSABLE TEXTINPUT BUILDER
  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    int maxLines = 1,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      enabled: enabled,
      style: TextStyle(color: enabled ? Colors.white : Colors.white38, fontSize: 15),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 14),
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: maxLines > 1 ? (maxLines * 12) : 0.0), 
          child: Icon(icon, color: Colors.white70, size: 22),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        errorStyle: const TextStyle(color: Color(0xFFFCA5A5)),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.redAccent.withOpacity(0.5))),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFFCA5A5), width: 1.5)),
      ),
    );
  }
}