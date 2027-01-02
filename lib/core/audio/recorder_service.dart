import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';

/// The learner's own voice, recorded on the device and played back beside the
/// model voice. There is no analysis and no score: the comparison is the
/// learner's own ear, which is exactly what the app promises.
class RecorderService {
  RecorderService._();
  static final RecorderService instance = RecorderService._();

  // Created on first use, never in the constructor: a platform channel that a
  // test environment does not have must not break the widget tree.
  AudioRecorder? _recorder;
  AudioPlayer? _player;

  AudioRecorder get _rec => _recorder ??= AudioRecorder();
  AudioPlayer get _play => _player ??= AudioPlayer();

  String? _path;
  bool _recording = false;

  bool get recording => _recording;
  bool get hasRecording => _path != null && File(_path!).existsSync();

  Future<bool> start() async {
    try {
      if (!await _rec.hasPermission()) return false;
      final path =
          '${Directory.systemTemp.path}/spokenenglish_line_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _rec.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      _path = path;
      _recording = true;
      return true;
    } catch (_) {
      _recording = false;
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _recorder?.stop();
    } catch (_) {
      // A failed stop leaves no usable file; the UI just has nothing to play.
    }
    _recording = false;
  }

  Future<void> playMine() async {
    final path = _path;
    if (path == null || !File(path).existsSync()) return;
    try {
      await _play.stop();
      await _play.play(DeviceFileSource(path));
    } catch (_) {
      // Playback is best effort; the model voice still plays.
    }
  }

  Future<void> stopPlayback() async {
    try {
      await _player?.stop();
    } catch (_) {
      // Nothing playing.
    }
  }

  Future<void> disposeAll() async {
    await stopPlayback();
    try {
      await _recorder?.dispose();
    } catch (_) {
      // Disposing twice is harmless.
    }
  }
}
