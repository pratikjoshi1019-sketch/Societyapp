import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:society_app/db/database_helper.dart';
import 'package:society_app/screens/maintenance_screen.dart';
import 'package:society_app/screens/settings_screen.dart';
import 'package:society_app/screens/homes_screen.dart';
import 'package:society_app/screens/household_screen.dart';
import 'package:society_app/widgets/app_drawer.dart';
import 'package:sqflite/sqflite.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _totalHomes = 0;
  int _totalResidents = 0;
  int _pendingMaintenance = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      // Homes count
      final homesCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM homes'));
      
      // Residents count
      final residentsCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM users WHERE role = \'resident\''));
      
      // Maintenance pending
      final maintenanceSum = await db.rawQuery('SELECT SUM(amount) as total FROM maintenance WHERE status = \'pending\'');
      int pending = 0;
      if (maintenanceSum.isNotEmpty && maintenanceSum.first['total'] != null) {
        pending = maintenanceSum.first['total'] as int;
      }

      if (mounted) {
        setState(() {
          _totalHomes = homesCount ?? 0;
          _totalResidents = residentsCount ?? 0;
          _pendingMaintenance = pending;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching stats: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      appBar: AppBar(
        title: Text('Reyond Duplex', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: _buildDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchStats,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overview',
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildStatsRow(),
                    const SizedBox(height: 30),
                    Text(
                      'Quick Control (IOT)',
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildIOTGrid(),
                     const SizedBox(height: 30),
                    _buildRecentMaintenanceCard(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDrawer() {
    return const AppDrawer();
  }




  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(child: _buildStatCard('Total\nHomes', '$_totalHomes', Colors.blueAccent)),
        const SizedBox(width: 15),
        Expanded(child: _buildStatCard('Total\nMembers', '$_totalResidents', Colors.purpleAccent)),
        const SizedBox(width: 15),
        Expanded(child: _buildStatCard('Pending\nDues', '₹$_pendingMaintenance', Colors.orangeAccent)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 140,
      decoration: BoxDecoration(
        color: const Color(0xFF1E2746),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIOTGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.5,
      children: [
        _buildIOTCard('Main Gate', Icons.door_front_door_outlined, true),
        _buildIOTCard('Club Light', Icons.lightbulb_outline, false),
        _buildIOTCard('Water Pump', Icons.water_drop_outlined, true),
        _buildIOTCard('CCTV Master', Icons.videocam_outlined, true),
      ],
    );
  }

  Widget _buildIOTCard(String title, IconData icon, bool isActive) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF6C63FF).withOpacity(0.2) : const Color(0xFF1E2746),
        borderRadius: BorderRadius.circular(20),
        border: isActive ? Border.all(color: const Color(0xFF6C63FF)) : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: isActive ? const Color(0xFF6C63FF) : Colors.white54, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  isActive ? 'ON' : 'OFF',
                  style: GoogleFonts.outfit(
                    color: isActive ? const Color(0xFF6C63FF) : Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentMaintenanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFCF6679), Color(0xFF8B0000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFCF6679).withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Collection Alert',
                style: GoogleFonts.outfit(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '20% Members',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Pending Dues',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const MaintenanceScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFCF6679),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text('View All'),
          ),
        ],
      ),
    );
  }
}
