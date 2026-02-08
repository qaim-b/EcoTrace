import 'package:flutter/material.dart';
import '../config/theme.dart';

// reusable button widget with loading state and different styles
// used across auth forms, challenge cards, etc.

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;
  final double? width;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.width,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final btnWidget = isOutlined ? _buildOutlined(context) : _buildFilled(context);

    if (width != null) {
      return SizedBox(width: width, child: btnWidget);
    }
    return btnWidget;
  }

  Widget _buildFilled(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppTheme.primaryTeal,
        foregroundColor: textColor ?? Colors.white,
        disabledBackgroundColor: AppTheme.primaryTeal.withOpacity(0.5),
        minimumSize: const Size(double.infinity, 52),
      ),
      child: _buildChild(),
    );
  }

  Widget _buildOutlined(BuildContext context) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: textColor ?? AppTheme.primaryTeal,
        side: BorderSide(
          color: backgroundColor ?? AppTheme.primaryTeal,
          width: 1.5,
        ),
        minimumSize: const Size(double.infinity, 52),
      ),
      child: _buildChild(),
    );
  }

  Widget _buildChild() {
    if (isLoading) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label),
        ],
      );
    }

    return Text(label);
  }
}
