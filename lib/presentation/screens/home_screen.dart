import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proyekakhir_app/core/theme/app_theme.dart';
import 'package:proyekakhir_app/core/utils/responsive.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_bloc.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_event.dart';
import 'package:proyekakhir_app/presentation/screens/add_transaction_screen.dart';
import 'package:proyekakhir_app/presentation/screens/home_tab.dart';
import 'package:proyekakhir_app/presentation/screens/profile_screen.dart';
import 'package:proyekakhir_app/presentation/screens/statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  void _navigateToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = Responsive.isWide(context);
    final isDesktop = Responsive.isDesktop(context);

    final screens = [
      HomeTab(onNavigateToTab: _navigateToTab),
      AddTransactionScreen(onSuccess: () => _navigateToTab(0)),
      const StatisticsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _navigateToTab,
                  extended: isDesktop,
                  minExtendedWidth: 220,
                  backgroundColor: AppTheme.surface,
                  indicatorColor: AppTheme.primary.withValues(alpha: 0.12),
                  selectedIconTheme:
                      const IconThemeData(color: AppTheme.primary),
                  selectedLabelTextStyle: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedIconTheme:
                      const IconThemeData(color: AppTheme.textSecondary),
                  unselectedLabelTextStyle: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  leading: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: isDesktop ? 16 : 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: AppTheme.heroGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: Image.asset('assets/images/brand.png'),
                        ),
                        if (isDesktop) ...[
                          const SizedBox(width: 12),
                          const Text(
                            'Salutna',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: Text('Beranda'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.add_circle_outline_rounded),
                      selectedIcon: Icon(Icons.add_circle_rounded),
                      label: Text('Tambah'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.bar_chart_outlined),
                      selectedIcon: Icon(Icons.bar_chart_rounded),
                      label: Text('Statistik'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: Text('Profil'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, color: AppTheme.border),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: screens,
                  ),
                ),
              ],
            )
          : IndexedStack(
              index: _selectedIndex,
              children: screens,
            ),
      bottomNavigationBar: isWide
          ? null
          : Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppTheme.border)),
              ),
              child: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _navigateToTab,
                backgroundColor: AppTheme.surface,
                indicatorColor: AppTheme.primary.withValues(alpha: 0.12),
                height: 68,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon:
                        Icon(Icons.home_rounded, color: AppTheme.primary),
                    label: 'Beranda',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.add_circle_outline_rounded),
                    selectedIcon:
                        Icon(Icons.add_circle_rounded, color: AppTheme.primary),
                    label: 'Tambah',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.bar_chart_outlined),
                    selectedIcon:
                        Icon(Icons.bar_chart_rounded, color: AppTheme.primary),
                    label: 'Statistik',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon:
                        Icon(Icons.person_rounded, color: AppTheme.primary),
                    label: 'Profil',
                  ),
                ],
              ),
            ),
    );
  }
}
