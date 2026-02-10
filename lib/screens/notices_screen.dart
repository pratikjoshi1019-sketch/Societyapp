import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:society_app/db/database_helper.dart';

import 'package:society_app/widgets/app_drawer.dart';
import 'package:society_app/widgets/empty_state_widget.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  List<Map<String, dynamic>> _notices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotices();
  }

  Future<void> _fetchNotices() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> maps = await db.query('notices');
      if (maps.isEmpty) {
        // Seed if empty
        await db.insert('notices', {
          'title': 'Lift Maintenance',
          'content': 'Lift B will be under maintenance on Sunday 10 AM - 2 PM. Please use Lift A.',
          'date': DateTime.now().toIso8601String(),
          'priority': 'High'
        });
        await db.insert('notices', {
          'title': 'General Body Meeting',
          'content': 'Annual General Body Meeting will be held on 25th Oct at Clubhouse.',
          'date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
          'priority': 'Medium'
        });
        _fetchNotices();
      } else {
        if (mounted) {
          setState(() {
            _notices = maps;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error fetching notices: $e');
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
        title: Text('Notices', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notices.isEmpty
              ? const EmptyStateWidget(
                  title: 'No Notices',
                  message: 'No notices at the moment.',
                  icon: Icons.mark_email_read_outlined,
                )
              : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _notices.length,
              itemBuilder: (context, index) {
                final notice = _notices[index];
                final isHighPriority = notice['priority'] == 'High';
                return FadeInUp(
                  delay: Duration(milliseconds: index * 100),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isHighPriority 
                          ? const Color(0xFFCF6679).withOpacity(0.1) 
                          : const Color(0xFF1E2746),
                      borderRadius: BorderRadius.circular(20),
                      border: isHighPriority 
                          ? Border.all(color: const Color(0xFFCF6679).withOpacity(0.5)) 
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              notice['title'],
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isHighPriority ? const Color(0xFFCF6679) : Colors.white,
                              ),
                            ),
                            if (isHighPriority)
                              const Icon(Icons.warning_amber_rounded, color: Color(0xFFCF6679)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          notice['content'],
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          notice['date'].toString().split('T')[0],
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
