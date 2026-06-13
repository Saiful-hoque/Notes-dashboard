import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GenuineCinematicNotes(),
    );
  }
}

class GenuineCinematicNotes extends StatefulWidget {
  const GenuineCinematicNotes({super.key});

  @override
  State<GenuineCinematicNotes> createState() => _GenuineCinematicNotesState();
}

class _GenuineCinematicNotesState extends State<GenuineCinematicNotes>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  late Animation<double> _dotSequence;      
  late Animation<double> _morphToCard;     
  late Animation<double> _dashboardReveal; 
  late Animation<double> _topBarSquish;    

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 3800),
      vsync: this,
    );

    _dotSequence = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.25, curve: Curves.easeInOut),
      ),
    );

    _morphToCard = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.50, curve: Curves.elasticOut),
      ),
    );

    _dashboardReveal = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.85, curve: Curves.fastOutSlowIn),
      ),
    );

    _topBarSquish = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.80, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              if (_controller.value > 0.50)
                Opacity(
                  opacity: _dashboardReveal.value,
                  child: Transform.translate(
                    offset: Offset(0, 120 * (1 - _dashboardReveal.value) + 100),
                    child: const NotesDashboardContent(),
                  ),
                ),
              Positioned(
                top: _topBarSquish.value == 0 
                    ? MediaQuery.of(context).size.height / 2 - 100
                    : 20, 
                left: 0,
                right: 0,
                child: Center(
                  child: _controller.value < 0.25
                      ? _buildLiquidDots() 
                      : _buildMorphedShape(), 
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLiquidDots() {
    double progress = _dotSequence.value;
    return SizedBox(
      width: 200,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: Offset(-50 * (1 - progress), 0),
            child: Container(width: 20, height: 20, decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle)),
          ),
          Container(
            width: 20 + (progress * 15),
            height: 20 + (progress * 15),
            decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
          ),
          Transform.translate(
            offset: Offset(50 * (1 - progress), 0),
            child: Container(width: 20, height: 20, decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle)),
          ),
        ],
      ),
    );
  }

  Widget _buildMorphedShape() {
    double cardProgress = _morphToCard.value;
    double squishProgress = _topBarSquish.value;

    
    double size = 130 * cardProgress; 
    if (squishProgress > 0) {
      size = 130 - (squishProgress * 45); 
    }

    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: size * 0.85,
        height: size * 0.85,
        decoration: const BoxDecoration(
          color: Color(0xFF6E6E6E), 
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Container(
          width: size * 0.65,
          height: size * 0.65,
          decoration: const BoxDecoration(
            color: Color(0xFFB5B5B5), 
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Container(
            width: size * 0.40,
            height: size * 0.40,
            decoration: const BoxDecoration(
              color: Colors.white, 
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}


class NotesDashboardContent extends StatelessWidget {
  const NotesDashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    
    final List<Map<String, String>> notes = [
      {'title': 'Shopping List', 'body': 'Milk\nEggs\nBread\nCoffee\nCheese'},
      {'title': 'Ideas', 'body': 'Build a Windows launcher with AI-powered actions and plugin support.'},
      {'title': 'Flutter Tips', 'body': 'Use const constructors whenever possible. Extract reusable widgets and avoid rebuilding unnecessarily.'},
      {'title': 'Meeting Notes', 'body': 'Discuss roadmap, marketing strategy, onboarding improvements, and launch timeline.'},
      {'title': 'Project Goals', 'body': '• Reach 1000 users\n• Launch website\n• Create demo videos\n• Collect feedback\n• Add cloud sync'},
      {'title': 'Quick Reminder', 'body': 'Call dentist tomorrow.'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // All Notes Header
          Row(
            children: const [
              Icon(Icons.insert_drive_file_rounded, color: Colors.black87, size: 28),
              SizedBox(width: 10),
              Text(
                'All Notes',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.black),
              ),
            ],
          ),
          const SizedBox(height: 25),
          
          
          Expanded(
            child: MasonryGridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              itemCount: notes.length,
              itemBuilder: (context, index) {
                return _noteCard(notes[index]['title']!, notes[index]['body']!);
              },
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _noteCard(String title, String body) {
    return Container(
      padding: const EdgeInsets.all(22), 
      decoration: BoxDecoration(
        color: Colors.black, 
        borderRadius: BorderRadius.circular(35), 
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title, 
            style: const TextStyle(
              color: Colors.white, 
              fontSize: 18, 
              fontWeight: FontWeight.bold
            )
          ),
          const SizedBox(height: 12),
          Text(
            body,
            style: TextStyle(
              color: Colors.white.withOpacity(0.55), 
              fontSize: 14, 
              height: 1.4
            ),
          ),
        ],
      ),
    );
  }
}