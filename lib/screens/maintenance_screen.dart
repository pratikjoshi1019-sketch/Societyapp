import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:society_app/db/database_helper.dart';
import 'package:society_app/models/models.dart';

import 'package:society_app/widgets/app_drawer.dart';
import 'package:society_app/widgets/empty_state_widget.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  List<Maintenance> _maintenanceList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMaintenance();
  }

  Future<void> _fetchMaintenance() async {
    try {
      // In a real app, we would fetch for the current user.
      // Here we just fetch all maintenance records or dummy ones.
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> maps = await db.query('maintenance');
      if (maps.isEmpty) {
        // Add dummy data if empty
        _addDummyData();
      } else {
        if (mounted) {
          setState(() {
            _maintenanceList = List.generate(maps.length, (i) => Maintenance.fromMap(maps[i]));
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error fetching maintenance: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addDummyData() async {
     final db = await DatabaseHelper.instance.database;
     await db.insert('maintenance', {
        'title': 'October Maintenance',
        'description': 'Monthly society maintenance charges',
        'amount': 4500,
        'due_date': DateTime.now().add(const Duration(days: 5)).toIso8601String(),
        'status': 'pending',
        'user_id': 1
     });
      await db.insert('maintenance', {
        'title': 'Diwali Bonus',
        'description': 'Staff bonus contribution',
        'amount': 1000,
        'due_date': DateTime.now().add(const Duration(days: 2)).toIso8601String(),
        'status': 'pending',
        'user_id': 1
     });
     _fetchMaintenance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text('Maintenance', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _maintenanceList.isEmpty
              ? const EmptyStateWidget(
                  title: 'No Maintenance',
                  message: 'No pending maintenance records.',
                  icon: Icons.cleaning_services_outlined,
                )
              : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _maintenanceList.length,
              separatorBuilder: (context, index) => const SizedBox(height: 15),
              itemBuilder: (context, index) {
                final item = _maintenanceList[index];
                return FadeInUp(
                  delay: Duration(milliseconds: index * 100),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2746),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.title,
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: item.status == 'pending' ? Colors.orangeAccent.withOpacity(0.2) : Colors.greenAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item.status.toUpperCase(),
                                style: GoogleFonts.outfit(
                                  color: item.status == 'pending' ? Colors.orangeAccent : Colors.greenAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.description,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: Colors.white60,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '₹ ${item.amount}',
                              style: GoogleFonts.outfit(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            if (item.status == 'pending')
                              ElevatedButton(
                                onPressed: () {
                                  // Pay
                                  _payMaintenance(item);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6C63FF),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: Text('Pay Now', style: GoogleFonts.outfit(color: Colors.white)),
                              )
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _payMaintenance(Maintenance item) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'maintenance',
      {'status': 'paid'},
      where: 'id = ?',
      whereArgs: [item.id],
    );
    _fetchMaintenance();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment Successful!')),
    );
  }
}
