import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/admin_provider.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';

/// Admin User Detail Screen.
///
/// Flask equivalent: admin_user_detail.html
/// Shows user profile and expandable feature sections (LPG, UPI, Employment, Address, PAN, Credit).
class UserDetailScreen extends StatefulWidget {
  final int userId;

  const UserDetailScreen({super.key, required this.userId});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  final List<String> _expandedFeatures = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadUser(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              Navigator.pushReplacementNamed(context, '/admin/users'),
        ),
      ),
      body: Consumer<AdminProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedUser == null) {
            return const LoadingWidget(message: 'Loading user...');
          }

          if (provider.selectedUser == null) {
            return const EmptyState(
              title: 'User Not Found',
              icon: Icons.person_off,
            );
          }

          final user = provider.selectedUser!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Error banner
                if (provider.error != null)
                  ErrorBanner(
                    message: provider.error!,
                    onDismiss: provider.clearError,
                  ),

                // Basic Profile Card
                _buildProfileCard(context, user, provider),

                const SizedBox(height: 24),

                // Feature Sections
                Text(
                  'Attached Data',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),

                _buildFeatureSection(
                  context,
                  provider,
                  'lpg',
                  title: 'LPG Connections',
                  icon: Icons.local_gas_station,
                  color: Colors.orange,
                  fields: [
                    _Field('consumer_id', 'Consumer ID'),
                    _Field('name', 'Name'),
                    _Field('address', 'Address', isTextarea: true),
                    _Field('provider', 'Provider'),
                    _Field('status', 'Status'),
                    _Field('distributor_code', 'Distributor Code'),
                    _Field('distributor_name', 'Distributor Name'),
                    _Field('distributor_contact', 'Distributor Contact'),
                  ],
                ),

                _buildFeatureSection(
                  context,
                  provider,
                  'upi',
                  title: 'UPI Accounts',
                  icon: Icons.account_balance,
                  color: Colors.blue,
                  fields: [
                    _Field('upi_id', 'UPI ID'),
                    _Field('account_holder_name', 'Account Holder'),
                    _Field('account_type', 'Account Type'),
                    _Field('ifsc_code', 'IFSC Code'),
                    _Field('bank_name', 'Bank Name'),
                    _Field('bank_address', 'Bank Address', isTextarea: true),
                  ],
                ),

                _buildFeatureSection(
                  context,
                  provider,
                  'employment',
                  title: 'Employment Records',
                  icon: Icons.work,
                  color: Colors.teal,
                  fields: [
                    _Field('uan', 'UAN'),
                    _Field('member_name', 'Member Name'),
                    _Field('employer_name', 'Employer Name'),
                    _Field('employer_code', 'Employer Code'),
                    _Field('date_of_joining', 'Date of Joining', isDate: true),
                    _Field('status', 'Status'),
                    _Field('last_contribution_month', 'Last Contribution'),
                  ],
                ),

                _buildFeatureSection(
                  context,
                  provider,
                  'address',
                  title: 'Addresses',
                  icon: Icons.location_on,
                  color: Colors.green,
                  fields: [
                    _Field('address', 'Address', isTextarea: true),
                    _Field('city', 'City'),
                    _Field('state', 'State'),
                    _Field('pincode', 'Pincode'),
                    _Field('category', 'Category'),
                    _Field('reported_date', 'Reported Date', isDate: true),
                  ],
                ),

                _buildFeatureSection(
                  context,
                  provider,
                  'pan',
                  title: 'PAN Profiles',
                  icon: Icons.badge,
                  color: Colors.indigo,
                  fields: [
                    _Field('pan', 'PAN'),
                    _Field('full_name', 'Full Name'),
                    _Field('dob', 'Date of Birth', isDate: true),
                  ],
                ),

                _buildFeatureSection(
                  context,
                  provider,
                  'credit',
                  title: 'Credit Profile',
                  icon: Icons.credit_card,
                  color: Colors.purple,
                  fields: [
                    _Field('credit_score', 'Credit Score', isNumber: true),
                    _Field('alternate_mobiles', 'Alternate Mobiles'),
                    _Field('alternate_emails', 'Alternate Emails'),
                  ],
                ),

                _buildFeatureSection(
                  context,
                  provider,
                  'skip_tracing',
                  title: 'Skip Tracing',
                  icon: Icons.person_search,
                  color: Colors.deepPurple,
                  fields: [
                    _Field(
                      'current_address',
                      'Current Address',
                      isTextarea: true,
                    ),
                    _Field(
                      'previous_address',
                      'Previous Address',
                      isTextarea: true,
                    ),
                    _Field('court_record', 'Court Record'),
                    _Field('employment_history', 'Employment History'),
                    _Field('phone_numbers', 'Phone Numbers'),
                    _Field('ecommerce_platforms', 'E-Commerce Platforms'),
                    _Field(
                      'ecommerce_delivery_address',
                      'Delivery Address',
                      isTextarea: true,
                    ),
                  ],
                ),

                _buildFeatureSection(
                  context,
                  provider,
                  'social_handles',
                  title: 'Social Handles',
                  icon: Icons.share,
                  color: Colors.pink,
                  fields: [
                    _Field('name', 'Name'),
                    _Field('dob', 'Date of Birth', isDate: true),
                    _Field('location', 'Location'),
                    _Field('number', 'Mobile Number'),
                    _Field('email', 'Email'),
                    _Field('facebook', 'Facebook'),
                    _Field('instagram', 'Instagram'),
                    _Field('linkedin', 'LinkedIn'),
                    _Field('twitter', 'Twitter / X'),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    User user,
    AdminProvider provider,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 40),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user.mobile,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: () =>
                    _showEditProfileDialog(context, user, provider),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildProfileItem('PAN', user.pan),
                _buildProfileDivider(),
                _buildProfileItem(
                  'DOB',
                  user.dob != null
                      ? DateFormat('MMM d, yyyy').format(user.dob!)
                      : null,
                ),
                _buildProfileDivider(),
                _buildProfileItem('Email', user.email),
                _buildProfileDivider(),
                _buildProfileItem('Gender', user.gender),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileItem(String label, String? value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value ?? '-',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDivider() {
    return Container(
      width: 1,
      height: 30,
      color: Colors.white.withValues(alpha: 0.2),
    );
  }

  Widget _buildFeatureSection(
    BuildContext context,
    AdminProvider provider,
    String feature, {
    required String title,
    required IconData icon,
    required Color color,
    required List<_Field> fields,
  }) {
    final isExpanded = _expandedFeatures.contains(feature);
    final data = provider.getFeatureDataForType(feature);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedFeatures.remove(feature);
                } else {
                  _expandedFeatures.add(feature);
                  provider.loadFeatureData(widget.userId, feature);
                }
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),

          // Content
          if (isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (data.isEmpty)
                    Text(
                      'No data found for this user.',
                      style: TextStyle(color: Colors.grey.shade500),
                    )
                  else
                    ...data.map((record) {
                      print(
                        '🎨 [UI] Building card for ${feature} ID: ${record['id']}, Val: ${record.values.take(2)}',
                      );
                      return _buildRecordCard(
                        context,
                        provider,
                        feature,
                        record,
                        fields,
                        color,
                      );
                    }),

                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _showFeatureDialog(
                      context,
                      provider,
                      feature,
                      fields,
                      null,
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text('Add $title'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecordCard(
    BuildContext context,
    AdminProvider provider,
    String feature,
    Map<String, dynamic> record,
    List<_Field> fields,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          ...fields.map(
            (field) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      field.label,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _formatValue(record[field.key], field.isDate),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _showFeatureDialog(
                  context,
                  provider,
                  feature,
                  fields,
                  record,
                ),
                icon: Icon(Icons.edit, size: 16, color: color),
                label: Text('Edit', style: TextStyle(color: color)),
              ),
              TextButton.icon(
                onPressed: () => _confirmDeleteRecord(
                  context,
                  provider,
                  feature,
                  record['id'],
                ),
                icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                label: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatValue(dynamic value, bool isDate) {
    if (value == null) return '-';
    if (isDate && value is String) {
      return value.split('T').first;
    }
    return value.toString();
  }

  void _showEditProfileDialog(
    BuildContext context,
    User user,
    AdminProvider provider,
  ) {
    final formKey = GlobalKey<FormState>();
    final mobileController = TextEditingController(text: user.mobile);
    final firstNameController = TextEditingController(
      text: user.firstName ?? '',
    );
    final lastNameController = TextEditingController(text: user.lastName ?? '');
    final panController = TextEditingController(text: user.pan ?? '');
    final emailController = TextEditingController(text: user.email ?? '');
    String? gender = user.gender;
    DateTime? dob = user.dob;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Edit Profile'),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: mobileController,
                      decoration: const InputDecoration(labelText: 'Mobile *'),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: firstNameController,
                            decoration: const InputDecoration(
                              labelText: 'First Name',
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: lastNameController,
                            decoration: const InputDecoration(
                              labelText: 'Last Name',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: panController,
                      decoration: const InputDecoration(labelText: 'PAN'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: gender ?? '',
                            decoration: const InputDecoration(
                              labelText: 'Gender',
                            ),
                            items: const [
                              DropdownMenuItem(value: '', child: Text('--')),
                              DropdownMenuItem(
                                value: 'Male',
                                child: Text('Male'),
                              ),
                              DropdownMenuItem(
                                value: 'Female',
                                child: Text('Female'),
                              ),
                              DropdownMenuItem(
                                value: 'Other',
                                child: Text('Other'),
                              ),
                            ],
                            onChanged: (v) => setState(() => gender = v),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: dob ?? DateTime(1990),
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) setState(() => dob = picked);
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'DOB',
                              ),
                              child: Text(
                                dob != null
                                    ? DateFormat('yyyy-MM-dd').format(dob!)
                                    : 'Select',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final newUser = User(
                    mobile: mobileController.text,
                    firstName: firstNameController.text.isNotEmpty
                        ? firstNameController.text
                        : null,
                    lastName: lastNameController.text.isNotEmpty
                        ? lastNameController.text
                        : null,
                    pan: panController.text.isNotEmpty
                        ? panController.text
                        : null,
                    email: emailController.text.isNotEmpty
                        ? emailController.text
                        : null,
                    gender: gender?.isNotEmpty ?? false ? gender : null,
                    dob: dob,
                  );
                  await provider.updateUser(user.id!, newUser);
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeatureDialog(
    BuildContext context,
    AdminProvider provider,
    String feature,
    List<_Field> fields,
    Map<String, dynamic>? record,
  ) {
    final formKey = GlobalKey<FormState>();
    final controllers = <String, TextEditingController>{};
    final dateValues = <String, DateTime?>{};

    for (final field in fields) {
      if (field.isDate) {
        dateValues[field.key] = record != null && record[field.key] != null
            ? DateTime.tryParse(record[field.key].toString())
            : null;
      } else {
        controllers[field.key] = TextEditingController(
          text: record?[field.key]?.toString() ?? '',
        );
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(record == null ? 'Add Record' : 'Edit Record'),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: fields.map((field) {
                    if (field.isDate) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate:
                                  dateValues[field.key] ?? DateTime.now(),
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            );
                            if (picked != null) {
                              setState(() => dateValues[field.key] = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(labelText: field.label),
                            child: Text(
                              dateValues[field.key] != null
                                  ? DateFormat(
                                      'yyyy-MM-dd',
                                    ).format(dateValues[field.key]!)
                                  : 'Select date',
                            ),
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: TextFormField(
                        controller: controllers[field.key],
                        decoration: InputDecoration(labelText: field.label),
                        maxLines: field.isTextarea ? 3 : 1,
                        keyboardType: field.isNumber
                            ? TextInputType.number
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final data = <String, dynamic>{};
                for (final field in fields) {
                  if (field.isDate) {
                    data[field.key] = dateValues[field.key]
                        ?.toIso8601String()
                        .split('T')
                        .first;
                  } else {
                    data[field.key] = controllers[field.key]?.text;
                  }
                }

                bool success;
                if (record == null) {
                  success = await provider.addFeatureData(
                    widget.userId,
                    feature,
                    data,
                  );
                } else {
                  success = await provider.updateFeatureData(
                    widget.userId,
                    feature,
                    record['id'],
                    data,
                  );
                }

                if (success && dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteRecord(
    BuildContext context,
    AdminProvider provider,
    String feature,
    int recordId,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Record'),
        content: const Text('Are you sure you want to delete this record?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await provider.deleteFeatureData(
                widget.userId,
                feature,
                recordId,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _Field {
  final String key;
  final String label;
  final bool isTextarea;
  final bool isDate;
  final bool isNumber;

  _Field(
    this.key,
    this.label, {
    this.isTextarea = false,
    this.isDate = false,
    this.isNumber = false,
  });
}
