import 'package:flutter/material.dart';
import 'package:sfw_app/services/logout.dart';
import 'admin_view_worker.dart';
import 'admin_view_supervisor.dart';
import 'admin_view_report.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            
            // Centered Control Panel
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildActionButton(Icons.person_outline, "Workers", () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const WorkerListScreen()));
                      }),
                      const SizedBox(width: 15),
                      _buildActionButton(Icons.admin_panel_settings, "Supervisors", () {
                       Navigator.push(context, MaterialPageRoute(builder: (context) => const SupervisorListScreen()));
                      }),
                      const SizedBox(width: 15),
                      _buildActionButton(Icons.summarize, "Reports", () {
                   Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportListScreen()));
                      }),
                    ],
                  ),
                ),
              ),
            ),
            
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.blueAccent, size: 28),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "ADMIN PORTAL",
                style: TextStyle(
                  color: Colors.blueAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Text(
                "Dashboard",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: 
                        IconButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LogoutGateway())), 
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.redAccent.withOpacity(0.12), 
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), 
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.redAccent.withOpacity(0.25)))
                        ), 
                        icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 14), 
             ) 
            ),
          
        ],
      ),
    );
  }
}