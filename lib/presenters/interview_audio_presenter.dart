import 'package:just_audio/just_audio.dart';

import '../models/interview_track.dart';

class InterviewAudioPresenter {
  final _player = AudioPlayer();
  InterviewTrack? selected;
  bool loading = false;
  bool _disposed = false;

  Stream<PlayerState> get states => _player.playerStateStream;
  Stream<PlayerException> get errors => _player.errorStream;
  PlayerState get state => _player.playerState;

  Future<void> toggle(InterviewTrack track) async {
    if (loading || _disposed) return;
    loading = true;
    try {
      if (selected != track) {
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
