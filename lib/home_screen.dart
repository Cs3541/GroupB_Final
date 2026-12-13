
import 'package:flutter/material.dart';
import 'views/job_search_screen.dart';
import 'views/job_data_screen.dart';
import 'views/ai_risk_analysis.dart';
import 'views/career_insights_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'B Team Final Project',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 24),

                // Teammate's Job Search feature
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const JobSearchScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.note),
                  label: const Text('Search for jobs'),
                ),

                const SizedBox(height: 16),

                // AI Career Search feature
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const JobDataScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.work),
                  label: const Text('AI Career Search'),
                ),

                const SizedBox(height: 16),

                // AI Risk Analysis feature
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AIRiskAnalysis(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('AI Risk Analysis'),
                ),

                const SizedBox(height: 16),

                // Career Insights feature
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CareerInsightsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.insights),
                  label: const Text('Career Insights'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
