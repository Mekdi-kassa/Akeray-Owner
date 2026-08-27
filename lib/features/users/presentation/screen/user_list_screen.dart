import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/user_management_provider.dart';
import '../widget/user_widget.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';
import 'add_user_screen.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserManagementProvider>(context, listen: false).fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0D131F) : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Users Management', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Consumer<UserManagementProvider>(
        builder: (context, provider, _) {
          final stats = provider.stats;
          final users = provider.filteredUsers;

          return RefreshIndicator(
            onRefresh: provider.fetchUsers,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Top 3 Stat Cards from Screenshot
                UserStatCard(
                  title: 'Total Users',
                  count: stats.totalUsers,
                  icon: Icons.people_outline_rounded,
                  color: const Color(0xFF3B82F6), // Blue
                ),
                UserStatCard(
                  title: 'Active Users',
                  count: stats.activeUsers,
                  icon: Icons.person_outline_rounded,
                  color: const Color(0xFF8B5CF6), // Purple
                ),
                UserStatCard(
                  title: 'Inactive Users',
                  count: stats.inactiveUsers,
                  icon: Icons.person_off_outlined,
                  color: const Color(0xFFEC4899), // Pink
                ),
                const SizedBox(height: 16),

                // 2. Main Users Container Card from Screenshot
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
                                'Users',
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
                                MaterialPageRoute(builder: (_) => const AddUserScreen()),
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

                      // Search Bar + Filter Icon + Show Archived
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
                          // Dropdown icon button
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

                      // 3. Body: Empty Tray Illustration or Users List
                      if (users.isEmpty)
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
                                  'No users found',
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
                        ...users.map((u) => UserCard(user: u, onTap: () {})),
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
