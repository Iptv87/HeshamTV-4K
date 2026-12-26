import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class PlayerScreen extends StatefulWidget {
  final String title, url;
  const PlayerScreen({super.key, required this.title, required this.url});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final Player player;
  late final VideoController controller;

  @override
  void initState() {
    super.initState();
    MediaKit.ensureInitialized();
    player = Player();
    controller = VideoController(player);
    player.open(Media(widget.url));
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  void _onKey(KeyEvent e) {
    if (e is! KeyDownEvent) return;
    if (e.logicalKey == LogicalKeyboardKey.select || e.logicalKey == LogicalKeyboardKey.enter) {
      player.playOrPause();
    } else if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
      player.seek(player.state.position + const Duration(seconds: 15));
    } else if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
      player.seek(player.state.position - const Duration(seconds: 15));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: KeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKeyEvent: _onKey,
        child: Stack(
          children: [
            Center(child: Video(controller: controller)),
            Positioned(top: 18, right: 18, child: Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 18))),
          ],
        ),
      ),
    );
  }
}
