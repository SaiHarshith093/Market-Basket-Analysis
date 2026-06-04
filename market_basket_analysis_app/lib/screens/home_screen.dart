import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/app_state.dart';
import '../services/api_service.dart';
import '../constants/app_constants.dart';
import '../widgets/analytics_card.dart';
import '../widgets/quick_action_card.dart';
import 'upload_screen.dart';
import 'analytics_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Initialize API service
    ApiService().initialize();
    
    // Wait for the first frame to complete
    await Future.delayed(const Duration(milliseconds: 100));
    
    if (mounted) {
      // Initialize app state
      await Provider.of<AppState>(context, listen: false).initialize();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          if (appState.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  _buildAnalyticsOverview(context, appState),
                  const SizedBox(height: 24),
                  _buildQuickActions(context),
                  const SizedBox(height: 24),
                  _buildRecentAnalyses(context, appState),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const UploadScreen()),
          );
        },
        backgroundColor: const Color(AppConstants.primaryColor),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context, 0),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);
    final date = DateFormat('MMM dd, yyyy').format(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting, ${_getUserName(context)}!',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              date,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnalyticsOverview(BuildContext context, AppState appState) {
    final overview = appState.analyticsOverview;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Analytics Overview',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AnalyticsCard(
                title: 'Total Analyses',
                value: '${overview['total_analyses'] ?? 0}',
                icon: Icons.analytics,
                color: const Color(AppConstants.primaryColor),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AnalyticsCard(
                title: 'Recent Insights',
                value: '${overview['recent_insights'] ?? 0}',
                icon: Icons.insights,
                color: const Color(AppConstants.secondaryColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AnalyticsCard(
          title: 'Top Association',
          value: overview['top_association'] ?? 'No associations yet',
          icon: Icons.trending_up,
          color: const Color(AppConstants.accentColor),
          isWide: true,
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        QuickActionCard(
          title: 'Upload New Data',
          description: 'Analyze transaction files for insights',
          icon: Icons.upload_file,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const UploadScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        QuickActionCard(
          title: 'View All Analyses',
          description: 'Browse your complete analysis history',
          icon: Icons.history,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        QuickActionCard(
          title: 'Analytics Dashboard',
          description: 'View detailed analytics and charts',
          icon: Icons.dashboard,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentAnalyses(BuildContext context, AppState appState) {
    final recentAnalyses = appState.analysisHistory.take(3).toList();
    
    if (recentAnalyses.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Analyses',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...recentAnalyses.map((analysis) => Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.analytics, color: Color(AppConstants.primaryColor)),
            title: Text(analysis.fileName),
            subtitle: Text(
              '${analysis.totalTransactions} transactions • ${analysis.rules.length} rules',
            ),
            trailing: Text(
              DateFormat('MMM dd').format(analysis.createdAt),
              style: const TextStyle(color: Colors.grey),
            ),
            onTap: () {
              // Navigate to analysis details
            },
          ),
        )),
      ],
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, int currentIndex) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(AppConstants.primaryColor),
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.upload),
          label: 'Upload',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history),
          label: 'History',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            // Already on home
            break;
          case 1:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const UploadScreen()),
            );
            break;
          case 2:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            );
            break;
          case 3:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
            break;
        }
      },
    );
  }

  String _getGreeting(int hour) {
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getUserName(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    return appState.currentUser?.name ?? 'User';
  }
}
