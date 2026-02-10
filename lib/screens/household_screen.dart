import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:society_app/db/database_helper.dart';

import 'package:society_app/widgets/app_drawer.dart';
import 'package:society_app/widgets/empty_state_widget.dart';

class HouseholdScreen extends StatefulWidget {
  const HouseholdScreen({super.key});

  @override
  State<HouseholdScreen> createState() => _HouseholdScreenState();
}

class _HouseholdScreenState extends State<HouseholdScreen> {
  List<Map<String, dynamic>> _staff = [];
  bool _isLoading = true;
  String _filterRole = 'All';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchStaff();
  }

  Future<void> _fetchStaff() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> maps = await db.query('staff');
      if (maps.isEmpty) {
        await db.insert('staff', {'name': 'Sunita Bai', 'role': 'Maid', 'phone': '9876543210', 'is_inside': 1});
        await db.insert('staff', {'name': 'Ramesh Kumar', 'role': 'Driver', 'phone': '9988776655', 'is_inside': 0});
        _fetchStaff();
      } else {
        if (mounted) {
          setState(() {
            _staff = maps;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error fetching staff: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addOrEditStaff({Map<String, dynamic>? staff}) async {
    final nameController = TextEditingController(text: staff?['name']);
    final roleController = TextEditingController(text: staff?['role']);
    final phoneController = TextEditingController(text: staff?['phone']);
    bool isInside = staff?['is_inside'] == 1 ? true : false;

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
                  staff == null ? 'Onboard New Staff' : 'Edit Staff Details',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(nameController, 'Full Name', Icons.person),
                const SizedBox(height: 15),
                _buildTextField(roleController, 'Role (Maid, Driver, etc.)', Icons.work),
                const SizedBox(height: 15),
                _buildTextField(phoneController, 'Phone Number', Icons.phone),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Currently Inside?', style: GoogleFonts.outfit(color: Colors.white, fontSize: 16)),
                    Switch(
                      value: isInside,
                      onChanged: (val) {
                         setModalState(() {
                           isInside = val;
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
                      if (nameController.text.isNotEmpty && roleController.text.isNotEmpty) {
                        final db = await DatabaseHelper.instance.database;
                        if (staff == null) {
                          await db.insert('staff', {
                            'name': nameController.text,
                            'role': roleController.text,
                            'phone': phoneController.text,
                            'is_inside': isInside ? 1 : 0,
                          });
                        } else {
                          await db.update(
                            'staff',
                            {
                              'name': nameController.text,
                              'role': roleController.text,
                              'phone': phoneController.text,
                              'is_inside': isInside ? 1 : 0,
                            },
                            where: 'id = ?',
                            whereArgs: [staff['id']],
                          );
                        }
                        Navigator.pop(context);
                        _fetchStaff();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(staff == null ? 'Staff Onboarded!' : 'Staff Updated!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: Text(
                      staff == null ? 'Add Staff' : 'Update Staff',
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

  Future<void> _deleteStaff(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('staff', where: 'id = ?', whereArgs: [id]);
    _fetchStaff();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Staff Removed')));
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

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredStaff = _staff.where((s) {
      bool roleMatch = _filterRole == 'All' || s['role'].toString().toLowerCase().contains(_filterRole.toLowerCase());
      bool searchMatch = _searchController.text.isEmpty ||
                         s['name'].toString().toLowerCase().contains(_searchController.text.toLowerCase()) ||
                         s['phone'].toString().contains(_searchController.text);
      return roleMatch && searchMatch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text('Household & Staff', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onSelected: (val) {
              setState(() {
                _filterRole = val;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All', child: Text('All')),
              const PopupMenuItem(value: 'Maid', child: Text('Maids')),
              const PopupMenuItem(value: 'Driver', child: Text('Drivers')),
              const PopupMenuItem(value: 'Cook', child: Text('Cooks')),
              const PopupMenuItem(value: 'Security', child: Text('Security')),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search staff (name, phone)...',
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
          : filteredStaff.isEmpty
              ? const EmptyStateWidget(
                  title: 'No Staff Found',
                  message: 'Try adjusting filters or add new staff.',
                  icon: Icons.person_off_outlined,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: filteredStaff.length,
                  itemBuilder: (context, index) {
                final staff = filteredStaff[index];
                bool isInside = staff['is_inside'] == 1;
                return FadeInRight(
                  delay: Duration(milliseconds: index * 100),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      gradient: isInside 
                          ? LinearGradient(colors: [const Color(0xFF00B09B).withOpacity(0.2), const Color(0xFF96C93D).withOpacity(0.2)]) 
                          : const LinearGradient(colors: [Color(0xFF1E2746), Color(0xFF243B55)]),
                      borderRadius: BorderRadius.circular(15),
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
                      leading: CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        child: Text(
                          staff['name'][0],
                          style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      title: Text(
                        staff['name'],
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        staff['role'],
                        style: GoogleFonts.outfit(
                          color: Colors.white60,
                          fontSize: 14,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                            decoration: BoxDecoration(
                              color: isInside ? Colors.green : Colors.grey.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              isInside ? 'INSIDE' : 'OUT',
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                           PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert, color: Colors.white54),
                            onSelected: (val) {
                              if (val == 'edit') {
                                _addOrEditStaff(staff: staff);
                              } else if (val == 'delete') {
                                _deleteStaff(staff['id']);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: 'edit', child: Text('Edit')),
                              const PopupMenuItem(value: 'delete', child: Text('Delete')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditStaff(),
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }
}
