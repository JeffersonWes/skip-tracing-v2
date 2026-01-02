import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/search_form.dart';
import '../../widgets/result_card.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/search_provider.dart';

/// Address Search Screen.
/// 
/// Flask equivalent: mobile_address.html
/// Searches for addresses by mobile number.
class AddressSearchScreen extends StatelessWidget {
  const AddressSearchScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile to Address'),
      ),
      drawer: const AppDrawer(currentRoute: '/search/address'),
      body: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search form
                SearchForm(
                  title: 'Address Cache Search',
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
                    provider.searchAddress(mobile, consent);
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
                if (!provider.isLoading && provider.addressResults.isNotEmpty) ...[
                  Text(
                    'Addresses Found (${provider.addressResults.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  ...provider.addressResults.map((address) => ResultCard(
                    title: address.city ?? 'Address',
                    subtitle: address.category ?? '',
                    icon: Icons.location_on,
                    accentColor: Colors.green,
                    data: {
                      'Address': address.address,
                      'City': address.city,
                      'State': address.state,
                      'Pincode': address.pincode,
                      'Category': address.category,
                      'Reported Date': address.reportedDate?.toString().split(' ').first,
                    },
                  )),
                ],
                
                // Empty state
                if (!provider.isLoading && 
                    provider.error == null && 
                    provider.addressResults.isEmpty)
                  const EmptyState(
                    title: 'No Results Yet',
                    subtitle: 'Enter a mobile number and search to find addresses',
                    icon: Icons.location_on,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
