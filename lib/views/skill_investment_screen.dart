import 'package:flutter/material.dart';

import '../presenters/skill_investment_presenter.dart';

class SkillInvestmentScreen extends StatefulWidget {
  const SkillInvestmentScreen({super.key});

  @override
  State<SkillInvestmentScreen> createState() => _SkillInvestmentScreenState();
}

class _SkillInvestmentScreenState extends State<SkillInvestmentScreen> {
  final _presenter = SkillInvestmentPresenter();
  late Future<void> _loading = _presenter.load();
  int? _year;
  String _country = '';
  String _title = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skill Investment')),
      body: FutureBuilder<void>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => setState(() => _loading = _presenter.load()),
                child: const Text('Could not load jobs. Retry'),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final report = _presenter.compare(
            year: _year,
            country: _country,
            jobTitle: _title,
          );
          final leader = report.leader;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<int>(
                initialValue: report.year,
                decoration: const InputDecoration(labelText: 'Dataset year'),
                items: [
                  for (final year in _presenter.availableYears.reversed)
                    DropdownMenuItem(value: year, child: Text('$year')),
                ],
                onChanged: (year) => setState(() => _year = year),
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Country (optional)',
                ),
                onChanged: (value) => setState(() => _country = value),
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Job title contains (optional)',
                ),
                onChanged: (value) => setState(() => _title = value),
              ),
              const SizedBox(height: 16),
              if (leader == null)
                const Text('No openings match these filters.')
              else ...[
                Text(
                  'Top skill · ${leader.skill}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '${report.totalOpenings} openings in the selected dataset rows',
                ),
                const SizedBox(height: 8),
                for (final skill in report.skills)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(skill.skill),
                    subtitle: LinearProgressIndicator(
                      value: leader.openings == 0
                          ? 0
                          : skill.openings / leader.openings,
                    ),
                    trailing: Text('${skill.openings} openings'),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
