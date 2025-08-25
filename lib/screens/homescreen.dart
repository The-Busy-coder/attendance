import 'package:attendance/models/subject.dart';
import 'package:attendance/providers/subject_provider.dart';
import 'package:attendance/screens/addsubscreen.dart';
import 'package:attendance/screens/subjectscreen.dart';
import 'package:attendance/widgets/attendancesummarycard.dart';
import 'package:attendance/widgets/subjectcard.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load subjects when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SubjectProvider>(context, listen: false).fetchSubjects();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<SubjectProvider>(context, listen: false)
                  .refreshSubjects();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data refreshed')),
              );
            },
          ),
        ],
      ),
      body: Consumer<SubjectProvider>(
        builder: (context, subjectProvider, child) {
          if (subjectProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (subjectProvider.subjects.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.menu_book,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No subjects added yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add your first subject to start tracking attendance',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddSubjectScreen(
                            subject: null,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Subject'),
                  ),
                ],
              ),
            );
          }

          // Calculate overall attendance
          int totalAttended = 0;
          int totalClasses = 0;
          for (var subject in subjectProvider.subjects) {
            totalAttended += subject.attendedClasses;
            totalClasses += subject.totalClasses;
          }

          double overallPercentage =
              totalClasses > 0 ? (totalAttended / totalClasses) * 100 : 0.0;

          return RefreshIndicator(
            onRefresh: () => subjectProvider.refreshSubjects(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Overall attendance summary
                AttendanceSummaryCard(
                  title: 'Overall Attendance',
                  attendedClasses: totalAttended,
                  totalClasses: totalClasses,
                  percentage: overallPercentage,
                ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Your Subjects',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddSubjectScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add'),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // List of subjects
                ...subjectProvider.subjects.map((subject) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SubjectCard(
                      subject: subject,
                      onTap: () => _navigateToSubjectScreen(subject),
                    ),
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }

  void _navigateToSubjectScreen(Subject subject) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SubjectScreen(subject: subject),
      ),
    );
  }
}
