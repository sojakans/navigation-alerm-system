import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class AlarmService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  /// Trigger the alarm: sound + vibration + wake lock.
  Future<void> triggerAlarm() async {
    if (_isPlaying) return;
    _isPlaying = true;

    // Keep screen on
    await WakelockPlus.enable();

    // Set max volume
    await _audioPlayer.setVolume(1.0);
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);

    // Play alarm tone — using a system-like alarm
    // We'll use a bundled asset, but fall back to a URL tone if missing
    try {
      await _audioPlayer.play(
        AssetSource('sounds/alarm.mp3'),
      );
    } catch (e) {
      // Fallback: generate a simple tone by playing from URL
      await _audioPlayer.play(
        UrlSource(
          'https://actions.google.com/sounds/v1/alarms/alarm_clock.ogg',
        ),
      );
    }

    // Vibrate in a pattern
    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      // Vibrate 1s, pause 500ms, repeat
      Vibration.vibrate(
        pattern: [0, 1000, 500, 1000, 500, 1000, 500, 1000],
        repeat: 0,
      );
    }
  }

  /// Stop the alarm completely.
  Future<void> stopAlarm() async {
    _isPlaying = false;

    await _audioPlayer.stop();

    // Cancel vibration
    Vibration.cancel();

    // Release wake lock
    await WakelockPlus.disable();
  }

  void dispose() {
    stopAlarm();
    _audioPlayer.dispose();
  }
}
