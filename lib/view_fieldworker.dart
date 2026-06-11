import 'dart:ui';
import 'package:flutter/material.dart';
// Connected to your database helper location block
import 'services/database.dart'; 

class FieldworkersView extends StatefulWidget {
  const FieldworkersView({Key? key}) : super(key: key);

  @override
  State<FieldworkersView> createState() => _FieldworkersViewState();
}

class _FieldworkersViewState extends State<FieldworkersView> {
  dynamic _fieldworkersFuture;

  @override
  void initState() {
    super.initState();
    _fieldworkersFuture = _fetchFieldworkersFromDb();
  }

  // Database Execution Handler Block - Now updated to match your schema!
  Future<List<Map<String, dynamic>>> _fetchFieldworkersFromDb() async {
    try {
      // Calls your helper instance and the specific method filtering 'fieldworker' roles
      return await DatabaseHelper.instance.getAllFieldWorkers();
    } catch (e) {
      debugPrint("Database fetch error: $e");
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'FIELDWORKERS DIRECTORY',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white, letterSpacing: -0.5),
        ),
      ),
      body: Stack(
        children: [
          // Background Gradient Canvas Framework
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Central Foreground Panel Layout
          SafeArea(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _fieldworkersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.blueAccent),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error executing database fetch: ${snapshot.error}',
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text(
                      'No fieldworkers found in system.',
                      style: TextStyle(color: Colors.white60),
                    ),
                  );
                }

                final fieldworkers = snapshot.data!;

                return Column(
                  children: [
                    // Top Meta Indicator Summary Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'REGISTERED STAFF',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Colors.white.withOpacity(0.6),
                              letterSpacing: 1.5,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${fieldworkers.length} Total',
                              style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Main Dynamic Core Scrollable Workspace
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        itemCount: fieldworkers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final worker = fieldworkers[index];
                          
                          // FIX: Changed 'name' to 'username' and 'status' to 'role' checks to match your table columns 
                          return _buildWorkerGlassCard(
                            name: worker['username'] ?? 'Unknown',
                            email: worker['email'] ?? 'No Email Address',
                            role: worker['role'] ?? 'fieldworker',
                            isActive: true, // They are registered, so defaulting to active or can tie to a future status column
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

  // Glassmorphic Worker Info Row Component Container
  Widget _buildWorkerGlassCard({
    required String name,
    required String email,
    required String role,
    required bool isActive,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Avatar Block with Status Indicator Dot
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      child: const Icon(Icons.engineering_rounded, color: Colors.white, size: 24),
                    ),
                    Positioned(
                      right: 1,
                      bottom: 1,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: isActive ? Colors.tealAccent : Colors.grey,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF0F172A), width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),

                // Descriptive Identity Core Fields Group
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.6),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        role.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: Colors.blueAccent.shade100,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                
                Icon(
                  Icons.arrow_forward_ios_rounded, 
                  color: Colors.white.withOpacity(0.2), 
                  size: 14
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}