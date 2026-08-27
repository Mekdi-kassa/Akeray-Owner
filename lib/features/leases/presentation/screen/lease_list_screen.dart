import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/lease_provider.dart';
import '../widget/lease_widget.dart';
import '../widget/send_utility_fee_reminder_dialog.dart';
import 'add_rent_increase_screen.dart';
import 'add_management_fee_increase_screen.dart';
import 'add_lease_screen.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';

class LeaseListScreen extends StatefulWidget {
  const LeaseListScreen({super.key});

  @override
  State<LeaseListScreen> createState() => _LeaseListScreenState();
}

class _LeaseListScreenState extends State<LeaseListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLeases();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLeases() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await Provider.of<LeaseProvider>(context, listen: false)
        .fetchLeases(ownerId: auth.activeOwnerId);
  }

  void _showActionsMenu(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = Provider.of<LeaseProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131B2A) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF2B3A52) : AppColors.lightBorder,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Show Archived Checkbox
                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: provider.showArchived,
                          onChanged: (val) {
                            provider.setShowArchived(val ?? false);
                            setModalState(() {});
                          },
                          activeColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Show Archived',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Rent Increase Button
                  _buildActionButton(
                    icon: Icons.trending_up_rounded,
                    label: 'Rent Increase',
                    onTap: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AddRentIncreaseScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  // Management Fee Increase Button
                  _buildActionButton(
                    icon: Icons.trending_up_rounded,
                    label: 'Management Fee Increase',
                    onTap: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AddManagementFeeIncreaseScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  // Send Management Fee reminder Button
                  _buildActionButton(
                    icon: null,
                    label: 'Send Management Fee reminder',
                    onTap: () {
                      Navigator.of(ctx).pop();
                      showDialog(
                        context: context,
                        builder: (_) => const SendUtilityFeeReminderDialog(),
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  // + New Button
                  _buildActionButton(
                    icon: Icons.add_rounded,
                    label: 'New',
                    onTap: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AddLeaseScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  // Export Button
                  _buildActionButton(
                    icon: Icons.description_outlined,
                    label: 'Export',
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final auth = Provider.of<AuthProvider>(context, listen: false);
                      final success = await provider.exportLeases(ownerId: auth.activeOwnerId);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(
                                  success ? Icons.download_done_rounded : Icons.error_outline,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Text(success
                                    ? 'Leases exported and downloaded successfully!'
                                    : 'Failed to export leases.'),
                              ],
                            ),
                            backgroundColor: success ? AppColors.success : AppColors.danger,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActionButton({
    IconData? icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0D131F) : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Leases', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Consumer<LeaseProvider>(
        builder: (context, provider, _) {
          final stats = provider.stats;
          final leases = provider.filteredLeases;

          return RefreshIndicator(
            onRefresh: _loadLeases,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Top 5 Stat Cards (2-column layout) from Screenshot
                Row(
                  children: [
                    Expanded(
                      child: LeaseStatCard(
                        title: 'Total Lease',
                        count: stats.totalLeases,
                        icon: Icons.view_in_ar_rounded,
                        color: const Color(0xFF3B82F6), // Blue
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LeaseStatCard(
                        title: 'Pending Leases',
                        count: stats.pendingLeases,
                        icon: Icons.attach_money_rounded,
                        color: const Color(0xFF10B981), // Green
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: LeaseStatCard(
                        title: 'Active Leases',
                        count: stats.activeLeases,
                        icon: Icons.trending_up_rounded,
                        color: const Color(0xFF8B5CF6), // Purple
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LeaseStatCard(
                        title: 'Expired Leases',
                        count: stats.expiredLeases,
                        icon: Icons.warning_amber_rounded,
                        color: const Color(0xFFEC4899), // Pink
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: Row(
                    children: [
                      Expanded(
                        child: LeaseStatCard(
                          title: 'Terminated Leases',
                          count: stats.terminatedLeases,
                          icon: Icons.cancel_outlined,
                          color: const Color(0xFFF43F5E), // Rose / Red
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. Main Leases Container Card from Screenshot
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF131B2A) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? const Color(0xFF223048) : AppColors.lightBorder,
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row with Title, Search, Filter, and Actions Button
                      Row(
                        children: [
                          Text(
                            'Leases',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.lightTextPrimary,
                            ),
                          ),
                          const Spacer(),
                          // Actions Dropdown Trigger Button from Screenshot
                          ElevatedButton(
                            onPressed: () => _showActionsMenu(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF0F172A),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Actions',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Search Bar + Filter Icon
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF334155) : Colors.grey.shade300,
                                ),
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: provider.setSearchQuery,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Search Here...',
                                  hintStyle: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                                  ),
                                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isDark ? const Color(0xFF334155) : Colors.grey.shade300,
                              ),
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              size: 18,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 3. Body: Empty Tray Illustration or Leases List
                      if (leases.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Empty Tray illustration
                                Stack(
                                  alignment: Alignment.bottomRight,
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 80,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0xFF283448) : const Color(0xFFCBD5E1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Center(
                                        child: Container(
                                          width: 50,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: isDark ? const Color(0xFF182234) : const Color(0xFFF1F5F9),
                                            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Radiant Lines above tray
                                    Positioned(
                                      top: -18,
                                      left: 10,
                                      right: 10,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Transform.rotate(
                                            angle: -0.4,
                                            child: Container(width: 2, height: 10, color: const Color(0xFF64748B)),
                                          ),
                                          Container(width: 2, height: 12, color: const Color(0xFF64748B)),
                                          Transform.rotate(
                                            angle: 0.4,
                                            child: Container(width: 2, height: 10, color: const Color(0xFF64748B)),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Empty pill badge
                                    Positioned(
                                      bottom: -6,
                                      right: -10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF475569),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'Empty',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'No leases found',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...leases.map((l) => LeaseCard(lease: l, onTap: () {})),
                    ],
                  ),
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
