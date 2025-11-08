import 'package:flutter/material.dart';

void main() => runApp(const FlashcardApp());

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz 3 - Flashcards',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const FlashcardHome(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class FlashcardHome extends StatefulWidget {
  const FlashcardHome({super.key});

  @override
  State<FlashcardHome> createState() => _FlashcardHomeState();
}

class _FlashcardHomeState extends State<FlashcardHome> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  List<Map<String, String>> flashcards = [
    {'question': 'What is Flutter?', 'answer': 'A UI toolkit by Google.'},
    {'question': 'What is a Widget?', 'answer': 'Building block of Flutter UI.'},
    {'question': 'What is Dart?', 'answer': 'Programming language for Flutter.'},
  ];

  int learnedCount = 0;

  Future<void> _refreshList() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      flashcards = [
        {'question': 'What is State?', 'answer': 'Data that changes over time.'},
        {'question': 'What is a Future?', 'answer': 'Represents async data.'},
        {'question': 'What is setState?', 'answer': 'Rebuilds UI when state changes.'},
      ];
      learnedCount = 0;
    });
  }

  void _addNewQuestion() {
    final newCard = {
      'question': 'New Question #${flashcards.length + 1}',
      'answer': 'Answer for new question.'
    };
    flashcards.insert(0, newCard);
    _listKey.currentState?.insertItem(0,
        duration: const Duration(milliseconds: 400));
  }

  void _markAsLearned(int index) {
    final removedItem = flashcards[index];
    flashcards.removeAt(index);
    learnedCount++;
    _listKey.currentState?.removeItem(
      index,
          (context, animation) => _buildCard(removedItem, index, animation),
      duration: const Duration(milliseconds: 400),
    );
  }

  Widget _buildCard(Map<String, String> card, int index, Animation<double> animation) {
    bool showAnswer = false;

    return SizeTransition(
      sizeFactor: animation,
      child: StatefulBuilder(
        builder: (context, setInnerState) => Dismissible(
          key: ValueKey(card['question']),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.green,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.check, color: Colors.white),
          ),
          onDismissed: (_) => _markAsLearned(index),
          child: Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ListTile(
              title: Text(
                showAnswer ? card['answer']! : card['question']!,
                style: const TextStyle(fontSize: 18),
              ),
              onTap: () {
                setInnerState(() {
                  showAnswer = !showAnswer;
                });
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refreshList,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              expandedHeight: 120,
              flexibleSpace: FlexibleSpaceBar(
                title: Text('Learned: $learnedCount of ${flashcards.length + learnedCount}'),
                background: Container(color: Colors.indigo),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedList(
                key: _listKey,
                initialItemCount: flashcards.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index, animation) =>
                    _buildCard(flashcards[index], index, animation),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewQuestion,
        child: const Icon(Icons.add),
      ),
    );
  }
}
