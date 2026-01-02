import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/search_form.dart';
import '../../widgets/result_card.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/search_provider.dart';

/// Employment Search Screen.
/// 
/// Flask equivalent: mobile_employment.html
/// Searches for employment/EPFO records by mobile number.
class EmploymentSearchScreen extends StatelessWidget {
  const EmploymentSearchScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employment Search'),
      ),
      drawer: const AppDrawer(currentRoute: '/search/employment'),
      body: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search form
                SearchForm(
                  title: 'Employment Records Search',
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
                    provider.searchEmployment(mobile, consent);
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
                if (!provider.isLoading && provider.employmentResults.isNotEmpty) ...[
                  Text(
                    'Employment Records Found (${provider.employmentResults.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  ...provider.employmentResults.map((emp) => ResultCard(
                    title: emp.employerName ?? 'Employment Record',
                    subtitle: emp.uan ?? '',
                    icon: Icons.work,
                    accentColor: Colors.teal,
                    data: {
                      'UAN': emp.uan,
                      'Member Name': emp.memberName,
                      'Employer': emp.employerName,
                      'Employer Code': emp.employerCode,
                      'Date of Joining': emp.dateOfJoining?.toString().split(' ').first,
                      'Status': emp.status,
                      'Last Contribution': emp.lastContributionMonth,
                    },
                  )),
                ],
                
                // Empty state
                if (!provider.isLoading && 
                    provider.error == null && 
                    provider.employmentResults.isEmpty)
                  const EmptyState(
                    title: 'No Results Yet',
                    subtitle: 'Enter a mobile number and search to find employment records',
                    icon: Icons.work,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
