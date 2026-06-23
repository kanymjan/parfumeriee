import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final SoundService _instance = SoundService._();
  factory SoundService() => _instance;
  SoundService._();

  // Отдельные плееры чтобы звуки не перебивали друг друга
  final AudioPlayer _welcomePlayer = AudioPlayer();
  final AudioPlayer _uiPlayer = AudioPlayer();
  final AudioPlayer _successPlayer = AudioPlayer();

  bool _enabled = true;
  bool get enabled => _enabled;
  void toggle() => _enabled = !_enabled;

  // 1. Приветственный звон на сплэше
  Future<void> playWelcome() async {
    if (!_enabled) return;
    try {
      await _welcomePlayer.stop();
      await _welcomePlayer.play(AssetSource('sounds/welcome.mp3'));
    } catch (_) {}
  }

  // 2. Звук добавления в корзину (мягкий поп)
  Future<void> playCartAdd() async {
    if (!_enabled) return;
    try {
      await _uiPlayer.stop();
      await _uiPlayer.play(AssetSource('sounds/cart_add.mp3'));
    } catch (_) {}
  }

  // 3. Успешный заказ (торжественный звон)
  Future<void> playOrderSuccess() async {
    if (!_enabled) return;
    try {
      await _successPlayer.stop();
      await _successPlayer.play(AssetSource('sounds/order_success.mp3'));
    } catch (_) {}
  }

  // 4. Мягкий клик для кнопок
  Future<void> playTap() async {
    if (!_enabled) return;
    try {
      await _uiPlayer.stop();
      await _uiPlayer.play(AssetSource('sounds/tap.mp3'));
    } catch (_) {}
  }

  void dispose() {
    _welcomePlayer.dispose();
    _uiPlayer.dispose();
    _successPlayer.dispose();
  }
}
