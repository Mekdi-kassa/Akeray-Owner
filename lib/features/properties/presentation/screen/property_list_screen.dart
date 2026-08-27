import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/property_provider.dart';
import '../widget/property_widget.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';
import 'package:akeray_owners/core/widgets/empty_state_view.dart';
import 'add_property_screen.dart';

class PropertyListScreen extends StatefulWidget {
  const PropertyListScreen({super.key});

  @override
  State<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends State<PropertyListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProperties();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProperties() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await Provider.of<PropertyProvider>(context, listen: false)
        .fetchProperties(ownerId: auth.activeOwnerId);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Properties', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 26),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<PropertyProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.properties.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final stats = provider.stats;
          final properties = provider.filteredProperties.where((p) {
            if (_searchQuery.isEmpty) return true;
            return p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                (p.subCity != null && p.subCity!.toLowerCase().contains(_searchQuery.toLowerCase()));
          }).toList();

          return RefreshIndicator(
            onRefresh: _loadProperties,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Stats Grid matching Image 1
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.5,
                  children: [
                    PropertyStatCard(
                      title: 'Total Properties',
                      count: stats.totalProperties,
                      icon: Icons.apartment_rounded,
                      color: const Color(0xFF3B82F6), // Royal Blue
                    ),
                    PropertyStatCard(
                      title: 'Active Properties',
                      count: stats.activeProperties,
                      icon: Icons.apartment_rounded,
                      color: const Color(0xFF8B5CF6), // Purple
                    ),
                    PropertyStatCard(
                      title: 'Inactive Properties',
                      count: stats.inactiveProperties,
                      icon: Icons.apartment_rounded,
                      color: const Color(0xFFEC4899), // Pink
                    ),
                    PropertyStatCard(
                      title: 'Active Units',
                      count: stats.activeUnits,
                      icon: Icons.view_in_ar_rounded, // 3D box cube
                      color: const Color(0xFF10B981), // Emerald Green
                    ),
                    PropertyStatCard(
                      title: 'Deactivated Units',
                      count: stats.deactivatedUnits,
                      icon: Icons.view_in_ar_rounded, // 3D box cube
                      color: const Color(0xFFF59E0B), // Amber / Orange
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 2. Search & Filter Bar
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF161E2E) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? const Color(0xFF263348) : AppColors.lightBorder,
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) => setState(() => _searchQuery = val),
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search properties...',
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                            ),
                            prefixIcon: const Icon(Icons.search_rounded, size: 20),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 3. Filter Chips (All, Active, Inactive)
                Row(
                  children: ['All', 'Active', 'Inactive'].map((tab) {
                    final isSelected = provider.filter == tab;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(tab),
                        selected: isSelected,
                        onSelected: (_) => provider.setFilter(tab),
                        backgroundColor: isDark ? const Color(0xFF161E2E) : Colors.grey.shade100,
                        selectedColor: AppColors.primary.withValues(alpha: 0.2),
                        checkmarkColor: AppColors.primary,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : (isDark ? const Color(0xFF263348) : AppColors.lightBorder),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // 4. Properties List
                if (properties.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: EmptyStateView(
                      icon: Icons.apartment_rounded,
                      title: _searchQuery.isEmpty ? 'No Properties Found' : 'No Matching Properties',
                      description: _searchQuery.isEmpty
                          ? 'Add your buildings or properties to start managing units and tenants.'
                          : 'Try changing your search term.',
                      actionText: _searchQuery.isEmpty ? 'New Property' : null,
                      onAction: _searchQuery.isEmpty
                          ? () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
                              );
                            }
                          : null,
                    ),
                  )
                else
                  ...properties.map((prop) => PropertyCard(property: prop, onTap: () {})),
              ],
            ),
          );
        },
      ),
    );
  }
}
