import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sfw_app/supervisor_view.dart';
import 'package:sfw_app/view_fieldworker.dart';
import 'services/logout.dart';
class SupervisorDashboard extends StatefulWidget {
  const SupervisorDashboard({Key? key}) : super(key: key);

  @override
  State<SupervisorDashboard> createState() => _SupervisorDashboardState();
}

class _SupervisorDashboardState extends State<SupervisorDashboard> {
  
  // --- Native Logout Execution Routine ---
  void _executeLogoutSequence() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.white.withOpacity(0.1))),
          title: const Text(
            'Confirm Logout', 
            style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to terminate the active supervisor operational session?',
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel', 
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontWeight: FontWeight.w600),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LogoutGateway()),
                );
              },
              child: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 360;

    return Scaffold(
      appBar: AppBar(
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
                style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. BACKGROUND GRADIENT CANVAS FROM COLOR SPECIFICATION
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Ambient Background Glow Spot
          Positioned(
            top: 40, right: -20,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.blueAccent.withOpacity(0.15), Colors.transparent],
                ),
              ),
            ),
          ),

          // 2. SCRIPTPORTAL FOREGROUND CONTAINER
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CUSTOM SYSTEM APP BAR VIEW
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'SUPERVISOR DASHBOARD',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Colors.white, letterSpacing: -0.5),
                      ),
                    ],
                  ),
                ),

                // SCROLLABLE BODY CONTENT CONTAINER
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Primary Component: Static Glassmorphic Profile Card ---
                        _buildGlassProfileHero(),
                        const SizedBox(height: 28),

                        // --- Section Divider Title ---
                        Row(
                          children: [
                            Icon(Icons.widgets_rounded, size: 16, color: Colors.white.withOpacity(0.6)),
                            const SizedBox(width: 8),
                            Text(
                              'MANAGE OPERATIONS',
                              style: TextStyle(
                                fontSize: 11, 
                                fontWeight: FontWeight.w900, 
                                color: Colors.white.withOpacity(0.6),
                                letterSpacing: 1.5
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // --- Bottom Component: Adaptive Action Cards Area ---
                        isSmallScreen 
                          ? _buildVerticalListLayout() 
                          : _buildFixedGridLayout(screenWidth),
                      ],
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

  // --- Glassmorphic Profile Layout Component (Non-Navigating Static View) ---
  Widget _buildGlassProfileHero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  child: const Icon(Icons.person_rounded, color: Colors.white, size: 26),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Balanced Sub-Grid Layout Module ---
  Widget _buildFixedGridLayout(double screenWidth) {
    double cardAspectRatio = screenWidth > 400 ? 1.25 : 1.1;

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: cardAspectRatio, 
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: _getSubDashboardCards(),
    );
  }

  Widget _buildVerticalListLayout() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _getSubDashboardCards().length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => SizedBox(
        height: 110,
        child: _getSubDashboardCards()[index],
      ),
    );
  }

  List<Widget> _getSubDashboardCards() {
    return [
      _buildDashboardCard(
        title: 'View Activities',
        subtitle: '',
        icon: Icons.assignment_turned_in_rounded,
        accentColor: Colors.tealAccent,
        onTap: () {
          Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => const SupervisorView())
          );
        },
      ),
      _buildDashboardCard(
        title: 'Fieldworkers',
        subtitle: '',
        icon: Icons.engineering_rounded,
        accentColor: Colors.blueAccent,
        onTap: () {
          Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => const FieldworkersView())
          );
        },
      ),
    ];
  }

  // --- Complementary Translucent Navigation Module Framework ---
  Widget _buildDashboardCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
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
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(15),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(icon, color: accentColor, size: 20),
                        ),
                        Icon(Icons.arrow_forward_rounded, color: Colors.white.withOpacity(0.4), size: 16),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15, 
                        fontWeight: FontWeight.w800, 
                        color: Colors.white,
                        letterSpacing: -0.2
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11, 
                        color: Colors.white.withOpacity(0.5), 
                        height: 1.35,
                        fontWeight: FontWeight.w400
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}