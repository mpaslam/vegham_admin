import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../widgets/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Container(
            color: AppColors.darkGreen,
            padding: const EdgeInsets.all(48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _brandLogo(onDark: true),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manage your local delivery ecosystem with confidence.',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        'Approve shop registrations, monitor product listings, and oversee shop owners from one unified admin workspace.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFFD1FAE5),
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 32),
                      _FeaturePoint(
                        icon: Icons.storefront_outlined,
                        text: 'Review & approve local shop onboarding',
                      ),
                      SizedBox(height: 14),
                      _FeaturePoint(
                        icon: Icons.inventory_2_outlined,
                        text: 'Monitor product availability across shops',
                      ),
                      SizedBox(height: 14),
                      _FeaturePoint(
                        icon: Icons.verified_user_outlined,
                        text: 'Role-protected administrator access',
                      ),
                    ],
                  ),
                ),
                const Text(
                  '© 2026 VEGHAM DELIVERY • Admin Portal',
                  style: TextStyle(fontSize: 12, color: Color(0xFFA7F3D0)),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const LoginForm(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: _brandLogo(onDark: false)),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const LoginForm(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _brandLogo({required bool onDark}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: onDark ? Colors.white : AppColors.primaryGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.local_shipping_outlined,
            color: onDark ? AppColors.darkGreen : Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'VEGHAM DELIVERY',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: onDark ? Colors.white : AppColors.primaryText,
                letterSpacing: 0.4,
              ),
            ),
            Text(
              'Admin Panel',
              style: TextStyle(
                fontSize: 12,
                color: onDark
                    ? const Color(0xFFD1FAE5)
                    : AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FeaturePoint extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeaturePoint({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 32,
          width: 32,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
