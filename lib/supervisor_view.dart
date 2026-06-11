import 'dart:async'; // Required for Timer (Debouncer)
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; 
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sfw_app/services/database.dart'; 
import 'package:sfw_app/services/logout.dart'; 

class SupervisorView extends StatefulWidget {
  const SupervisorView({Key? key}) : super(key: key);

  @override
  State<SupervisorView> createState() => _SupervisorViewState();
}

class _SupervisorViewState extends State<SupervisorView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Timer? _debounceTimer;

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel(); // Good memory hygiene!
    super.dispose();
  }

  // Handles waiting for the user to finish typing
  void _onSearchChanged(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = query;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ACTIVITIES REPORT',
          style: TextStyle(
            fontWeight: FontWeight.w900, 
            fontSize: 16, color: Colors.white, letterSpacing: -0.5),
        ),
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: TextButton.icon(
              onPressed: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const LogoutGateway())
              ), 
              style: TextButton.styleFrom(
                backgroundColor: Colors.redAccent.withOpacity(0.12), 
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), 
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10), 
                  side: BorderSide(color: Colors.redAccent.withOpacity(0.25))
                )
              ), 
              icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 16), 
              label: const Text(
                "", 
                style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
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
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: DatabaseHelper.instance.getAllFieldWorkers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Database Access Error: ${snapshot.error}', 
                  style: const TextStyle(color: Colors.white70)));
                }

                final dbWorkers = snapshot.data ?? [];

                final filteredWorkers = dbWorkers.where((worker) {
                  final idString = worker['id'].toString();
                  final username = worker['username']?.toString().toLowerCase() ?? '';
                  final email = worker['email']?.toString().toLowerCase() ?? '';
                  final query = _searchQuery.toLowerCase();

                  return username.contains(query) || 
                         email.contains(query) || 
                         idString.contains(query);
                }).toList();

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Search Worker by Name, Email, or ID',
                          labelStyle: const TextStyle(color: Colors.white60),
                          prefixIcon: const Icon(Icons.search, color: Colors.white60),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.05),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, color: Colors.white60),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearchChanged('');
                                  },
                                )
                              : null,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.blueAccent),
                          ),
                        ),
                      ),
                    ),
                    
                    Expanded(
                      child: filteredWorkers.isEmpty
                          ? const Center(child: Text('No matching field workers found.', style: TextStyle(color: Colors.white60)))
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              itemCount: filteredWorkers.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final worker = filteredWorkers[index];
                                final idStr = worker['id'].toString();

                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.03),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
                                      ),
                                      child: ListTile(
                                        contentPadding: const EdgeInsets.all(14),
                                        leading: CircleAvatar(
                                          backgroundColor: Colors.white.withOpacity(0.1),
                                          child: const Icon(Icons.engineering_rounded, color: Colors.white),
                                        ),
                                        title: Text(
                                          worker['username'] ?? 'Unknown Worker',
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                        ),
                                        subtitle: Text(
                                          'Database ID: $idStr\nEmail: ${worker['email'] ?? 'N/A'}',
                                          style: TextStyle(color: Colors.white.withOpacity(0.6)),
                                        ),
                                        isThreeLine: true,
                                        trailing: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blueAccent,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          ),
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => WorkerActivityDetailPage(
                                                  workerId: idStr,
                                                  workerName: worker['username'] ?? 'Worker',
                                                ),
                                              ),
                                            );
                                          },
                                          child: const Text('View Log'),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- Dynamic Detail Page Displaying Incoming Logs Fresh At Top ---
class WorkerActivityDetailPage extends StatelessWidget {
  final String workerId;
  final String workerName;

  const WorkerActivityDetailPage({
    Key? key, 
    required this.workerId, 
    required this.workerName
  }) : super(key: key);

  double? _safelyParseCoordinate(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  // FIXED & UPDATED: High-Precision Administrative Fallback Geocoding Mapping Setup
  Future<String> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lng'
      );
      
