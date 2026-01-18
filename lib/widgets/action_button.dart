import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';

class ActionButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final bool isLoading;
  final double? width;
  final double height;
  final bool isOutlined;
  final Color? textColor;

  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor,
    this.isLoading = false,
    this.width,
    this.height = 56,
    this.isOutlined = false,
    this.textColor,
  });

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _animationController.reverse();
  }

  void _onTapCancel() {
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.isLoading ? null : _onTapDown,
      onTapUp: widget.isLoading ? null : _onTapUp,
      onTapCancel: widget.isLoading ? null : _onTapCancel,
      onTap: widget.isLoading ? null : widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.width ?? double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: !widget.isOutlined
                ? (widget.backgroundColor == null
                      ? AppColors.primaryGradient
                      : LinearGradient(
                          colors: [
                            widget.backgroundColor!,
                            widget.backgroundColor!,
                          ],
                        ))
                : null,
            border: widget.isOutlined
                ? Border.all(
                    color: widget.backgroundColor ?? AppColors.primary,
                    width: 2,
                  )
                : null,
            borderRadius: BorderRadius.circular(16),
            boxShadow: !widget.isOutlined
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        widget.isOutlined ? AppColors.primary : Colors.white,
                      ),
                    ),
                  )
                : Text(
                    widget.label,
                    style: AppTextStyles.buttonLarge.copyWith(
                      color: widget.textColor ??
                          (widget.isOutlined
                              ? widget.backgroundColor ?? AppColors.primary
                              : Colors.white),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
