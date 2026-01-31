import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  late AudioPlayer _audioPlayer;
  late AudioPlayer _clickPlayer; // Separate player for quick sounds
  bool _soundEnabled = true;
  bool _isInitialized = false;

  // Sound file paths
  static const String _spinSound = 'sounds/spin.mp3';
  static const String _winSound = 'sounds/win.mp3';
  static const String _bigWinSound = 'sounds/big_win.mp3';
  static const String _jackpotSound = 'sounds/jackpot.mp3';
  static const String _loseSound = 'sounds/lose.mp3';
  static const String _clickSound = 'sounds/click.mp3';
  static const String _coinSound = 'sounds/coin.mp3';

  // Initialize the sound service
  static Future<void> initialize() async {
    await _instance._initialize();
  }

  Future<void> _initialize() async {
    if (_isInitialized) return;

    // Use multiple players for better performance
    _audioPlayer = AudioPlayer();
    _clickPlayer = AudioPlayer();

    // Set player modes for better latency
    await _audioPlayer.setPlayerMode(PlayerMode.lowLatency);
    await _clickPlayer.setPlayerMode(PlayerMode.lowLatency);

    await _loadSoundSettings();
    _isInitialized = true;
  }

  // Load sound settings from shared preferences
  Future<void> _loadSoundSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
    } catch (e) {
      _soundEnabled = true;
    }
  }

  // Save sound settings to shared preferences
  Future<void> _saveSoundSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sound_enabled', _soundEnabled);
    } catch (e) {
      // Handle error silently
    }
  }

  // Toggle sound on/off
  static Future<void> toggleSound() async {
    await _instance._toggleSound();
  }

  Future<void> _toggleSound() async {
    _soundEnabled = !_soundEnabled;
    await _saveSoundSettings();
  }

  // Get current sound state
  static bool get isSoundEnabled => _instance._soundEnabled;

  // Private method to play sound with optimized performance
  Future<void> _playSound(String soundPath, {double volume = 1.0, bool useClickPlayer = false}) async {
    if (!_soundEnabled || !_isInitialized) return;

    try {
      final player = useClickPlayer ? _clickPlayer : _audioPlayer;

      // Don't stop for click sounds to reduce latency
      if (!useClickPlayer) {
        await player.stop();
      }

      await player.setVolume(volume);
      await player.play(AssetSource(soundPath));
    } catch (e) {
      // Handle error silently - don't break the app if sound fails
    }
  }

  // Synchronous sound play for immediate response
  void _playSoundSync(String soundPath, {double volume = 1.0, bool useClickPlayer = false}) {
    if (!_soundEnabled || !_isInitialized) return;

    try {
      final player = useClickPlayer ? _clickPlayer : _audioPlayer;
      player.setVolume(volume);
      player.play(AssetSource(soundPath));
    } catch (e) {
      // Handle error silently
    }
  }

  // Static methods for easy access

  // Spin wheel sound effect - SYNCHRONIZED
  static void playSpinSound() {
    _instance._playSoundSync(_spinSound, volume: 0.8);
  }

  // Win sound effects based on amount
  static Future<void> playWinSound(double amount) async {
    if (amount >= 10000) {
      // Jackpot sound for very high amounts
      await _instance._playSound(_jackpotSound, volume: 1.0);
    } else if (amount >= 5000) {
      // Big win sound for high amounts
      await _instance._playSound(_bigWinSound, volume: 0.9);
    } else if (amount > 0) {
      // Regular win sound
      await _instance._playSound(_winSound, volume: 0.8);
    } else {
      // Lose sound for no win
      await _instance._playSound(_loseSound, volume: 0.6);
    }
  }

  // Click sound for buttons - SYNCHRONIZED
  static void playClickSound() {
    _instance._playSoundSync(_clickSound, volume: 0.5, useClickPlayer: true);
  }

  // Coin collection sound - SYNCHRONIZED
  static void playCoinSound() {
    _instance._playSoundSync(_coinSound, volume: 0.7, useClickPlayer: true);
  }

  // Stop all sounds
  static Future<void> stopAllSounds() async {
    if (_instance._isInitialized) {
      await _instance._audioPlayer.stop();
      await _instance._clickPlayer.stop();
    }
  }

  // Dispose resources
  static Future<void> dispose() async {
    if (_instance._isInitialized) {
      await _instance._audioPlayer.dispose();
      await _instance._clickPlayer.dispose();
      _instance._isInitialized = false;
    }
  }
}