      final response = await http.get(url, headers: {
        'User-Agent': 'SFW_Fieldwork_App_Supervisor/1.0', 
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final addressData = data['address'] as Map<String, dynamic>?;

        if (addressData != null) {
          // 1. Street / Road Extraction
          String street = addressData['road'] ?? addressData['suburb'] ?? '';

          // 2. Ward (Kata) Extraction Fallback Sequence
          String ward = addressData['neighbourhood'] ?? addressData['hamlet'] ?? addressData['village'] ?? '';
          if (ward.isNotEmpty && !ward.toLowerCase().contains('ward')) {
            ward = "$ward Ward";
          }

          // 3. District (Wilaya) Extraction Mappings
          String district = addressData['city_district'] ?? addressData['county'] ?? '';
          if (district.isNotEmpty && !district.toLowerCase().contains('district')) {
            district = "$district District";
          }

          // 4. City / Region Extraction Fallback Options
          String city = addressData['city'] ?? addressData['town'] ?? addressData['state'] ?? addressData['region'] ?? '';
          
          // 5. Country Extraction
          String country = addressData['country'] ?? '';

          // Assemble elements cleanly in logical regional order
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
      return "$lat, $lng";
    } catch (_) {
      return "Location Lookup Unavailable ($lat, $lng)";
    }
  }

  // FIXED: Native URI Intent engine maps tracking targets accurately
  Future<void> _openMapLocation(double lat, double lng) async {
    final Uri googleMapsUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    final Uri nativeGeoUri = Uri.parse('geo:$lat,$lng?q=$lat,$lng');
    
    try {
      if (await canLaunchUrl(nativeGeoUri)) {
        await launchUrl(nativeGeoUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(googleMapsUri)) {
        await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      // Gracefully handles device fallback environments
    }
  }

  String _formatTimestamp(dynamic rawTimestamp) {
    if (rawTimestamp == null) return 'No Time Logged';
    try {
      String ts = rawTimestamp.toString();
      if (ts.contains('T')) {
        List<String> parts = ts.split('T');
        String date = parts[0];
        String time = parts[1].split('.').first; 
        return '$date @ $time';
      }
      return ts;
    } catch (_) {
      return rawTimestamp.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$workerName Logs', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)), 
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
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
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: DatabaseHelper.instance.getActivitiesForUser(workerId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Failed loading logs: ${snapshot.error}', style: const TextStyle(color: Colors.white70)));
                }

                final databaseActivities = snapshot.data ?? [];

                if (databaseActivities.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'No submitted assignments or GPS updates recorded for $workerName.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white60, fontSize: 14),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: databaseActivities.length,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemBuilder: (context, index) {
                    final activity = databaseActivities[index];
                    
                    final double? lat = _safelyParseCoordinate(activity['latitude']);
                    final double? lng = _safelyParseCoordinate(activity['longitude']);

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        color: Colors.white.withOpacity(0.04),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2)
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      activity['title'] ?? 'View',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time_rounded, size: 14, color: Colors.white38),
                                      const SizedBox(width: 4),
                                      Text(
                                        _formatTimestamp(activity['timestamp']),
                                        style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              
                              Text(
                                activity['description'] ?? 'No description provided.',
                                style: const TextStyle(fontSize: 14, color: Colors.white),
                              ),
                              Divider(height: 24, thickness: 1, color: Colors.white.withOpacity(0.08)),
                              
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Icon(Icons.pin_drop_rounded, color: Colors.redAccent, size: 22),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'LOCATION TRACKING',
                                          style: TextStyle(fontSize: 10, color: Colors.white38, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                        ),
                                        const SizedBox(height: 4),
                                        if (lat != null && lng != null) ...[
                                          FutureBuilder<String>(
                                            future: _getAddressFromCoordinates(lat, lng),
                                            builder: (context, addressSnapshot) {
                                              return Text(
                                                addressSnapshot.data ?? "Parsing target satellite address...",
                                                style: const TextStyle(
                                                  fontSize: 13, 
                                                  fontWeight: FontWeight.w600, 
                                                  color: Colors.white70,
                                                  height: 1.3
                                                ),
                                              );
                                            },
                                          ),
                                        ] else ...[
                                          const Text(
                                            'GPS Telemetry missing or disabled.',
                                            style: TextStyle(fontSize: 12, color: Colors.amberAccent, fontStyle: FontStyle.italic),
                                          ),
                                        ]
                                      ],
                                    ),
                                  ),
                                  if (lat != null && lng != null)
                                    IconButton(
                                      icon: const Icon(Icons.map_rounded, color: Colors.blueAccent, size: 24),
                                      onPressed: () => _openMapLocation(lat, lng),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}