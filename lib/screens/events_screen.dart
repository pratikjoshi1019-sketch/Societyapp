import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:society_app/db/database_helper.dart';

import 'package:society_app/widgets/app_drawer.dart';
import 'package:society_app/widgets/empty_state_widget.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  List<Map<String, dynamic>> _events = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchEvents();
  }

  Future<void> _fetchEvents() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> maps = await db.query('events');
      if (maps.isEmpty) {
        await db.insert('events', {
          'title': 'Diwali Celebration',
          'description': 'Grand celebration in the main hall with cultural programs and dinner.',
          'date': DateTime.now().add(const Duration(days: 5)).toIso8601String(),
          'location': 'Community Hall'
        });
        await db.insert('events', {
          'title': 'New Year Party',
          'description': 'Welcome 2024 with DJ and Dance.',
          'date': DateTime.now().add(const Duration(days: 60)).toIso8601String(),
          'location': 'Poolside'
        });
        _fetchEvents(); // Recursive call to fetch after insert
      } else {
        if (mounted) {
          setState(() {
            _events = maps;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error fetching events: $e');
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
        title: Text('Events', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _events.isEmpty
              ? const EmptyStateWidget(
                  title: 'No Events',
                  message: 'No upcoming events found.',
                  icon: Icons.event_busy,
                )
              : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _events.length,
              itemBuilder: (context, index) {
                final event = _events[index];
                return FadeInLeft(
                  delay: Duration(milliseconds: index * 100),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF8E2DE2).withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event['date'].toString().split('T')[0],
                                style: GoogleFonts.outfit(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                event['title'],
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                event['description'],
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 15),
                              Row(
                                children: [
                                  const Icon(Icons.location_on, color: Colors.white70, size: 16),
                                  const SizedBox(width: 5),
                                  Text(
                                    event['location'],
                                    style: GoogleFonts.outfit(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
       floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add event logic for admin
        },
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
