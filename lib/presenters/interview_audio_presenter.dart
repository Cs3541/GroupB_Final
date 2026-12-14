import 'package:just_audio/just_audio.dart';

import '../models/interview_track.dart';

class InterviewAudioPresenter {
  final _player = AudioPlayer();
  InterviewTrack? selected;
  bool warmingUp = false;
  bool loading = false;
  bool _disposed = false;

  Stream<PlayerState> get states => _player.playerStateStream;
  Stream<PlayerException> get errors => _player.errorStream;
  PlayerState get state => _player.playerState;
  Stream<int?> get trackIndices => _player.currentIndexStream;
  int? get trackIndex => _player.currentIndex;

  static final warmup = List<InterviewTrack>.unmodifiable([
    InterviewTrack.catalog.firstWhere((track) => !track.spoken),
    InterviewTrack.catalog.firstWhere((track) => track.spoken),
  ]);

  Future<void> toggleWarmup() async {
    if (loading || _disposed) return;
    loading = true;
    try {
      if (!warmingUp) {
        selected = null;
        await _player.pause();
        await _player.setAudioSources([
          for (final track in warmup) AudioSource.asset(track.asset),
        ]);
        if (_disposed) return;
        warmingUp = true;
      } else if (_player.processingState == ProcessingState.completed) {
        await _player.seek(Duration.zero, index: 0);
      } else if (_player.playing) {
        await _player.pause();
        return;
      }
    } finally {
      loading = false;
    }
    if (!_disposed) await _player.play();
  }

  Future<void> toggle(InterviewTrack track) async {
    if (loading || _disposed) return;
    loading = true;
    try {
      if (warmingUp || selected != track) {
        warmingUp = false;
        selected = null;
        await _player.pause();
        await _player.setAsset(track.asset);
        if (_disposed) return;
        selected = track;
      } else if (_player.processingState == ProcessingState.completed) {
        await _player.seek(Duration.zero);
      } else if (_player.playing) {
        await _player.pause();
        return;
      }
    } finally {
      loading = false;
    }
    if (!_disposed) await _player.play();
  }

  Future<void> dispose() async {
    _disposed = true;
    await _player.dispose();
  }
}
