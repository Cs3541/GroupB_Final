class InterviewTrack {
  final String title;
  final String file;
  final bool spoken;

  const InterviewTrack(this.title, this.file, {this.spoken = false});

  String get asset => 'assets/interview_audio/$file.mp3';

  static const catalog = [
    InterviewTrack('Steady Focus', 'steady_focus'),
    InterviewTrack('Clear Morning', 'clear_morning'),
    InterviewTrack('Before You Walk In', 'before_you_walk_in', spoken: true),
    InterviewTrack(
      'Reset Between Questions',
      'reset_between_questions',
      spoken: true,
    ),
  ];
}
