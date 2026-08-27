import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/payment_provider.dart';
import '../widget/payment_widget.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';
import 'record_payment_screen.dart';

class PaymentListScreen extends StatefulWidget {
  const PaymentListScreen({super.key});

  @override
  State<PaymentListScreen> createState() => _PaymentListScreenState();
}

class _PaymentListScreenState extends State<PaymentListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPayments();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPayments() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await Provider.of<PaymentProvider>(context, listen: false)
        .fetchPayments(ownerId: auth.activeOwnerId);
  }

  Future<void> _selectDateRange() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<PaymentProvider>(context, listen: false);

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: DateTimeRange(
        start: provider.startDate ?? DateTime(DateTime.now().year, DateTime.now().month, 1),
        end: provider.endDate ?? DateTime(DateTime.now().year, DateTime.now().month + 1, 0),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: const Color(0xFF2563EB),
                  onPrimary: Colors.white,
                  surface: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF131B2A)
                      : Colors.white,
                  onSurface: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black87,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      await provider.setDateRange(
        picked.start,
        picked.end,
        ownerId: auth.activeOwnerId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0D131F) : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Payments', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 24),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RecordPaymentScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<PaymentProvider>(
        builder: (context, provider, _) {
          final stats = provider.stats;
          final payments = provider.filteredPayments;

          return RefreshIndicator(
            onRefresh: _loadPayments,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Top 4 Stat Cards Grid from Screenshot
                Row(
                  children: [
                    Expanded(
                      child: PaymentStatCard(
                        title: 'Total Payments',
                        count: stats.totalPayments,
                        icon: Icons.view_in_ar_rounded,
                        color: const Color(0xFF3B82F6), // Blue
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PaymentStatCard(
                        title: 'Pending Payments',
                        count: stats.pendingPayments,
                        icon: Icons.pause_circle_outline_rounded,
                        color: const Color(0xFF8B5CF6), // Purple
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: PaymentStatCard(
                        title: 'Successful Payments',
                        count: stats.successfulPayments,
                        icon: Icons.trending_up_rounded,
                        color: const Color(0xFF10B981), // Green
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PaymentStatCard(
                        title: 'Rejected Payments',
                        count: stats.rejectedPayments,
                        icon: Icons.warning_amber_rounded,
                        color: const Color(0xFFEC4899), // Pink
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. Full-Width Financial Cards from Screenshot (Clickable Calendar)
                FinancialPeriodCard(
                  label: 'Expected Lease Payment',
                  amount: stats.expectedLeasePayment,
                  dateRange: stats.dateRange,
                  onDateTap: _selectDateRange,
                ),
                FinancialPeriodCard(
                  label: 'Collected Lease Payment',
                  amount: stats.collectedLeasePayment,
                  dateRange: stats.dateRange,
                  onDateTap: _selectDateRange,
                ),
                const SizedBox(height: 16),

                // 3. Main Payments Container Card from Screenshot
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
                      // Header Row with Title, Search, Filter, and Show Archived
                      Row(
                        children: [
                          Row(
                            children: [
                              Text(
                                'Payments',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.description_outlined,
                                size: 18,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ],
                          ),
                          const Spacer(),
                          // Record Action Button
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const RecordPaymentScreen()),
                              );
                            },
                            icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                            label: const Text(
                              'Record',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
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
                      const SizedBox(height: 10),

                      // Show Archived Checkbox
                      Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: provider.showArchived,
                              onChanged: (val) => provider.setShowArchived(val ?? false),
                              activeColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Show Archived',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 4. Body: Empty Tray Illustration or Payments List
                      if (payments.isEmpty)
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
                                  'No payments recorded yet',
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
                        ...payments.map((p) => PaymentCard(payment: p, onTap: () {})),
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
