import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Navigation drawer for the KYC application.
///
/// Replicates the Flask base.html sidebar with sections:
/// - Mobile Checks (LPG, Address, UPI)
/// - Credit Prefill Checks
/// - Employment Checks
/// - Other Checks (PAN to Mobile)
/// - Admin (User Management)
class AppDrawer extends StatelessWidget {
  final String currentRoute;

  const AppDrawer({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header with logo
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.verified_user,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'KYCKART',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Skip Tracing Portal',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Navigation items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildNavItem(
                  context,
                  icon: Icons.dashboard,
                  label: 'Dashboard',
                  route: '/',
                ),

                const Divider(height: 16),

                _buildSectionLabel('Mobile Checks'),
                _buildNavItem(
                  context,
                  icon: Icons.local_gas_station,
                  label: 'Mobile to LPG',
                  route: '/search/lpg',
                ),
                _buildNavItem(
                  context,
                  icon: Icons.location_on,
                  label: 'Mobile to Address',
                  route: '/search/address',
                ),
                _buildNavItem(
                  context,
                  icon: Icons.account_balance,
                  label: 'Mobile to UPI/Bank',
                  route: '/search/upi',
                ),

                _buildSectionLabel('Credit Prefill'),
                _buildNavItem(
                  context,
                  icon: Icons.credit_card,
                  label: 'Prefill Pro',
                  route: '/search/prefill',
                ),

                _buildSectionLabel('Employment'),
                _buildNavItem(
                  context,
                  icon: Icons.work,
                  label: 'Employment Search',
                  route: '/search/employment',
                ),

                _buildSectionLabel('Other Checks'),
                _buildNavItem(
                  context,
                  icon: Icons.badge,
                  label: 'PAN to Mobile',
                  route: '/search/pan',
                ),
                _buildNavItem(
                  context,
                  icon: Icons.person_search,
                  label: 'Skip Tracing API',
                  route: '/search/skip-tracing',
                ),
                _buildNavItem(
                  context,
                  icon: Icons.share,
                  label: 'Social Handles Lookup',
                  route: '/search/social-handles',
                ),

                _buildSectionLabel('Bulk Processing'),
                _buildNavItem(
                  context,
                  icon: Icons.table_chart,
                  label: 'Bulk Excel Lookup',
                  route: '/bulk',
                ),

                const Divider(height: 32),

                _buildSectionLabel('Admin'),
                _buildNavItem(
                  context,
                  icon: Icons.manage_accounts,
                  label: 'User Management',
                  route: '/admin/users',
                ),
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              '© 2026 KYCKART',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String route,
  }) {
    final isSelected = currentRoute == route;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isSelected
            ? AppTheme.primaryColor.withValues(alpha: 0.1)
            : Colors.transparent,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? AppTheme.primaryColor : Colors.grey.shade600,
          size: 22,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade800,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        selected: isSelected,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          Navigator.pop(context);
          if (currentRoute != route) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
      ),
    );
  }
}
