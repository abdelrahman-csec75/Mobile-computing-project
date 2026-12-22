import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../utils/app_theme.dart';
import '../../providers/nav_provider.dart';
import 'create_categories.dart';
import 'equipmanagement.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.court, AppTheme.courtDark],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Owner Dashboard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Manage your rental business.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _DashboardAction(
          icon: Icons.add_box_outlined,
          title: 'Categories',
          subtitle: 'Create and manage equipment categories',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateCategoriesScreen()),
          ),
        ),
        const SizedBox(height: 12),
        _DashboardAction(
          icon: Icons.sports_tennis,
          title: 'Equipment Management',
          subtitle: 'Add, edit, delete equipment and set rental prices',
          
          onTap: () => context.read<NavProvider>().setIndex(2)
          ),
        const SizedBox(height: 12),
        _DashboardAction(
          icon: Icons.add_circle_outline,
          title: 'Add Equipment',
          subtitle: 'Upload image, name, rental (1 week) and full price',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ManageEquipmentScreen()),
          )  
        ),
        const SizedBox(height: 12),
        _DashboardAction(
          icon: Icons.receipt_long_outlined,
          title: 'Transaction Reports',
          subtitle: 'Export rentals made within a selected period',
          onTap: () => context.read<NavProvider>().setIndex(3),
        ),
      ],
    );
  }
}

class _DashboardAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.ball,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: AppTheme.courtDark),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}
