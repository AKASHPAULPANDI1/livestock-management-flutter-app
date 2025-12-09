import 'package:flutter/material.dart';
import 'admin_dashboard.dart';
import 'animal_management_screen.dart';
import 'animal_health_screen.dart';
import 'animal_breeding_screen.dart';
import 'profile_screen.dart';
// Note: We need to import the new instruction screen
import 'capture_instructions_screen.dart'; 
import 'capture_screen_new.dart';
import 'analysis_screen.dart';
import 'reports_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String? _currentAnalysisDocId;

  void _navigateToAnalysis(String documentId) {
  // CRITICAL FIX: Ensure the HomeScreen widget is still in the tree
  if (!mounted) return;
  
  setState(() {
    _currentAnalysisDocId = documentId;
    _selectedIndex = 4; // Switch to the Analysis tab (Index 4)
  });
}
  @override
  Widget build(BuildContext context) {
    // DEFINING THE SCREENS LIST INSIDE BUILD ENSURES AnalysisScreen gets the ID.
    final List<Widget> screens = [
      const DashboardTab(),
      const AnimalHealthScreen(),
      const AnimalBreedingScreen(),
      // Index 3 (Capture Tab): Shows instructions first.
      CaptureInstructionsScreen(onNavigateToAnalysis: _navigateToAnalysis),
      // Index 4 (Analysis Tab): Passes the dynamically updated document ID.
      AnalysisScreen(documentId: _currentAnalysisDocId),
      const ReportsScreen(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1B5E6F),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.health_and_safety), label: 'Health'),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Breeding'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Capture'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Analysis'),
          BottomNavigationBarItem(icon: Icon(Icons.file_present), label: 'Reports'),
        ],
      ),
    );
  }
}

// ==============================================================================
// DASHBOARD TAB (Updated to use Instruction Screen)
// ==============================================================================

class DashboardTab extends StatefulWidget {
  const DashboardTab({Key? key}) : super(key: key);

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  final bool _isAdmin = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E6F),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.location_on, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButton<String>(
                value: 'Sarnal',
                isExpanded: true,
                dropdownColor: const Color(0xFF2563EB),
                items: ['Sarnal', 'Region 2', 'Region 3'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (newValue) {},
                underline: Container(),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AnimalManagementScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.assignment_outlined,
                    color: Color(0xFF1B5E6F),
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Dashboard',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E6F),
                      ),
                    ),
                  ),
                  DropdownButton<String>(
                    value: 'Overview',
                    items: ['Overview', 'Analytics'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {},
                    underline: Container(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
                childAspectRatio: 1.1,
                children: [
                  _buildStatCard(
                      '344', 'Total Animals\nRegistered', Colors.pink),
                  _buildStatCard(
                      '456', 'Total Owners\nRegistered', Colors.blue),
                  _buildStatCard('89', 'Analysis Done', Colors.teal),
                  _buildStatCard('156', 'Reports\nGenerated', Colors.orange),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Services',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E6F),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildServiceCard(
                          'Animal\nManagement',
                          Icons.assignment,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const AnimalManagementScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 15),
                        _buildServiceCard(
                          'Animal\nHealth',
                          Icons.health_and_safety,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const AnimalHealthScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 15),
                        _buildServiceCard(
                          'Animal\nBreeding',
                          Icons.pets,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const AnimalBreedingScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 15),
                        _buildServiceCard(
                          'Capture\nImages',
                          Icons.camera_alt,
                          () {
                            // FIX: Push the Instructions screen for consistency
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CaptureInstructionsScreen(
                                    // Dummy callback required by constructor
                                    onNavigateToAnalysis: (id) {}), 
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 15),
                        if (_isAdmin)
                          _buildServiceCard(
                            'Admin\nPanel',
                            Icons.admin_panel_settings,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AdminDashboard(),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String number, String label, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.show_chart, color: color, size: 24),
          const SizedBox(height: 10),
          Text(
            number,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: const Color(0xFF1B5E6F),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 40),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}