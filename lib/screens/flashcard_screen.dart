import 'dart:math';

import 'package:deutsch_flashcards/services/database_functions.dart';
import 'package:deutsch_flashcards/services/models.dart';
import 'package:deutsch_flashcards/widgets/commons.dart';
import 'package:flutter/material.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key, required this.category});
  final String category;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late Future<List> _futureWords;

  initState() {
    super.initState();
    _futureWords = DBService.getRecordsByCategory(widget.category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Shaders.blacks[0],
      appBar: AppBar(
        title: Txt(
          widget.category,
          color: Colors.white,
          size: 24,
          spacing: 2,
          weight: FontWeight.bold,
        ),
        centerTitle: true,
        backgroundColor: Shaders.pallete[3],
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: FutureBuilder(
        future: _futureWords,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            List data = List.from(snapshot.data!);
            data.shuffle();

            // return Txt(snapshot.data.toString(), color: Colors.white, size: 20);
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    SizedBox(height: 20),
                    for (int i = 0; i < snapshot.data!.length; i++)
                      FlashcardItem(
                        word: Word(
                          id: data[i]['id'],
                          word: data[i]['word'],
                          meaning: data[i]['meaning'],
                          usage: data[i]['usage'],
                          category: widget.category,
                        ),
                        onDelete: () {
                          setState(() {
                            _futureWords = DBService.getRecordsByCategory(
                              widget.category,
                            );
                          });
                        },
                      ),
                    SizedBox(height: 30),
                    // Txt('${snapshot.data![i]['word']}', color: Colors.white),
                  ],
                ),
              ),
            );
          }
          return Center(child: CircularProgressIndicator(color: Colors.white));
        },
      ),
      // floating action button to add a word to db
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Shaders.pallete[3],
        child: Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}

class FlashcardItem extends StatefulWidget {
  const FlashcardItem({super.key, required this.word, required this.onDelete});
  final Word word;
  final VoidCallback onDelete;

  @override
  State<FlashcardItem> createState() => _FlashcardItemState();
}

class _FlashcardItemState extends State<FlashcardItem> {
  bool isFlipped = false;
  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    return InkWell(
      onTap: () {
        setState(() {
          isFlipped = !isFlipped;
        });
      },
      onLongPress: () {
        // future fix: after deleting the flashcard it is not automatically removed from the list, something to do with setState maybe??
        showDialog(
          context: context,
          builder: (childContext) => AlertDialog(
            backgroundColor: Colors.white,
            title: Txt('Delete Flashcard?', color: Colors.black, size: 20),
            content: Txt(
              'Are you sure you want to delete the flashcard "${widget.word.word}"?',
              color: Colors.black,
              size: 16,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Txt('Cancel', color: Colors.blue, size: 16),
              ),
              TextButton(
                onPressed: () async {
                  await DBService.deleteWord(widget.word.id);
                  Navigator.pop(context);
                  widget.onDelete();
                },
                child: Txt('Delete', color: Colors.red, size: 16),
              ),
            ],
          ),
        );
        setState(() {});
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 15),
        height: height * 0.2,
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Txt(
              widget.word.word,
              color: Colors.white,
              weight: FontWeight.bold,
              size: isFlipped ? 20 : 24,
              spacing: 1,
            ),
            SizedBox(height: 10),
            (isFlipped)
                ? Txt(widget.word.meaning, color: Colors.white, size: 18)
                : SizedBox.shrink(),
            (isFlipped)
                ? Txt(
                    widget.word.usage,
                    color: Colors.white,
                    size: 16,
                    spacing: 1,
                  )
                : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
