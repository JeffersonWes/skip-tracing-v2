import 'package:flutter/material.dart';
import '../widgets/app_drawer.dart';
import '../theme/app_theme.dart';

/// Home/Dashboard screen.
///
/// Flask equivalent: index.html
/// Displays welcome message and feature cards for quick navigation.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      drawer: const AppDrawer(currentRoute: '/'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome to KYCKART',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Skip Tracing Portal',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.white70),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Select a check from the menu to begin your search. All operations require valid user consent.',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Feature cards
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                _buildFeatureCard(
                  context,
                  icon: Icons.local_gas_station,
                  title: 'LPG Search',
                  subtitle: 'Mobile to LPG connection',
                  color: Colors.orange,
                  route: '/search/lpg',
                ),
                _buildFeatureCard(
                  context,
                  icon: Icons.account_balance,
                  title: 'UPI/Bank',
                  subtitle: 'Mobile to banking details',
                  color: Colors.blue,
                  route: '/search/upi',
                ),
                _buildFeatureCard(
                  context,
                  icon: Icons.location_on,
                  title: 'Address',
                  subtitle: 'Mobile to address lookup',
                  color: Colors.green,
                  route: '/search/address',
                ),
                _buildFeatureCard(
                  context,
                  icon: Icons.credit_card,
                  title: 'Prefill Pro',
                  subtitle: 'Comprehensive profile data',
                  color: Colors.purple,
                  route: '/search/prefill',
                ),
                _buildFeatureCard(
                  context,
                  icon: Icons.work,
                  title: 'Employment',
                  subtitle: 'Employment records search',
                  color: Colors.teal,
                  route: '/search/employment',
                ),
                _buildFeatureCard(
                  context,
                  icon: Icons.badge,
                  title: 'PAN Search',
                  subtitle: 'PAN to mobile lookup',
                  color: Colors.indigo,
                  route: '/search/pan',
                ),
                _buildFeatureCard(
                  context,
                  icon: Icons.person_search,
                  title: 'Skip Tracing',
                  subtitle: 'Comprehensive data lookup',
                  color: Colors.deepPurple,
                  route: '/search/skip-tracing',
                ),
                _buildFeatureCard(
                  context,
                  icon: Icons.share,
                  title: 'Social Handles',
                  subtitle: 'Social media lookup',
                  color: Colors.pink,
                  route: '/search/social-handles',
                ),
                _buildFeatureCard(
                  context,
                  icon: Icons.table_chart,
                  title: 'Bulk Lookup',
                  subtitle: 'Excel batch processing',
                  color: Colors.brown,
                  route: '/bulk',
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Disclaimer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.amber.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Disclaimer: The information is provided "AS-IS". Users are responsible for using all Personally Identifiable Information (PII) lawfully with proper consent.',
                      style: TextStyle(
                        color: Colors.amber.shade900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String route,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, route),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
