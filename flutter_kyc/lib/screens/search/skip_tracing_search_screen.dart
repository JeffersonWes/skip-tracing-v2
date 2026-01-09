import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/search_form.dart';
import '../../widgets/result_card.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/search_provider.dart';

/// Skip Tracing Search Screen.
///
/// Flask equivalent: mobile_skip_tracing.html
/// Searches for comprehensive skip tracing data by mobile number.
class SkipTracingSearchScreen extends StatelessWidget {
  const SkipTracingSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skip Tracing API')),
      drawer: const AppDrawer(currentRoute: '/search/skip-tracing'),
      body: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search form
                SearchForm(
                  title: 'Skip Tracing API',
                  inputLabel: 'Enter Mobile No',
                  inputHint: '+91 XXXXXXXXXX',
                  isLoading: provider.isLoading,
                  validator: (value) {
                    // Allow various mobile formats
                    final cleanMobile = value.replaceAll(
                      RegExp(r'[\s\+\-]'),
                      '',
                    );
                    if (cleanMobile.length < 10 ||
                        !RegExp(r'^\d+$').hasMatch(cleanMobile)) {
                      return 'Enter a valid mobile number';
                    }
                    return null;
                  },
                  onSearch: (mobile, _, __, consent) {
                    provider.searchSkipTracing(mobile, consent);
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
                if (!provider.isLoading &&
                    provider.skipTracingResult != null) ...[
                  Text(
                    'Skip Tracing API Results',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  ResultCard(
                    title: 'Skip Tracing API',
                    subtitle: provider.skipTracingResult!.mobile ?? '',
                    icon: Icons.person_search,
                    accentColor: Colors.indigo,
                    data: {
                      'Current Address':
                          provider.skipTracingResult!.currentAddress,
                      'Previous Address':
                          provider.skipTracingResult!.previousAddress,
                      'Court Record': provider.skipTracingResult!.courtRecord,
                      'Employment History':
                          provider.skipTracingResult!.employmentHistory,
                      'Phone number': provider.skipTracingResult!.phoneNumbers
                          ?.join(', '),
                      'E-Commerce Data':
                          provider.skipTracingResult!.formattedEcommerceData,
                    },
                  ),
                ],

                // Empty state
                if (!provider.isLoading &&
                    provider.error == null &&
                    provider.skipTracingResult == null)
                  const EmptyState(
                    title: 'No Results Yet',
                    subtitle:
                        'Enter a mobile number and search to find skip tracing data',
                    icon: Icons.person_search,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
