import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/interview_track.dart';
import '../presenters/interview_audio_presenter.dart';

class InterviewAudioScreen extends StatefulWidget {
  const InterviewAudioScreen({super.key});

  @override
  State<InterviewAudioScreen> createState() => _InterviewAudioScreenState();
}

class _InterviewAudioScreenState extends State<InterviewAudioScreen> {
  final _presenter = InterviewAudioPresenter();
  late final StreamSubscription<PlayerException> _errors;
  String? _error;

  @override
  void initState() {
    super.initState();
    _errors = _presenter.errors.listen((_) => _showError());
  }

  void _showError() {
    if (mounted) {
      setState(() => _error = 'Could not play this track. Try again.');
    }
  }

  Future<void> _toggle(InterviewTrack track) async {
    final operation = _presenter.toggle(track);
    setState(() => _error = null);
    try {
      await operation;
    } catch (_) {
      _showError();
    } finally {
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    unawaited(_errors.cancel());
    unawaited(_presenter.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Interview Audio')),
      body: StreamBuilder<PlayerState>(
        stream: _presenter.states,
        initialData: _presenter.state,
        builder: (context, snapshot) {
          final state = snapshot.data;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_error != null) Text(_error!),
              for (final spoken in [false, true]) ...[
                Text(
                  spoken ? 'Interview pep talks' : 'Calming music',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                for (final track in InterviewTrack.catalog.where(
                  (track) => track.spoken == spoken,
                ))
                  ListTile(
                    title: Text(track.title),
                    leading: Icon(
                      spoken ? Icons.record_voice_over : Icons.music_note,
                    ),
                    trailing: Icon(
                      _presenter.selected == track &&
                              state?.playing == true &&
                              state?.processingState !=
                                  ProcessingState.completed
                          ? Icons.pause
                          : Icons.play_arrow,
                    ),
                    onTap: _presenter.loading ? null : () => _toggle(track),
                  ),
                const SizedBox(height: 16),
              ],
            ],
          );
        },
      ),
    );
  }
}
