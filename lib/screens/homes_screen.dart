import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:society_app/db/database_helper.dart';

import 'package:society_app/widgets/app_drawer.dart';
import 'package:society_app/widgets/empty_state_widget.dart';

class HomesScreen extends StatefulWidget {
  const HomesScreen({super.key});

  @override
  State<HomesScreen> createState() => _HomesScreenState();
}

class _HomesScreenState extends State<HomesScreen> {
  List<Map<String, dynamic>> _homes = [];
  List<Map<String, dynamic>> _filteredHomes = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchHomes();
  }

  Future<void> _fetchHomes() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> maps = await db.query('homes');
      if (maps.isEmpty) {
        await db.insert('homes', {
          'flat_no': 'A-101',
          'block': 'A',
          'owner_id': 1,
          'is_occupied': 1,
        });
        await db.insert('homes', {
          'flat_no': 'A-102',
          'block': 'A',
          'owner_id': 2,
          'is_occupied': 1,
        });
        _fetchHomes();
      } else {
        if (mounted) {
          setState(() {
            _homes = maps;
            _filteredHomes = maps;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error fetching homes: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addOrEditHome({Map<String, dynamic>? home}) async {
    final flatController = TextEditingController(text: home?['flat_no']);
    final blockController = TextEditingController(text: home?['block']);
    bool isOccupied = home?['is_occupied'] == 1 ? true : false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E2746),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  home == null ? 'Onboard New Home' : 'Edit Home Details',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(blockController, 'Block (e.g. A, B)', Icons.location_city),
                const SizedBox(height: 15),
                _buildTextField(flatController, 'Flat Number', Icons.home),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Is Occupied?', style: GoogleFonts.outfit(color: Colors.white, fontSize: 16)),
                    Switch(
                      value: isOccupied,
                      onChanged: (val) {
                        setModalState(() {
                          isOccupied = val;
                        });
                      },
                      activeColor: const Color(0xFF6C63FF),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (flatController.text.isNotEmpty && blockController.text.isNotEmpty) {
                        final db = await DatabaseHelper.instance.database;
                        if (home == null) {
                          await db.insert('homes', {
                            'flat_no': flatController.text,
                            'block': blockController.text,
                            'owner_id': 0, // Pending owner link
                            'is_occupied': isOccupied ? 1 : 0,
                          });
                        } else {
                          await db.update(
                            'homes',
                            {
                              'flat_no': flatController.text,
                              'block': blockController.text,
                              'is_occupied': isOccupied ? 1 : 0,
                            },
                            where: 'id = ?',
                            whereArgs: [home['id']],
                          );
                        }
                        Navigator.pop(context);
                        _fetchHomes();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(home == null ? 'Home Onboarded!' : 'Home Updated!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: Text(
                      home == null ? 'Add Home' : 'Update Home',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        }
      ),
    );
  }

  Future<void> _deleteHome(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('homes', where: 'id = ?', whereArgs: [id]);
    _fetchHomes();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Home Removed')));
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: Colors.white60),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  void _filterHomes(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredHomes = _homes;
      } else {
        _filteredHomes = _homes.where((home) {
          return home['flat_no'].toString().toLowerCase().contains(query.toLowerCase()) ||
                 home['block'].toString().toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text('Manage Homes', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextField(
              controller: _searchController,
              onChanged: _filterHomes,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search homes (flat no, block)...',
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
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredHomes.isEmpty
              ? const EmptyStateWidget(
                  title: 'No Homes Found',
                  message: 'Add a new home or adjust your search.',
                  icon: Icons.home_work_outlined,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _filteredHomes.length,
                  itemBuilder: (context, index) {
                    final home = _filteredHomes[index];
                return FadeInUp(
                  delay: Duration(milliseconds: index * 100),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(15),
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
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          home['block'],
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF6C63FF),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      title: Text(
                        'Flat ${home['flat_no']}',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        home['is_occupied'] == 1 ? 'Occupied' : 'Vacant',
                        style: GoogleFonts.outfit(
                          color: home['is_occupied'] == 1 ? Colors.greenAccent : Colors.white38,
                          fontSize: 14,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blueAccent),
                            onPressed: () => _addOrEditHome(home: home),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () => _showDeleteConfirmation(home['id']),
                          ),
                        ],
                      ),
                      onTap: () {
                         // Drill down to members?
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditHome(),
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.add_home, color: Colors.white),
      ),
    );
  }

  void _showDeleteConfirmation(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E2746),
        title: Text('Delete Home?', style: GoogleFonts.outfit(color: Colors.white)),
        content: Text('This will remove the home record.', style: GoogleFonts.outfit(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteHome(id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
