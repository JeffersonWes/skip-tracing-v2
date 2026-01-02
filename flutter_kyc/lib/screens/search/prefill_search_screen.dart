import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/search_form.dart';
import '../../widgets/result_card.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/search_provider.dart';
import '../../theme/app_theme.dart';

/// Prefill Search Screen.
/// 
/// Flask equivalent: mobile_prefill.html
/// Comprehensive search returning profile, documents, contacts, and addresses.
class PrefillSearchScreen extends StatelessWidget {
  const PrefillSearchScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prefill Pro'),
      ),
      drawer: const AppDrawer(currentRoute: '/search/prefill'),
      body: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search form with additional fields
                SearchForm(
                  title: 'Credit Prefill Checks',
                  inputLabel: 'Mobile Number *',
                  inputHint: 'Enter 10 digit mobile',
                  secondaryInputLabel: 'First Name *',
                  secondaryInputHint: 'Enter first name',
                  tertiaryInputLabel: 'Last Name (Optional)',
                  tertiaryInputHint: 'Enter last name',
                  isLoading: provider.isLoading,
                  validator: (value) {
                    if (value.length != 10 || !RegExp(r'^\d+$').hasMatch(value)) {
                      return 'Enter a valid 10-digit mobile number';
                    }
                    return null;
                  },
                  onSearch: (mobile, firstName, lastName, consent) {
                    if (firstName != null && firstName.isNotEmpty) {
                      provider.searchPrefill(mobile, firstName, lastName, consent);
                    }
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
                if (!provider.isLoading && provider.prefillResult != null)
                  _buildResults(context, provider),
                
                // Empty state
                if (!provider.isLoading && 
                    provider.error == null && 
                    provider.prefillResult == null)
                  const EmptyState(
                    title: 'No Results Yet',
                    subtitle: 'Enter mobile, first name and search for comprehensive data',
                    icon: Icons.credit_card,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildResults(BuildContext context, SearchProvider provider) {
    final profile = provider.prefillResult!.profile;
    final addresses = provider.prefillResult!.addresses;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Personal Details
        Text(
          'Personal Details',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 12),
        InfoCard(
          title: 'Profile Information',
          icon: Icons.person,
          data: {
            'Mobile No': profile.mobile,
            'Full Name': profile.fullName,
            'Gender': profile.gender,
            'DOB': profile.dob?.toString().split(' ').first,
            'Email': profile.email,
            'Credit Score': profile.creditScore?.toString(),
          },
        ),
        
        const SizedBox(height: 24),
        
        // Official Documents
        Text(
          'Official Documents',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 12),
        InfoCard(
          title: 'Documents',
          icon: Icons.description,
          data: {
            'PAN': profile.pan,
          },
        ),
        
        const SizedBox(height: 24),
        
        // Alternate Contacts
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alternate Mobile Numbers',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration,
                    child: profile.alternateMobiles.isEmpty
                        ? Text(
                            'None',
                            style: TextStyle(color: Colors.grey.shade500),
                          )
                        : Column(
                            children: profile.alternateMobiles
                                .map((m) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.phone, size: 16, color: Colors.grey),
                                          const SizedBox(width: 8),
                                          Text(m),
                                        ],
                                      ),
                                    ))
                                .toList(),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alternate Emails',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration,
                    child: profile.alternateEmails.isEmpty
                        ? Text(
                            'None',
                            style: TextStyle(color: Colors.grey.shade500),
                          )
                        : Column(
                            children: profile.alternateEmails
                                .map((e) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.email, size: 16, color: Colors.grey),
                                          const SizedBox(width: 8),
                                          Flexible(child: Text(e)),
                                        ],
                                      ),
                                    ))
                                .toList(),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // Addresses table
        Text(
          'Addresses',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: AppTheme.cardDecoration,
          child: addresses.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No addresses found',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('No')),
                      DataColumn(label: Text('Address')),
                      DataColumn(label: Text('City')),
                      DataColumn(label: Text('State')),
                      DataColumn(label: Text('Pincode')),
                      DataColumn(label: Text('Reported Date')),
                    ],
                    rows: addresses.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final addr = entry.value;
                      return DataRow(cells: [
                        DataCell(Text('${idx + 1}')),
                        DataCell(Text(addr.address ?? '-')),
                        DataCell(Text(addr.city ?? '-')),
                        DataCell(Text(addr.state ?? '-')),
                        DataCell(Text(addr.pincode ?? '-')),
                        DataCell(Text(addr.reportedDate?.toString().split(' ').first ?? '-')),
                      ]);
                    }).toList(),
                  ),
                ),
        ),
      ],
    );
  }
}
