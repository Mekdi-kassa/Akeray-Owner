import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/tenant_provider.dart';
import '../widget/tenant_widget.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';
import 'add_tenant_screen.dart';

class TenantListScreen extends StatefulWidget {
  const TenantListScreen({super.key});

  @override
  State<TenantListScreen> createState() => _TenantListScreenState();
}

class _TenantListScreenState extends State<TenantListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTenants();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTenants() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await Provider.of<TenantProvider>(context, listen: false)
        .fetchTenants(ownerId: auth.activeOwnerId);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0D131F) : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Tenants', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Consumer<TenantProvider>(
        builder: (context, provider, _) {
          final stats = provider.stats;
          final tenants = provider.filteredTenants;

          return RefreshIndicator(
            onRefresh: _loadTenants,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Top 3 Stat Cards from Image 1
                Row(
                  children: [
                    Expanded(
                      child: TenantStatCard(
                        title: 'Total Tenants',
                        count: stats.totalTenants,
                        icon: Icons.view_in_ar_rounded,
                        color: const Color(0xFF3B82F6), // Blue
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TenantStatCard(
                        title: 'Active Tenants',
                        count: stats.activeTenants,
                        icon: Icons.trending_up_rounded,
                        color: const Color(0xFF8B5CF6), // Purple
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
                        child: TenantStatCard(
                          title: 'Inactive Tenants',
                          count: stats.inactiveTenants,
                          icon: Icons.warning_amber_rounded,
                          color: const Color(0xFFEC4899), // Pink
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Main Tenants Container Card from Image 1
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
                      // Header Row with Title, Search, Filter, Show Archived, and + New
                      Row(
                        children: [
                          Row(
                            children: [
                              Text(
                                'Tenants',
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
                          // + New Button
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const AddTenantScreen()),
                              );
                            },
                            icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                            label: const Text(
                              'New',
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

                      // 3. Body: Empty Tray Illustration or Tenants List
                      if (tenants.isEmpty)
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
                                  'No tenants found',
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
                        ...tenants.map((t) => TenantCard(tenant: t, onTap: () {})),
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
