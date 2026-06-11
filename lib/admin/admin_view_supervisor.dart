import 'package:flutter/material.dart';
import 'package:sfw_app/services/database.dart';

class SupervisorListScreen extends StatefulWidget {
  const SupervisorListScreen({super.key});

  @override
  State<SupervisorListScreen> createState() => _SupervisorListScreenState();
}

class _SupervisorListScreenState extends State<SupervisorListScreen> {
  late Future<List<Map<String, dynamic>>> _supervisorList;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  void _refreshList() {
    setState(() {
      _supervisorList = DatabaseHelper.instance.getAllSupervisors();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Manage Supervisors", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _supervisorList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No supervisors found", style: TextStyle(color: Colors.white54)));
          }

          final supervisors = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: supervisors.length,
            itemBuilder: (context, index) => _buildSupervisorTile(supervisors[index]),
          );
        },
      ),
    );
  }

  Widget _buildSupervisorTile(Map<String, dynamic> supervisor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          const Icon(Icons.admin_panel_settings, color: Colors.blueAccent),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(supervisor['username'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text(supervisor['email'], style: const TextStyle(color: Colors.white38, fontSize: 10)),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _confirmDelete(supervisor),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Map<String, dynamic> supervisor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Delete Supervisor", style: TextStyle(color: Colors.white)),
        content: Text("Delete ${supervisor['username']}?", style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await DatabaseHelper.instance.deleteUser(supervisor['id']);
              _refreshList();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}