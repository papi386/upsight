import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controller.dart';

/// The top section of the home page: avatar + username + streak badge.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Provider.of<AppController>(context);
    final user = ctrl.user;
    if (user == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Avatar ──────────────────────────────────────────
          _AvatarCircle(
            avatarPath: user.avatarPath,
            onPicked: (newPath) => ctrl.updateAvatar(newPath),
          ),
          const SizedBox(width: 16),

          // ── Username + streak ───────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.username ?? 'User',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'RobotoMono',
                  ),
                ),
                const SizedBox(height: 4),
                // Streak badge
                _StreakBadge(streak: ctrl.stats.loginStreak),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Avatar circle with tap-to-change ─────────────────────────────────────
class _AvatarCircle extends StatefulWidget {
  final String? avatarPath;
  final Future<void> Function(String) onPicked;

  const _AvatarCircle({super.key, this.avatarPath, required this.onPicked});

  @override
  State<_AvatarCircle> createState() => _AvatarCircleState();
}

class _AvatarCircleState extends State<_AvatarCircle> {
  bool _saving = false;

  Future<void> _pick() async {
    setState(() => _saving = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 70,
      );
      if (picked == null) return;

      // Copy into app's documents so it survives cache clears
      final dir  = await getApplicationDocumentsDirectory();
      final dest = File('${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await dest.writeAsBytes(await picked.readAsBytes());

      if (mounted) await widget.onPicked(dest.path);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasAvatar = widget.avatarPath != null;

    return GestureDetector(
      onTap: _pick,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.cyanAccent, width: 2.5),
              color: Colors.grey[800],
            ),
            clipBehavior: Clip.antiAlias,
            child: hasAvatar
                ? Image.file(File(widget.avatarPath!), fit: BoxFit.cover)
                : const Icon(Icons.person, color: Colors.white70, size: 36),
          ),
          // little camera pen icon
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.cyanAccent, width: 1.5),
            ),
            child: _saving
                ? const Padding(
              padding: EdgeInsets.all(3),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.cyanAccent,
              ),
            )
                : const Icon(Icons.camera_alt, size: 14, color: Colors.cyanAccent),
          ),
        ],
      ),
    );
  }
}

// ─── 🔥 streak badge ────────────────────────────────────────────────────────
class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('🔥', style: TextStyle(fontSize: 16)),
        const SizedBox(width: 4),
        Text(
          '$streak day streak',
          style: TextStyle(
            color: streak > 0 ? Colors.orangeAccent : Colors.grey,
            fontSize: 14,
            fontFamily: 'RobotoMono',
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}