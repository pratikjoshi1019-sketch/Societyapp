import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:society_app/screens/dashboard_screen.dart';
import 'package:society_app/screens/documents_screen.dart';
import 'package:society_app/screens/events_screen.dart';
import 'package:society_app/screens/homes_screen.dart';
import 'package:society_app/screens/household_screen.dart';
import 'package:society_app/screens/maintenance_screen.dart';
import 'package:society_app/screens/members_screen.dart';
import 'package:society_app/screens/notices_screen.dart';
import 'package:society_app/screens/settings_screen.dart';
import 'package:society_app/screens/visitors_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF1E2746),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF4834D4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 30,
                  child: Text('A', style: TextStyle(fontSize: 24, color: Color(0xFF6C63FF))),
                ),
                const SizedBox(height: 10),
                Text(
                  'Admin User',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'admin@reyond.com',
                  style: GoogleFonts.outfit(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(context, Icons.dashboard, 'Dashboard', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
          }),
          _buildDrawerItem(context, Icons.people, 'Members', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MembersScreen()));
          }),
          _buildDrawerItem(context, Icons.home_work, 'Homes', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomesScreen()));
          }),
          _buildDrawerItem(context, Icons.people_alt, 'Household & Staff', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HouseholdScreen()));
          }),
          _buildDrawerItem(context, Icons.person_pin_circle, 'Visitors', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const VisitorsScreen()));
          }),
          _buildDrawerItem(context, Icons.event, 'Events', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const EventsScreen()));
          }),
           _buildDrawerItem(context, Icons.notifications, 'Notices', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const NoticesScreen()));
          }),
          _buildDrawerItem(context, Icons.description, 'Documents', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DocumentsScreen()));
          }),
          _buildDrawerItem(context, Icons.build, 'Maintenance', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MaintenanceScreen()));
          }),
          const Divider(color: Colors.white24),
          _buildDrawerItem(context, Icons.settings, 'Settings', () {
             Navigator.pop(context);
             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
          }),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(
        title,
        style: GoogleFonts.outfit(color: Colors.white, fontSize: 16),
      ),
      onTap: onTap,
    );
  }
}
