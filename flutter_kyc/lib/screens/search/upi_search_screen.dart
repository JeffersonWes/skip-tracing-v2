import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/search_form.dart';
import '../../widgets/result_card.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/search_provider.dart';
import '../../models/upi_account.dart';

/// UPI/Bank Search Screen.
/// 
/// Flask equivalent: mobile_upi.html
/// Searches for UPI accounts and bank details by mobile number.
class UpiSearchScreen extends StatefulWidget {
  const UpiSearchScreen({super.key});
  
  @override
  State<UpiSearchScreen> createState() => _UpiSearchScreenState();
}

class _UpiSearchScreenState extends State<UpiSearchScreen> {
  UpiAccount? _selectedAccount;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile to UPI/Bank'),
      ),
      drawer: const AppDrawer(currentRoute: '/search/upi'),
      body: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search form
                SearchForm(
                  title: 'Mobile → UPI → IFSC',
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
                    setState(() => _selectedAccount = null);
                    provider.searchUPI(mobile, consent);
                  },
                ),
                
                const SizedBox(height: 24),
                
                // Error display
                if (provider.error != null)
                  ErrorBanner(
                    message: provider.error!,
                    onDismiss: provider.clearError,
                  ),
                
                // Results - UPI list
                if (!provider.isLoading && provider.upiResults.isNotEmpty) ...[
                  Text(
                    'UPI IDs Found (${provider.upiResults.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Click on a UPI ID to view bank details',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  
                  // UPI ID list
                  ...provider.upiResults.map((upi) => _buildUpiListItem(upi)),
                  
                  // Selected account details
                  if (_selectedAccount != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Banking Details',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    InfoCard(
                      title: 'Account Information',
                      icon: Icons.account_balance,
                      data: {
                        'UPI ID': _selectedAccount!.upiId,
                        'Holder Name': _selectedAccount!.accountHolderName,
                        'Bank Name': _selectedAccount!.bankName,
                        'IFSC Code': _selectedAccount!.ifscCode,
                        'Account Type': _selectedAccount!.accountType,
                        'Bank Address': _selectedAccount!.bankAddress,
                      },
                    ),
                  ],
                ],
                
                // Empty state
                if (!provider.isLoading && 
                    provider.error == null && 
                    provider.upiResults.isEmpty)
                  const EmptyState(
                    title: 'No Results Yet',
                    subtitle: 'Enter a mobile number and search to find UPI accounts',
                    icon: Icons.account_balance,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildUpiListItem(UpiAccount upi) {
    final isSelected = _selectedAccount?.upiId == upi.upiId;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? Colors.blue : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.payment, color: Colors.blue),
        ),
        title: Text(
          upi.upiId ?? 'Unknown UPI',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(upi.accountHolderName ?? ''),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          setState(() => _selectedAccount = upi);
        },
      ),
    );
  }
}
