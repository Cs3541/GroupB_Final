import 'package:flutter/services.dart';

import '../models/skill_investment_model.dart';
import 'csv_parser.dart';

class SkillInvestmentPresenter {
  static const assetPath = 'lib/CSV_Files/Future of Jobs AI Dataset sorted.csv';

  final AssetBundle _bundle;
  final CsvParser _parser;
  List<({String skill, int year, int openings, String country, String title})>
  _jobs = const [];

  SkillInvestmentPresenter({AssetBundle? bundle, CsvParser? parser})
    : _bundle = bundle ?? rootBundle,
      _parser = parser ?? CsvParser();

  List<int> get availableYears =>
      List.unmodifiable(_jobs.map((job) => job.year).toSet().toList()..sort());

  Future<void> load() async => loadCsv(await _bundle.loadString(assetPath));

  void loadCsv(String source) {
    final rows = _parser.parseCsv(source);
    if (rows.isEmpty) throw const FormatException('Missing jobs CSV header.');

    final header = rows.first
        .map(
          (cell) =>
              cell.toString().replaceFirst('\uFEFF', '').trim().toLowerCase(),
        )
        .toList();
    int column(String name) {
      final index = header.indexOf(name);
      if (index < 0) throw FormatException('Missing jobs CSV column: $name');
      return index;
    }

    final skill = column('primary_skill');
    final year = column('year');
    final openings = column('job_openings');
    final country = column('country');
    final title = column('job_title');
    final last = [
      skill,
      year,
      openings,
      country,
      title,
    ].reduce((a, b) => a > b ? a : b);
    _jobs = [
      for (final row in rows.skip(1))
        if (row.length > last && row[skill].toString().trim().isNotEmpty)
          if (int.tryParse(row[year].toString().trim())
              case final int parsedYear)
            if (int.tryParse(row[openings].toString().trim())
                case final int count when count >= 0)
              (
                skill: row[skill].toString().trim(),
                year: parsedYear,
                openings: count,
                country: row[country].toString().trim().toLowerCase(),
                title: row[title].toString().trim().toLowerCase(),
              ),
    ];
  }

  SkillInvestmentReport compare({
    int? year,
    String country = '',
    String jobTitle = '',
    DateTime? now,
  }) {
    final currentYear = (now ?? DateTime.now()).year;
    final years = availableYears.where((value) => value <= currentYear);
    final selectedYear = year ?? (years.isEmpty ? null : years.last);
    final region = country.trim().toLowerCase();
    final title = jobTitle.trim().toLowerCase();
    final totals = <String, SkillOpening>{};
    for (final job in _jobs) {
      if (job.year != selectedYear ||
          (region.isNotEmpty && job.country != region) ||
          !job.title.contains(title)) {
        continue;
      }
      final key = job.skill.toLowerCase();
      final previous = totals[key];
      totals[key] = SkillOpening(
        skill: previous?.skill ?? job.skill,
        openings: (previous?.openings ?? 0) + job.openings,
        listingCount: (previous?.listingCount ?? 0) + 1,
      );
    }

    final ranked = totals.values.toList()
      ..sort((a, b) {
        final demand = b.openings.compareTo(a.openings);
        return demand == 0
            ? a.skill.toLowerCase().compareTo(b.skill.toLowerCase())
            : demand;
      });
    return SkillInvestmentReport(year: selectedYear, skills: ranked);
  }
}
