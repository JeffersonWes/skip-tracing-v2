import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/search_form.dart';
import '../../widgets/result_card.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/search_provider.dart';

/// LPG Search Screen.
/// 
/// Flask equivalent: mobile_lpg.html
/// Searches for LPG connections by mobile number.
class LpgSearchScreen extends StatelessWidget {
  const LpgSearchScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile to LPG'),
      ),
      drawer: const AppDrawer(currentRoute: '/search/lpg'),
      body: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search form
                SearchForm(
                  title: 'LPG Connection Search',
                  inputLabel: 'Mobile Number',
                  inputHint: 'Enter 10 digit mobile',
                  isLoading: provider.isLoading,
                  validator: (value) {
                    if (value.length != 10 || !RegExp(r'^\d+$').hasMatch(value)) {
                      return 'Enter a valid 10-digit mobile number';
                    }
                    return null;
                  },
                  onSearch: (mobile, _, __, consent) {
                    provider.searchLPG(mobile, consent);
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
                if (!provider.isLoading && provider.lpgResults.isNotEmpty) ...[
                  Text(
                    'LPG Connections Found (${provider.lpgResults.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  ...provider.lpgResults.map((lpg) => ResultCard(
                    title: lpg.name ?? 'LPG Connection',
                    subtitle: lpg.consumerId ?? '',
                    icon: Icons.local_gas_station,
                    accentColor: Colors.orange,
                    data: {
                      'Consumer ID': lpg.consumerId,
                      'Name': lpg.name,
                      'Address': lpg.address,
                      'Mobile': lpg.mobile,
                      'Provider': lpg.provider,
                      'Status': lpg.status,
                      'Connection Type': lpg.connectionType,
                      'Distributor': '${lpg.distributorName ?? "-"} (${lpg.distributorCode ?? "-"})',
                      'Distributor Contact': lpg.distributorContact,
                    },
                  )),
                ],
                
                // Empty state
                if (!provider.isLoading && 
                    provider.error == null && 
                    provider.lpgResults.isEmpty)
                  const EmptyState(
                    title: 'No Results Yet',
                    subtitle: 'Enter a mobile number and search to find LPG connections',
                    icon: Icons.local_gas_station,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
