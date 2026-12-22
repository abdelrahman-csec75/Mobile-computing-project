import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';

class TransactionReportsTab extends StatelessWidget {
  const TransactionReportsTab({super.key});

  void _placeholder(BuildContext context, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$action functionality will be added later')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 42,
                color: AppTheme.court,
              ),
              SizedBox(height: 12),
              Text(
                'Rental Transaction Report',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Choose a period to export all rentals made during that time.',
                style: TextStyle(color: AppTheme.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'Start date',
            prefixIcon: Icon(Icons.calendar_today_outlined),
          ),
          onTap: () => _placeholder(context, 'Start date selection'),
        ),
        const SizedBox(height: 12),
        TextField(
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'End date',
            prefixIcon: Icon(Icons.calendar_today_outlined),
          ),
          onTap: () => _placeholder(context, 'End date selection'),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _placeholder(context, 'Report export'),
          icon: const Icon(Icons.download_outlined),
          label: const Text('Export report'),
        ),
      ],
    );
  }
}
