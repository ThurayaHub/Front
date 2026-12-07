import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/widgets/thuraya_loading_indicator.dart';

class ThurayaStartupScreen extends StatelessWidget {
  const ThurayaStartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('thuraya-startup-screen'),
      backgroundColor: context.colors.background,
      body: const SafeArea(
        child: Center(child: ThurayaLoadingIndicator(size: 176)),
      ),
    );
  }
}
