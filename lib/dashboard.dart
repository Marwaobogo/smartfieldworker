import 'dart:async';
import 'dart:ui';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sfw_app/services/logout.dart';
import 'package:sfw_app/add_activity.dart';
import 'package:sfw_app/view_activity.dart';
import 'package:sfw_app/services/database.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const HomeScreen({super.key, required this.userData});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  Position? _currentPosition;
  String _derivedAddress = "Awaiting satellite coordinate ping...";
  bool _isLocationLoading = false;
  String _locationError = '';
  String _satelliteStatus = "Scanning Link";
  StreamSubscription<Position>? _gpsStreamSubscription;
  late Future<List<Map<String, dynamic>>> _recentActivitiesFuture;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _streamRealTimeLocation();
    _recentActivitiesFuture = _loadRecentActivities();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(_pulseController);
  }

  Future<List<Map<String, dynamic>>> _loadRecentActivities() async {
    final userId = widget.userData['id']?.toString();
    if (userId == null) return [];

    List<Map<String, dynamic>> allActivities = 
        await DatabaseHelper.instance.getActivitiesForUser(userId);

    return allActivities.take(5).toList();
  }

  @override
  void dispose() {
    _gpsStreamSubscription?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  // High-Precision OpenStreetMap Reverse Lookup Engine (Street, Ward, District, City, Country)
  Future<void> _translateCoordinatesToAddress(double latitude, double longitude) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$latitude&lon=$longitude'
      );
      
      final response = await http.get(url, headers: {
        'User-Agent': 'SFW_Fieldwork_App/1.0',
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final addressData = data['address'] as Map<String, dynamic>?;

        if (addressData != null) {
          // 1. Street / Road Extraction
          String street = addressData['road'] ?? addressData['suburb'] ?? '';

          // 2. Ward (Kata) Extraction
          String ward = addressData['neighbourhood'] ?? addressData['hamlet'] ?? addressData['village'] ?? '';
          if (ward.isNotEmpty && !ward.toLowerCase().contains('ward')) {
            ward = "$ward Ward";
          }

          // 3. District (Wilaya) Extraction
          String district = addressData['city_district'] ?? addressData['county'] ?? '';
          if (district.isNotEmpty && !district.toLowerCase().contains('district')) {
            district = "$district District";
          }

          // 4. City / Region Extraction
          String city = addressData['city'] ?? addressData['town'] ?? addressData['state'] ?? addressData['region'] ?? '';
          
          // 5. Country Extraction
          String country = addressData['country'] ?? '';

          // Assemble the components cleanly in order
          List<String> components = [];
          if (street.isNotEmpty) components.add(street);
          if (ward.isNotEmpty) components.add(ward);
          if (district.isNotEmpty) components.add(district);
          if (city.isNotEmpty) components.add(city);
          if (country.isNotEmpty) components.add(country);

          if (!mounted) return;
          setState(() {
            if (components.isNotEmpty) {
              _derivedAddress = components.join(', ');
            } else {
              _derivedAddress = "$latitude, $longitude";
            }
          });
          return;
        }
      }
      
      if (!mounted) return;
      setState(() {
        _derivedAddress = "$latitude, $longitude";
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _derivedAddress = "Coordinates recorded ($latitude, $longitude). Lookup timed out.";
      });
    }
  }

  void _streamRealTimeLocation() async {
    setState(() => _isLocationLoading = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'GPS Hardware Switched Off';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw 'Access Denied';
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Permissions Permanently Denied';
      }

      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 15, 
      );

      _gpsStreamSubscription = Geolocator.getPositionStream(locationSettings: locationSettings).listen(
        (Position position) {
          if (!mounted) return;
          setState(() {
            _currentPosition = position;
            _isLocationLoading = false;
            _satelliteStatus = "Active (±${position.accuracy.toStringAsFixed(1)}m)";
          });
          _translateCoordinatesToAddress(position.latitude, position.longitude);
        },
        onError: (error) {
          if (!mounted) return;
          setState(() => _locationError = error.toString());
        },
      );
    } catch (e) {
      setState(() {
        _locationError = e.toString();
        _isLocationLoading = false;
        _satelliteStatus = "Signal Interrupted";
      });
    }
  }

  String _formatRecentItemTime(dynamic rawTimestamp) {
    if (rawTimestamp == null) return '--:--';
    try {
      String ts = rawTimestamp.toString();
      if (ts.contains('T')) {
        return ts.split('T')[1].substring(0, 5);
      }
      if (ts.contains(' ')) {
        return ts.split(' ')[1].substring(0, 5);
      }
      return ts.length >= 5 ? ts.substring(0, 5) : ts;
    } catch (_) {
      return '--:--';
    }
  }

  @override
  Widget build(BuildContext context) {
    String username = widget.userData['username'] ?? 'Field Worker';
    String role = widget.userData['role'] ?? 'fieldworker';

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10), 
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05), 
                          borderRadius: BorderRadius.circular(12), 
                          border: Border.all(color: Colors.white.withOpacity(0.1))
                        ), 
                        child: const Icon(Icons.person_outline_rounded, color: Colors.blueAccent, size: 22)
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LogoutGateway())), 
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.redAccent.withOpacity(0.12), 
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), 
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.redAccent.withOpacity(0.25)))
                        ), 
                        icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 14), 
                        label: const Text(" ", style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold))
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(role.toUpperCase(), style: const TextStyle(color: Colors.blueAccent, fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                  Text("Welcome, $username", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 24),
                  
                  // Location Status Interface Box
                  _buildGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, 
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.location_on_rounded, color: Colors.redAccent, size: 16), 
                                SizedBox(width: 6), 
                                Text("Current Location", style: TextStyle(color: Colors.white60, fontSize: 11, fontFamily: 'monospace', fontWeight: FontWeight.bold))
                              ]
                            ),
                            FadeTransition(
                              opacity: _pulseAnimation, 
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), 
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withOpacity(0.15), 
                                  borderRadius: BorderRadius.circular(6), 
                                  border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3))
                                ), 
                                child: Text(_satelliteStatus.toUpperCase(), style: const TextStyle(color: Color(0xFF10B981), fontSize: 9, fontFamily: 'monospace', fontWeight: FontWeight.bold))
                              )
                            ),
                          ]
                        ),
                        const Divider(color: Colors.white10, height: 20),
                        _currentPosition != null 
                            ? Text(_derivedAddress, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4)) 
                            : Text(_locationError.isNotEmpty ? _locationError : "Initializing hardware...", style: TextStyle(color: _locationError.isNotEmpty ? Colors.amberAccent : Colors.white38, fontSize: 13)),
                      ]
                    )
                  ),
                  const SizedBox(height: 24),
                  _buildMenuRowCard(icon: Icons.add_circle_outline_rounded, title: "Add Activities", accentColor: const Color(0xFF10B981), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddActivityPage()))),
                  const SizedBox(height: 12),
                  _buildMenuRowCard(icon: Icons.inventory_2_outlined, title: "View Activities", accentColor: Colors.blueAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ViewActivitiesPage()))),
                  const SizedBox(height: 28),
                  const Text("Recent Activities", style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  const SizedBox(height: 12),
                  
                  _buildGlassCard(
                    padding: EdgeInsets.zero, 
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _recentActivitiesFuture,
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text("No recent activity", style: TextStyle(color: Colors.white38)));
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: snapshot.data!.length,
                          separatorBuilder: (context, index) => const Divider(color: Colors.white10, height: 1),
                          itemBuilder: (context, index) {
                            final item = snapshot.data![index];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              leading: const Icon(Icons.analytics_outlined, color: Color(0xFF10B981), size: 18),
                              title: Text(item['title'] ?? 'Activity', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(item['resolved_address'] ?? 'Location unknown', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
                              trailing: Text(_formatRecentItemTime(item['timestamp']), style: const TextStyle(color: Colors.white38, fontSize: 10, fontFamily: 'monospace')),
                            );
                          },
                        );
                      },
                    )
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard({required Widget child, EdgeInsetsGeometry padding = const EdgeInsets.all(16)}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16), 
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12), 
        child: Container(
          padding: padding, 
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04), 
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.0)
          ), 
          child: child
        )
      )
    );
  }

  Widget _buildMenuRowCard({required IconData icon, required String title, required Color accentColor, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap, 
      borderRadius: BorderRadius.circular(16), 
      child: _buildGlassCard(
        padding: const EdgeInsets.all(16), 
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12), 
              decoration: BoxDecoration(color: accentColor.withOpacity(0.12), shape: BoxShape.circle),
              child: Icon(icon, color: accentColor, size: 22)
            ), 
            const SizedBox(width: 16), 
            Expanded(
              child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))
            ), 
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14)
          ]
        )
      )
    );
  }
}