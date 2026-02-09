import 'package:flutter/material.dart';
import 'profile_screen.dart';
import 'projects_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Demo state for interactivity
  bool _isLiked = false;

  final List<String> _heroImages = [
    'https://picsum.photos/seed/1/800/400',
    'https://picsum.photos/seed/2/800/400',
    'https://picsum.photos/seed/3/800/400',
    'https://picsum.photos/seed/4/800/400',
  ];

  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isLiked ? 'You liked the content!' : 'Like removed'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Think Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Slider Section
            SizedBox(
              height: 200,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _heroImages.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.grey.shade300,
                      boxShadow: [
                         BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      image: DecorationImage(
                        image: NetworkImage(_heroImages[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            
            // Grid of Actions
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  _buildActionCard(Icons.analytics_outlined, 'Analytics', Colors.blue.shade100, Colors.blue),
                  _buildActionCard(
                    Icons.folder_open_outlined, 
                    'Projects', 
                    Colors.orange.shade100, 
                    Colors.orange,
                    onTap: () {
                       Navigator.of(context).push(
                         MaterialPageRoute(builder: (context) => const ProjectsScreen()),
                       );
                    }
                  ),
                  _buildActionCard(Icons.settings_outlined, 'Settings', Colors.green.shade100, Colors.green),
                  _buildActionCard(Icons.help_outline, 'Help', Colors.pink.shade100, Colors.pink),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.notifications), label: 'Updates'),
        ],
      ),
    );
  }

  Widget _buildActionCard(IconData icon, String label, Color bgColor, Color iconColor, {VoidCallback? onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap ?? () {},
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: iconColor),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
