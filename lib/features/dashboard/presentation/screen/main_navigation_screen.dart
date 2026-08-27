import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dashboard_screen.dart';
import 'package:akeray_owners/features/properties/presentation/screen/property_list_screen.dart';
import 'package:akeray_owners/features/tenants/presentation/screen/tenant_list_screen.dart';
import 'package:akeray_owners/features/leases/presentation/screen/lease_list_screen.dart';
import 'package:akeray_owners/features/payments/presentation/screen/payment_list_screen.dart';
import 'package:akeray_owners/features/billings/presentation/screen/billing_list_screen.dart';
import 'package:akeray_owners/features/sales/presentation/screen/sales_list_screen.dart';
import 'package:akeray_owners/features/parking_lots/presentation/screen/parking_lot_list_screen.dart';
import 'package:akeray_owners/features/parking_activities/presentation/screen/parking_activity_list_screen.dart';
import 'package:akeray_owners/features/users/presentation/screen/user_list_screen.dart';
import 'package:akeray_owners/features/requests/presentation/screen/request_list_screen.dart';
import 'package:akeray_owners/features/notifications/presentation/screen/notification_list_screen.dart';
import 'package:akeray_owners/features/settings/presentation/screen/profile_screen.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/features/auth/presentation/screen/login_page.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Map<String, dynamic>> _navItems = [
    {'title': 'Overview', 'icon': Icons.dashboard_rounded},
    {'title': 'Properties', 'icon': Icons.apartment_rounded},
    {'title': 'Tenants', 'icon': Icons.people_alt_rounded},
    {'title': 'Users', 'icon': Icons.group_outlined},
    {'title': 'Leases', 'icon': Icons.assignment_outlined},
    {'title': 'Payments', 'icon': Icons.account_balance_wallet_outlined},
    {'title': 'Billings', 'icon': Icons.receipt_long_outlined},
    {'title': 'Sales', 'icon': Icons.sell_outlined},
    {'title': 'Parking Lots', 'icon': Icons.local_parking_rounded},
    {'title': 'Parking Activity', 'icon': Icons.directions_car_rounded},
    {'title': 'Requests', 'icon': Icons.build_circle_outlined},
    {'title': 'Notifications', 'icon': Icons.notifications_none_rounded},
    {'title': 'Account & Profile', 'icon': Icons.person_outline_rounded},
  ];

  void _onNavSelect(int index) {
    setState(() {
      _currentIndex = index;
    });
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth >= 800;

    final pages = [
      DashboardScreen(onTabChange: _onNavSelect),
      const PropertyListScreen(),
      const TenantListScreen(),
      const UserListScreen(),
      const LeaseListScreen(),
      const PaymentListScreen(),
      const BillingListScreen(),
      const SalesListScreen(),
      const ParkingLotListScreen(),
      const ParkingActivityListScreen(),
      const RequestListScreen(),
      const NotificationListScreen(),
      const ProfileScreen(),
    ];

    Widget sidebar = _buildSidebar(isDark);

    if (isWideScreen) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        body: Row(
          children: [
            SizedBox(
              width: 260,
              child: sidebar,
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: isDark ? const Color(0xFF223048) : AppColors.lightBorder,
            ),
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: pages,
              ),
            ),
          ],
        ),
      );
    }

    // Mobile / Tablet Screen with Side Navigation Drawer + Menu Button
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        child: sidebar,
      ),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, size: 26),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(
          _navItems[_currentIndex]['title'] as String,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
    );
  }

  Widget _buildSidebar(bool isDark) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.userProfile;

    return Container(
      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Sidebar Brand Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.domain_rounded,
                        color: Color(0xFF2563EB),
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AKERAY',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        'OWNER PORTAL',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: isDark ? AppColors.gold : Colors.amber.shade800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // 2. Navigation Menu Links
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _navItems.length,
                itemBuilder: (context, index) {
                  final item = _navItems[index];
                  final isSelected = _currentIndex == index;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _onNavSelect(index),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected
                                ? Border.all(
                                    color: AppColors.primary.withValues(alpha: 0.4),
                                    width: 1,
                                  )
                                : null,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item['icon'] as IconData,
                                size: 20,
                                color: isSelected
                                    ? AppColors.primary
                                    : (isDark
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFF64748B)),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                item['title'] as String,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected
                                      ? (isDark ? Colors.white : AppColors.primary)
                                      : (isDark
                                          ? const Color(0xFFCBD5E1)
                                          : const Color(0xFF334155)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 3. User Info & Logout Footer
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : AppColors.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                    child: Text(
                      user != null && user.name.isNotEmpty
                          ? user.name[0].toUpperCase()
                          : 'O',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Mekdelawit Kassa',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.lightTextPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Text(
                          'Owner Role',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.danger),
                    onPressed: () async {
                      await auth.logout();
                      if (mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                          (route) => false,
                        );
                      }
                    },
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
