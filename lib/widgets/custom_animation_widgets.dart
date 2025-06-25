import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HammerLoader extends StatelessWidget {
  final String? message;
  final double size;
  final Color backgroundColor;
  
  const HammerLoader({
    super.key,
    this.message,
    this.size = 100.0,
    this.backgroundColor = Colors.transparent,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: Image.asset(
                'assets/loader.gif',
                fit: BoxFit.contain,
              ),
            ),
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textPrimaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FullScreenLoader extends StatelessWidget {
  final String? message;
  
  const FullScreenLoader({
    super.key,
    this.message,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: HammerLoader(
        message: message,
        backgroundColor: Colors.transparent,
      ),
    );
  }
}

class SectionChangeLoader extends StatelessWidget {
  final String? message;
  
  const SectionChangeLoader({
    super.key,
    this.message = 'Loading...',
  });
  
  @override
  Widget build(BuildContext context) {
    return HammerLoader(
      message: message,
      size: 80.0,
    );
  }
}