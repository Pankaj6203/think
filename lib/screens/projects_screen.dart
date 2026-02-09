import 'package:flutter/material.dart';
import 'calculator_screen.dart';
import 'ludo_screen.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildImageCard(
              context,
              'Ludo King', 
              'https://images.unsplash.com/photo-1610890716171-6b1bb98a7f31?auto=format&fit=crop&w=500&q=60',
              () {
                 Navigator.of(context).push(
                   MaterialPageRoute(builder: (context) => const LudoScreen()),
                 );
              }
            ),
            _buildImageCard(
              context,
              'Calculator', 
              'https://images.unsplash.com/photo-1594917789437-d9b896947eb6?auto=format&fit=crop&w=500&q=60',
              () {
                 Navigator.of(context).push(
                   MaterialPageRoute(builder: (context) => const CalculatorScreen()),
                 );
              }
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard(BuildContext context, String label, String imageUrl, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
           BoxShadow(
             color: Colors.black.withOpacity(0.05),
             blurRadius: 10,
             offset: const Offset(0, 4),
           ),
        ],
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.3), 
            BlendMode.darken
          ),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
                shadows: [
                  Shadow(
                    offset: Offset(0, 2),
                    blurRadius: 4.0,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
