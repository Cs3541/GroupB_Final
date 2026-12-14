import 'package:flutter/material.dart';
import '../home_screen.dart';
import 'job_trends_screen.dart';
import 'city_comp_screen.dart';
import 'career_goal_screen.dart';
import 'profile_screen.dart';
import 'skill_investment_screen.dart';
import 'interview_audio_screen.dart';
import 'calendar_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = <Widget>[
    const HomeScreen(),
    const CityCompScreen(),
    const AssignmentListScreen(),
    const CareerGoalScreen(),
    ProfileScreen(),
    const SkillInvestmentScreen(),
    const InterviewAudioScreen(),
    const CalendarScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'City Comparison',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Job Trends',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder),
            label: 'Career Goals',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Skills',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.headphones),
            label: 'Interview Audio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Calendar',
          ),
        ],
      ),
    );
  }
}