import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/dashboard_provider.dart';
import '../widget/dashboard_widget.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';
import 'package:akeray_owners/core/widgets/metric_card.dart';
import 'package:akeray_owners/features/properties/presentation/screen/add_property_screen.dart';
import 'package:akeray_owners/features/properties/presentation/screen/property_list_screen.dart';
import 'package:akeray_owners/features/tenants/presentation/screen/add_tenant_screen.dart';
import 'package:akeray_owners/features/tenants/presentation/screen/tenant_list_screen.dart';
import 'package:akeray_owners/features/leases/presentation/screen/lease_list_screen.dart';
import 'package:akeray_owners/features/payments/presentation/screen/record_payment_screen.dart';
import 'package:akeray_owners/features/requests/presentation/screen/request_list_screen.dart';
import 'package:akeray_owners/features/notifications/presentation/screen/notification_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? onTabChange;

  const DashboardScreen({super.key, this.onTabChange});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDashboard();
    });
  }

  Future<void> _loadDashboard() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await Provider.of<DashboardProvider>(context, listen: false)
        .fetchDashboardStats(ownerId: auth.activeOwnerId);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.userProfile;
    final owner = auth.ownerDetails;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.domain_rounded,
                  color: Color(0xFF2563EB),
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('AKERAY', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationListScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, dashboard, _) {
          final stats = dashboard.stats;

          return RefreshIndicator(
            onRefresh: _loadDashboard,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Hero Card
                OwnerHeroCard(
                  ownerName: user?.name ?? owner?.name ?? 'Mekdelawit Kassa',
                  phoneNumber: user?.phoneNumber ?? '+251946751152',
                  pricePerMonth: owner?.pricePerMonth ?? 0,
                  status: owner?.ownerStatus ?? 'Active',
                ),
                const SizedBox(height: 24),

                // 2. Metrics Grid
                Text(
                  'Overview & Metrics',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    MetricCard(
                      title: 'Total Properties',
                      value: stats.totalProperties.toString(),
                      icon: Icons.apartment_rounded,
                      iconColor: AppColors.primary,
                      onTap: () {
                        if (widget.onTabChange != null) {
                          widget.onTabChange!(1);
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PropertyListScreen()),
                          );
                        }
                      },
                    ),
                    MetricCard(
                      title: 'Total Units',
                      value: stats.totalUnits.toString(),
                      subtitle: '${stats.occupiedUnits} Occupied',
                      icon: Icons.meeting_room_rounded,
                      iconColor: AppColors.accent,
                      onTap: () {
                        if (widget.onTabChange != null) {
                          widget.onTabChange!(1);
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PropertyListScreen()),
                          );
                        }
                      },
                    ),
                    MetricCard(
                      title: 'Active Tenants',
                      value: stats.totalTenants.toString(),
                      icon: Icons.people_alt_rounded,
                      iconColor: AppColors.gold,
                      onTap: () {
                        if (widget.onTabChange != null) {
                          widget.onTabChange!(2);
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const TenantListScreen()),
                          );
                        }
                      },
                    ),
                    MetricCard(
                      title: 'Active Leases',
                      value: stats.activeLeases.toString(),
                      icon: Icons.assignment_outlined,
                      iconColor: AppColors.success,
                      onTap: () {
                        if (widget.onTabChange != null) {
                          widget.onTabChange!(3);
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const LeaseListScreen()),
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 3. Quick Actions
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    QuickActionItem(
                      icon: Icons.add_business_rounded,
                      label: 'Add Property',
                      color: AppColors.primary,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
                        );
                      },
                    ),
                    QuickActionItem(
                      icon: Icons.person_add_alt_1_rounded,
                      label: 'Add Tenant',
                      color: AppColors.accent,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AddTenantScreen()),
                        );
                      },
                    ),
                    QuickActionItem(
                      icon: Icons.add_card_rounded,
                      label: 'Record Pay',
                      color: AppColors.success,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RecordPaymentScreen()),
                        );
                      },
                    ),
                    QuickActionItem(
                      icon: Icons.build_rounded,
                      label: 'Requests',
                      color: AppColors.warning,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RequestListScreen()),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // 4. Upcoming Payments Table (from User Screenshot)
                UpcomingPaymentsCard(payments: stats.upcomingPayments),
                const SizedBox(height: 28),

                // 5. Recent Activities
                Text(
                  'Recent Activity Feed',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (stats.recentActivities.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    alignment: Alignment.center,
                    child: Text(
                      'No recent activities recorded.',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  )
                else
                  ...stats.recentActivities.map(
                    (act) => ActivityTimelineTile(activity: act),
                  ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}
