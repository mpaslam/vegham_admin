import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../models/dashboard_stats.dart';

class DashboardHeroBanner extends StatelessWidget {
  final DashboardStats stats;

  const DashboardHeroBanner({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 760;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF132E1C),
            Color(0xFF1C4529),
            Color(0xFF0E2315),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderBright),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _HeroBackgroundPainter()),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 20 : 28,
              vertical: isCompact ? 22 : 26,
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          final name = state is AuthAuthenticated &&
                                  state.user.name.trim().isNotEmpty
                              ? state.user.name.trim()
                              : 'Admin';
                          return Text(
                            'Welcome Back, $name! 👋',
                            style: TextStyle(
                              fontSize: isCompact ? 22 : 27,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                              letterSpacing: -0.3,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Here\'s what\'s happening with your VEGHAM Delivery platform today.',
                        style: TextStyle(
                          fontSize: isCompact ? 13 : 14,
                          color: AppColors.primaryText.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => context.go('/shops'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.neonGreen,
                              foregroundColor: const Color(0xFF05130A),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            icon: Icon(
                              stats.pendingShops > 0
                                  ? Icons.pending_actions_rounded
                                  : Icons.storefront_rounded,
                              size: 17,
                            ),
                            label: Text(
                              stats.pendingShops > 0
                                  ? 'Review Pending (${stats.pendingShops}) →'
                                  : 'Manage Shops →',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.go('/products'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryText,
                              backgroundColor: Colors.black.withValues(
                                alpha: 0.22,
                              ),
                              side: BorderSide(
                                color: AppColors.neonGreen.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            icon: const Icon(
                              Icons.inventory_2_outlined,
                              size: 17,
                              color: AppColors.neonGreen,
                            ),
                            label: const Text('View Products'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!isCompact) ...[
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Transform.rotate(
                              angle: -0.07,
                              child: const Text(
                                'Freshness\nDelivered!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.primaryText,
                                  height: 1.1,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 3,
                              width: 110,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.neonGreen,
                                    Colors.transparent,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 22),
                        Container(
                          height: 104,
                          width: 104,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.neonGreen.withValues(alpha: 0.28),
                                AppColors.primaryGreen.withValues(alpha: 0.06),
                              ],
                            ),
                            border: Border.all(
                              color: AppColors.neonGreen.withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Icon(
                            Icons.local_grocery_store_rounded,
                            size: 48,
                            color: AppColors.neonGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.neonGreen.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.72, size.height * 0.3),
          radius: size.width * 0.32,
        ),
      );

    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.3),
      size.width * 0.32,
      glowPaint,
    );

    final leafPaint = Paint()
      ..color = AppColors.neonGreen.withValues(alpha: 0.07)
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.48, size.height * 0.2),
        width: 28,
        height: 14,
      ),
      leafPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.56, size.height * 0.78),
        width: 34,
        height: 16,
      ),
      leafPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
