import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/search_form.dart';
import '../../widgets/result_card.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/search_provider.dart';

/// PAN to Mobile Search Screen.
/// 
/// Flask equivalent: pan_mobile.html
/// Searches for mobile number linked to PAN.
class PanMobileSearchScreen extends StatelessWidget {
  const PanMobileSearchScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PAN to Mobile'),
      ),
      drawer: const AppDrawer(currentRoute: '/search/pan'),
      body: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search form
                SearchForm(
                  title: 'PAN to Mobile Lookup',
                  inputLabel: 'PAN Number',
                  inputHint: 'Enter 10 character PAN',
                  isLoading: provider.isLoading,
                  validator: (value) {
                    final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
                    if (!panRegex.hasMatch(value.toUpperCase())) {
                      return 'Enter a valid PAN (e.g. ABCDE1234F)';
                    }
                    return null;
                  },
                  onSearch: (pan, _, __, consent) {
                    provider.searchPANMobile(pan, consent);
                  },
                ),
                
                const SizedBox(height: 24),
                
                // Error display
                if (provider.error != null)
                  ErrorBanner(
                    message: provider.error!,
                    onDismiss: provider.clearError,
                  ),
                
                // Results
                if (!provider.isLoading && provider.panResult != null) ...[
                  Text(
                    'PAN Profile Found',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  ResultCard(
                    title: provider.panResult!.fullName ?? 'PAN Profile',
                    subtitle: provider.panResult!.pan ?? '',
                    icon: Icons.badge,
                    accentColor: Colors.indigo,
                    data: {
                      'PAN': provider.panResult!.pan,
                      'Full Name': provider.panResult!.fullName,
                      'Date of Birth': provider.panResult!.dob?.toString().split(' ').first,
                      'Linked Mobile': provider.panResult!.linkedMobile,
                    },
                  ),
                ],
                
                // Empty state
                if (!provider.isLoading && 
                    provider.error == null && 
                    provider.panResult == null)
                  const EmptyState(
                    title: 'No Results Yet',
                    subtitle: 'Enter a PAN number and search to find linked mobile',
                    icon: Icons.badge,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
