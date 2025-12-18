import 'dart:io';
import 'dart:math';

import 'package:deutsch_flashcards/screens/flashcard_screen.dart';
import 'package:deutsch_flashcards/services/auth.dart';
import 'package:deutsch_flashcards/services/backup_service.dart';
import 'package:deutsch_flashcards/services/database_functions.dart';
import 'package:deutsch_flashcards/services/models.dart';
import 'package:deutsch_flashcards/widgets/commons.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key, required this.userData});
  final userData;

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  List<String> categories = [];

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    final result = await DBService.getDistinctCategories();
    setState(() {
      categories = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    print(categories);

    return Scaffold(
      backgroundColor: Shaders.blacks[0],
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Dialog(
          insetPadding: EdgeInsets.all(0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                Txt('Options', size: 24, weight: FontWeight.bold, spacing: 2),
                SizedBox(height: 20),

                // Logout
                InkWell(
                  onTap: () {
                    AuthHandler().signOut();
                  },

                  child: Container(
                    child: Row(
                      children: [
                        Icon(Icons.logout_rounded),
                        Txt(
                          "  Logout",
                          size: 16,
                          weight: FontWeight.bold,
                          spacing: 2,
                        ),
                      ],
                    ),
                  ),
                ),

                // Import Excel File
                SizedBox(height: 20),
                InkWell(
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['xlsx'],
                    );
                    print(result);
                    Navigator.pop(context);

                    if (result != null) {
                      final file = File(result.files.single.path!);

                      await ExcelService().importExcel(file);

                      print("Excel imported successfully!");
                    }

                    setState(() {
                      loadCategories();
                    });
                  },

                  child: Container(
                    child: Row(
                      children: [
                        Icon(Icons.file_copy_rounded),
                        Txt(
                          "  Import Excel File",
                          size: 16,
                          weight: FontWeight.bold,
                          spacing: 2,
                        ),
                      ],
                    ),
                  ),
                ),

                // Backup to Firestore
                SizedBox(height: 20),
                InkWell(
                  onTap: () async {
                    BackupService.backupToFirestore(widget.userData.email);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Backup will complete in the background'),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  },

                  child: Container(
                    child: Row(
                      children: [
                        Icon(Icons.cloud_upload_rounded, color: Colors.green),
                        Txt(
                          "  Backup to Cloud",
                          size: 16,
                          weight: FontWeight.bold,
                          spacing: 2,
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                ),

                // Restore from Firestore
                SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    BackupService.restoreFromFirestore(widget.userData.email);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Backup will restore in the background'),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  },

                  child: Container(
                    child: Row(
                      children: [
                        Icon(
                          Icons.cloud_download_rounded,
                          color: const Color(0xFFD58001),
                        ),
                        Txt(
                          "  Restore from Cloud",
                          size: 16,
                          weight: FontWeight.bold,
                          spacing: 2,
                          color: const Color(0xFFD58001),
                        ),
                      ],
                    ),
                  ),
                ),

                // Delete All Records
                SizedBox(height: 20),
                InkWell(
                  onTap: () async {
                    await DBService.deleteAllRecords();
                    print('all records deleted from the sql');
                    Navigator.pop(context);
                    setState(() {
                      categories = [];
                    });
                  },

                  child: Container(
                    child: Row(
                      children: [
                        Icon(Icons.delete_forever, color: Colors.red),
                        Txt(
                          "  Delete All Records",
                          size: 16,
                          weight: FontWeight.bold,
                          spacing: 2,
                          color: Colors.red,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      appBar: AppBar(
        title: Txt(
          'Flashcards',
          color: Colors.white,
          size: 24,
          spacing: 2,
          weight: FontWeight.bold,
        ),
        centerTitle: true,
        backgroundColor: Shaders.pallete[3],

        // code for drawer
        leading: Builder(
          builder: (context) {
            return IconButton(
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              icon: Icon(Icons.menu_rounded, color: Colors.white),
            );
          },
        ),
      ),

      body: (categories.isEmpty)
          ? Center(
              child: Txt(
                'No records yet. Import an excel file!',
                color: Colors.white,
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(30, 0, 30, 0),
                child: Column(
                  children: [
                    SizedBox(height: 20),
                    for (int i = 0; i < categories.length; i++)
                      CategoryTile(category: categories[i]),
                    SizedBox(height: 30),
                  ],
                ),
              ),
            ),

      // floatingActionButton: InkWell(
      //   onTap: () async {
      //     final result = await FilePicker.platform.pickFiles(
      //       type: FileType.custom,
      //       allowedExtensions: ['xlsx'],
      //     );
      //     print(result);
      //     if (result != null) {
      //       final file = File(result.files.single.path!);
      //       await ExcelService().importExcel(file);
      //       print("Excel imported successfully!");
      //     }
      //   },
      //   child: Container(
      //     padding: EdgeInsets.all(15),
      //     decoration: BoxDecoration(
      //       borderRadius: BorderRadius.circular(10),
      //       color: Colors.deepPurple,
      //     ),
      //     child: Icon(Icons.add, color: Colors.white),
      //   ),
      // ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  CategoryTile({super.key, required this.category, this.color});
  final String category;
  Color? color = Colors.white;

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FlashcardScreen(category: category),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 20),
        height: height * 0.15,
        width: double.infinity,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: const Color(0x3EFFFFFF),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
          borderRadius: BorderRadius.circular(10),
          color: Shaders.pallete[Random().nextInt(Shaders.pallete.length)],
        ),
        child: Stack(
          children: [
            Center(
              child: Txt(
                category,
                color: Colors.white,
                weight: FontWeight.bold,
                size: 21,
                spacing: 1,
              ),
            ),
            Positioned(
              top: -15,
              left: 5,
              child: Shaders().getRandomCustomIcon(
                size: 70 + Random().nextInt(100 - 70),
              ),
            ),
            Positioned(
              bottom: -10,
              right: -10,
              child: Shaders().getRandomCustomIcon(
                size: 70 + Random().nextInt(90 - 70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
