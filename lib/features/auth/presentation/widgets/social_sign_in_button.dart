import 'package:flutter/material.dart';

class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.iconWidget,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? iconWidget;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : iconWidget ?? const SizedBox.shrink(),
        label: Text(label, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
