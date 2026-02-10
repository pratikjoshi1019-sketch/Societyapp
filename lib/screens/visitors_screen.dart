import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:society_app/db/database_helper.dart';

import 'package:society_app/widgets/app_drawer.dart';
import 'package:society_app/widgets/empty_state_widget.dart';

class VisitorsScreen extends StatefulWidget {
  const VisitorsScreen({super.key});

  @override
  State<VisitorsScreen> createState() => _VisitorsScreenState();
}

class _VisitorsScreenState extends State<VisitorsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _visits = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchVisits();
  }

  Future<void> _fetchVisits() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> maps = await db.query('entry_logs');
      if (maps.isEmpty) {
        await db.insert('entry_logs', {
          'type': 'guest',
          'name': 'Rahul Sharma',
          'entry_time': DateTime.now().subtract(const Duration(minutes: 30)).toIso8601String(),
          'exit_time': null,
        });
        await db.insert('entry_logs', {
          'type': 'vehicle',
          'name': 'MH 12 AB 1234',
          'entry_time': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
          'exit_time': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
        });
        _fetchVisits();
      } else {
        if (mounted) {
          setState(() {
            _visits = maps;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error fetching visits: $e');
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
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text('Visitors & Vehicles', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() {}),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search visitors/vehicles...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: Colors.white60),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              TabBar(
                controller: _tabController,
                indicatorColor: const Color(0xFF6C63FF),
                labelColor: const Color(0xFF6C63FF),
                unselectedLabelColor: Colors.white54,
                labelStyle: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600),
                tabs: const [
                  Tab(text: 'Visitors'),
                  Tab(text: 'Vehicles'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(_visits.where((e) => e['type'] == 'guest').toList(), Icons.person_outline),
          _buildList(_visits.where((e) => e['type'] == 'vehicle').toList(), Icons.directions_car_outlined),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add visit logic
        },
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> items, IconData icon) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final filteredItems = items.where((item) {
      return _searchController.text.isEmpty ||
             item['name'].toString().toLowerCase().contains(_searchController.text.toLowerCase());
    }).toList();

    if (filteredItems.isEmpty) {
      return const EmptyStateWidget(
        title: 'No Data Found',
        message: 'No records match your search.',
        icon: Icons.history_toggle_off,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        bool isInside = item['exit_time'] == null;
        return FadeInRight(
          delay: Duration(milliseconds: index * 100),
          child: Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF1E2746),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: const Color(0xFF6C63FF), size: 28),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'] ?? 'Unknown',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Entry: ${item['entry_time'].toString().substring(11, 16)}',
                        style: GoogleFonts.outfit(
                          color: Colors.white60,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isInside ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isInside ? 'INSIDE' : 'EXITED',
                    style: GoogleFonts.outfit(
                      color: isInside ? Colors.green : Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
