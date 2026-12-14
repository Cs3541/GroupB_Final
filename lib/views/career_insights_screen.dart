
import 'package:flutter/material.dart';

import '../presenters/career_insights_presenter.dart';

class CareerInsightsScreen extends StatefulWidget {
  const CareerInsightsScreen({super.key});

  @override
  State<CareerInsightsScreen> createState() =>
      _CareerInsightsScreenState();
}

class _CareerInsightsScreenState extends State<CareerInsightsScreen> {
  final CareerInsightsPresenter _presenter =
      CareerInsightsPresenter();

  late Future<CareerInsightsData> _insightsFuture;

  @override
  void initState() {
    super.initState();
    _insightsFuture = _presenter.loadInsights();
  }

  void _reload() {
    setState(() {
      _insightsFuture = _presenter.loadInsights();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Insights'),
        actions: [
          IconButton(
            onPressed: _reload,
            tooltip: 'Reload datasets',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<CareerInsightsData>(
        future: _insightsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return _ErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }

          final data = snapshot.data;

          if (data == null) {
            return const Center(
              child: Text('No career data was loaded.'),
            );
          }

          return _InsightsContent(data: data);
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42),
            const SizedBox(height: 12),
            const Text(
              'Career Insights could not load the CSV files.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightsContent extends StatelessWidget {
  final CareerInsightsData data;

  const _InsightsContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final hasAiData = data.aiJobs.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'AI Career Dataset',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _MetricCard(
              label: 'Total AI job records',
              value: data.aiJobs.length.toString(),
              icon: Icons.work_outline,
            ),
            _MetricCard(
              label: 'Average AI risk score',
              value: _aiMetric(data.averageAiRisk, hasAiData),
              icon: Icons.warning_amber,
            ),
            _MetricCard(
              label: 'Average monthly salary',
              value: _aiMetric(
                data.averageAiSalary,
                hasAiData,
                number: true,
              ),
              icon: Icons.payments_outlined,
            ),
            _MetricCard(
              label: 'Average skill demand',
              value: _aiMetric(data.averageSkillDemand, hasAiData),
              icon: Icons.trending_up,
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          'Salary is shown in the units provided by the AI dataset. '
          'The dataset salary values are monthly.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),

        const SizedBox(height: 24),

        _SectionTitle('Relationships in the AI dataset'),

        const Text(
          'Correlation ranges from -1 to +1. A value near +1 means '
          'two values tend to increase together. A value near -1 '
          'means one tends to decrease as the other increases. '
          'Correlation does not prove that one value causes the other.',
        ),

        const SizedBox(height: 12),

        if (hasAiData && data.correlations.isNotEmpty)
          ...data.correlations.map(
            (item) => _CorrelationTile(item: item),
          )
        else
          const Text('No usable correlation data is available.'),

        const SizedBox(height: 24),

        _SectionTitle('Average AI risk by experience level'),

        const Text(
          'Compare the average AI risk score for entry, mid, senior, '
          'and executive-level jobs.',
          style: TextStyle(color: Colors.black54),
        ),

        const SizedBox(height: 8),

        _BarList(
          values: _orderedValues(
            data.averageRiskByExperience(),
            ['Entry', 'Mid', 'Senior', 'Executive'],
          ),
        ),

        const SizedBox(height: 24),

        _SectionTitle('Average salary by AI risk category'),

        const Text(
          'Compare monthly salary across low, medium, and high AI-risk jobs.',
          style: TextStyle(color: Colors.black54),
        ),

        const SizedBox(height: 8),

        _BarList(
          values: _orderedValues(
            data.averageSalaryByRisk(),
            ['Low Risk', 'Medium Risk', 'High Risk'],
          ),
          valueFormatter: _formatNumber,
        ),

        const SizedBox(height: 24),

        _SectionTitle('Number of jobs by skill demand score'),

        const Text(
          'This chart counts how many jobs have skill demand scores '
          'in each range.',
          style: TextStyle(color: Colors.black54),
        ),

        const SizedBox(height: 8),

        _BarList(
          values: data.skillDemandCountsByRange(),
          valueFormatter: (value) => value.toInt().toString(),
        ),

        const Divider(height: 36),

        const Text(
          'Software Engineer Job Listings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _MetricCard(
              label: 'Listings',
              value: data.softwareListings.length.toString(),
              icon: Icons.list_alt,
            ),
            _MetricCard(
              label: 'Companies',
              value: data.listingsByCompany().length.toString(),
              icon: Icons.business,
            ),
            _MetricCard(
              label: 'Average company score',
              value: data.averageCompanyScore == 0
                  ? 'N/A'
                  : data.averageCompanyScore.toStringAsFixed(1),
              icon: Icons.star_outline,
            ),
            _MetricCard(
              label: 'Average listed salary',
              value: data.averageSoftwareSalary == 0
                  ? 'N/A'
                  : _formatNumber(data.averageSoftwareSalary),
              icon: Icons.payments_outlined,
            ),
          ],
        ),

        const SizedBox(height: 24),

        _SectionTitle('Listings by company'),

        _BarList(
          values: _topCompanies(data.listingsByCompany()),
          valueFormatter: (value) => value.toInt().toString(),
        ),

        const SizedBox(height: 12),

        const Text(
          'Salary and company-score statistics are calculated only '
          'when those values are available in the software-engineering '
          'CSV. Listing counts are grouped by company.',
          style: TextStyle(color: Colors.black54),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  static String _aiMetric(
    double value,
    bool hasData, {
    bool number = false,
  }) {
    if (!hasData || !value.isFinite || value == 0) {
      return 'N/A';
    }

    return number ? _formatNumber(value) : value.toStringAsFixed(1);
  }

  static Map<String, double> _orderedValues(
    Map<String, double> values,
    List<String> preferredOrder,
  ) {
    final result = <String, double>{};

    for (final category in preferredOrder) {
      final match = values.entries.where(
        (entry) =>
            entry.key.toLowerCase() == category.toLowerCase(),
      );

      if (match.isNotEmpty) {
        result[match.first.key] = match.first.value;
      }
    }

    for (final entry in values.entries) {
      if (!result.containsKey(entry.key)) {
        result[entry.key] = entry.value;
      }
    }

    return result;
  }

  static Map<String, double> _topCompanies(
      Map<String, int> counts) {
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      for (final entry in entries.take(8))
        entry.key: entry.value.toDouble(),
    };
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 155,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _CorrelationTile extends StatelessWidget {
  final CorrelationResult item;

  const _CorrelationTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final value = item.value;

    if (value == null || !value.isFinite) {
      return const SizedBox.shrink();
    }

    final strength = value.abs() >= 0.7
        ? 'Strong'
        : value.abs() >= 0.4
            ? 'Moderate'
            : value.abs() >= 0.2
                ? 'Weak'
                : 'Very weak';

    final direction = value >= 0 ? 'positive' : 'negative';

    return Card(
      child: ListTile(
        title: Text(item.label),
        subtitle: Text('$strength $direction relationship'),
        trailing: Text(
          value.toStringAsFixed(2),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _BarList extends StatelessWidget {
  final Map<String, double> values;
  final String Function(double)? valueFormatter;

  const _BarList({
    required this.values,
    this.valueFormatter,
  });

  @override
  Widget build(BuildContext context) {
    final usableValues = values.entries
        .where((entry) =>
            entry.value.isFinite && entry.value > 0)
        .toList();

    if (usableValues.isEmpty) {
      return const Text(
        'No usable values are available for this comparison.',
      );
    }

    final maxValue = usableValues.fold<double>(
      0,
      (current, entry) =>
          entry.value > current ? entry.value : current,
    );

    return Column(
      children: usableValues.map((entry) {
        final fraction = entry.value / maxValue;

        final shownValue = valueFormatter?.call(entry.value) ??
            entry.value.toStringAsFixed(1);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(entry.key)),
                  const SizedBox(width: 8),
                  Text(
                    shownValue,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              LinearProgressIndicator(
                value: fraction.clamp(0.0, 1.0),
                minHeight: 10,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

String _formatNumber(double value) {
  return value.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      );
}
