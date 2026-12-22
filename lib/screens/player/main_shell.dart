import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/nav_provider.dart';
import '../../widgets/app_scaffold.dart';
import 'cart_tab.dart';
import 'categories_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';
import 'search_tab.dart';
import '../../providers/user_provider.dart';
import '../manager/equipment_management_tab.dart';
import 'transaction_reports_tab.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final index = context.watch<NavProvider>().index;
    final user = context.watch<UserProvider>().user;
    final isOwner = user?.role == 'owner';
    final titles = isOwner
        ? [
            'Owner Dashboard',
            'Categories',
            'Equipment Management',
            'Transaction Reports',
            'My Profile',
          ]
        : ['Padel Rental', 'Categories', 'Search', 'My Cart', 'My Profile'];

    return AppScaffold(
      title: titles[index],
      body: IndexedStack(
        index: index,
        children: isOwner
            ? const [
                HomeTab(),
                CategoriesTab(),
                EquipmentManagementTab(),
                TransactionReportsTab(),
                ProfileTab(),
              ]
            : const [
                HomeTab(),
                CategoriesTab(),
                SearchTab(),
                CartTab(),
                ProfileTab(),
              ],
      ),
    );
  }
}
