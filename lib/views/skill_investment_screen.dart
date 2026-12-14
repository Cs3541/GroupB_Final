import 'package:flutter/material.dart';

import '../models/skill_investment_model.dart';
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
  bool _showYearOverYear = false;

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
          final earlierYears = _presenter.availableYears.where(
            (year) => report.year != null && year < report.year!,
          );
          final earlierYear = earlierYears.lastOrNull;
          final earlierReport = _showYearOverYear && earlierYear != null
              ? _presenter.compare(
                  year: earlierYear,
                  country: _country,
                  jobTitle: _title,
                )
              : null;
          final earlierOpenings = {
            for (final skill in earlierReport?.skills ?? <SkillOpening>[])
              skill.skill.toLowerCase(): skill.openings,
          };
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
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Compare with an earlier year'),
                subtitle: Text(
                  earlierYear == null
                      ? 'No earlier dataset year'
                      : 'Compare with $earlierYear using the same filters',
                ),
                value: _showYearOverYear && earlierYear != null,
                onChanged: earlierYear == null
                    ? null
                    : (value) => setState(() => _showYearOverYear = value),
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
                if (earlierReport != null && earlierOpenings.isEmpty)
                  Text('No matching rows in ${earlierReport.year}.'),
                const SizedBox(height: 8),
                for (final skill in report.skills)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(skill.skill),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LinearProgressIndicator(
                          value: leader.openings == 0
                              ? 0
                              : skill.openings / leader.openings,
                        ),
                        if (earlierOpenings.isNotEmpty)
                          Text(
                            _openingChange(
                              skill.openings,
                              earlierOpenings[skill.skill.toLowerCase()],
                            ),
                          ),
                      ],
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

  String _openingChange(int current, int? previous) {
    if (previous == null) return 'No earlier matching rows for this skill';
    final change = current - previous;
    if (change == 0) return 'No change in openings';
    return '${change > 0 ? '+' : ''}$change openings';
  }
}
