class SkillOpening {
  final String skill;
  final int openings;
  final int listingCount;

  const SkillOpening({
    required this.skill,
    required this.openings,
    required this.listingCount,
  });
}

class SkillInvestmentReport {
  final int? year;
  final List<SkillOpening> skills;
  final int totalOpenings;

  SkillInvestmentReport({
    required this.year,
    required Iterable<SkillOpening> skills,
  }) : skills = List.unmodifiable(skills),
       totalOpenings = skills.fold(0, (total, skill) => total + skill.openings);

  SkillOpening? get leader => skills.isEmpty ? null : skills.first;
}
