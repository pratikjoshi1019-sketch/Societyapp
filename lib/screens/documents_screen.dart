import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:society_app/db/database_helper.dart';

import 'package:society_app/widgets/app_drawer.dart';
import 'package:society_app/widgets/empty_state_widget.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  List<Map<String, dynamic>> _documents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDocuments();
  }

  Future<void> _fetchDocuments() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> maps = await db.query('documents');
      if (maps.isEmpty) {
        await db.insert('documents', {
          'title': 'Society By-Laws',
          'type': 'pdf',
          'url': 'https://example.com/bylaws.pdf'
        });
        await db.insert('documents', {
          'title': 'AGM Meeting Minutes 2022',
          'type': 'doc',
          'url': 'https://example.com/agm22.doc'
        });
        await db.insert('documents', {
          'title': 'Construction Guidelines',
          'type': 'pdf',
          'url': 'https://example.com/construction.pdf'
        });
        _fetchDocuments();
      } else {
        if (mounted) {
          setState(() {
            _documents = maps;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error fetching documents: $e');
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
        title: Text('Documents', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _documents.isEmpty
              ? const EmptyStateWidget(
                  title: 'No Documents',
                  message: 'No documents uploaded yet.',
                  icon: Icons.folder_off_outlined,
                )
              : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 0.8,
              ),
              itemCount: _documents.length,
              itemBuilder: (context, index) {
                final doc = _documents[index];
                return FadeIn(
                  duration: Duration(milliseconds: 500 + (index * 100)),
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          doc['type'] == 'pdf' ? Icons.picture_as_pdf : Icons.description,
                          size: 50,
                          color: doc['type'] == 'pdf' ? Colors.redAccent : Colors.blueAccent,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          doc['title'],
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.1),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            minimumSize: const Size(0, 30),
                          ),
                          child: const Text('View'),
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
