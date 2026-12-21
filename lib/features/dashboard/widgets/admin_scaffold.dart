import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'dashboard_header.dart';
import 'dashboard_sidebar.dart';

class AdminScaffold extends StatelessWidget {
  final String headerTitle;
  final String headerSubtitle;
  final Widget body;

  const AdminScaffold({
    super.key,
    required this.headerTitle,
    required this.headerSubtitle,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isDesktop
          ? null
          : const Drawer(width: 250, child: DashboardSidebar(isDrawer: true)),
      body: Builder(
        builder: (scaffoldContext) {
          return Row(
            children: [
              if (isDesktop) const DashboardSidebar(),
              Expanded(
                child: Column(
                  children: [
                    DashboardHeader(
                      title: headerTitle,
                      subtitle: headerSubtitle,
                      onMenuPressed: isDesktop
                          ? null
                          : () => Scaffold.of(scaffoldContext).openDrawer(),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isDesktop ? 24 : 16),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1400),
                            child: body,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
