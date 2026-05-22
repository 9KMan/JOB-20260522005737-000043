import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class MuteButton extends StatelessWidget {
  final bool isMuted;
  final VoidCallback onPressed;

  const MuteButton({
    super.key,
    required this.isMuted,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isMuted ? AppTheme.errorColor : AppTheme.surfaceColor,
          shape: BoxShape.circle,
          border: Border.all(
            color: isMuted ? AppTheme.errorColor : AppTheme.dividerColor,
            width: 2,
          ),
        ),
        child: Icon(
          isMuted ? Icons.mic_off : Icons.mic,
          size: 28,
          color: isMuted ? Colors.white : AppTheme.textPrimary,
        ),
      ),
    );
  }
}