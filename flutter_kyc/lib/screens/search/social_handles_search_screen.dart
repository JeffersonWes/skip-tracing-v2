import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/search_provider.dart';
import '../../widgets/result_card.dart';
import '../../theme/app_theme.dart';
import 'package:uuid/uuid.dart';

/// Social Handles Lookup search screen.
///
/// Allows searching for social media handles by name and optional filters.
class SocialHandlesSearchScreen extends StatefulWidget {
  const SocialHandlesSearchScreen({super.key});

  @override
  State<SocialHandlesSearchScreen> createState() =>
      _SocialHandlesSearchScreenState();
}

class _SocialHandlesSearchScreenState extends State<SocialHandlesSearchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _locationController = TextEditingController();
  final _numberController = TextEditingController();
  final _emailController = TextEditingController();
  bool _consent = false;
  late String _checkId;

  @override
  void initState() {
    super.initState();
    _checkId = 'SOCIAL-${const Uuid().v4().substring(0, 8).toUpperCase()}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _locationController.dispose();
    _numberController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dobController.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  void _handleSearch() {
    if (_formKey.currentState?.validate() ?? false) {
      if (!_consent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please confirm consent to proceed')),
        );
        return;
      }
      context.read<SearchProvider>().searchSocialHandles(
        name: _nameController.text.trim(),
        dob: _dobController.text.trim(),
        location: _locationController.text.trim(),
        number: _numberController.text.trim(),
        email: _emailController.text.trim(),
        consent: _consent,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Social Handles Lookup')),
      body: Consumer<SearchProvider>(
        builder: (context, provider, child) {
          final result = provider.socialHandlesResult;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Form
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: AppTheme.cardDecoration,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Search Social Handles',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 24),

                        // Name input (required)
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name *',
                            hintText: 'Enter full name',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Name is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // DOB and Location row
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: 200,
                              child: TextFormField(
                                controller: _dobController,
                                readOnly: true,
                                onTap: () => _selectDate(context),
                                decoration: InputDecoration(
                                  labelText: 'Date of Birth',
                                  hintText: 'Select date',
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.calendar_today),
                                    onPressed: () => _selectDate(context),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 280,
                              child: TextFormField(
                                controller: _locationController,
                                decoration: const InputDecoration(
                                  labelText: 'Location',
                                  hintText: 'City, State, Country',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Number and Email row
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: 200,
                              child: TextFormField(
                                controller: _numberController,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Mobile Number',
                                  hintText: '+91 XXXXXXXXXX',
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 280,
                              child: TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  hintText: 'user@example.com',
                                ),
                              ),
                            ),
                            // Check ID
                            SizedBox(
                              width: 200,
                              child: TextFormField(
                                initialValue: _checkId,
                                decoration: const InputDecoration(
                                  labelText: 'Check ID',
                                ),
                                readOnly: true,
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Consent checkbox
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: _consent,
                                onChanged: (value) {
                                  setState(() => _consent = value ?? false);
                                },
                              ),
                              const Expanded(
                                child: Text(
                                  'By proceeding, I acknowledge that we have been granted explicit consent by the user to perform this check on their behalf.',
                                  style: TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Search button
                        ElevatedButton.icon(
                          onPressed: _consent && !provider.isLoading
                              ? _handleSearch
                              : null,
                          icon: provider.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.search),
                          label: Text(
                            provider.isLoading ? 'Searching...' : 'Search',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                if (provider.error != null)
                  Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        provider.error!,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  ),

                if (result != null) ...[
                  const Text(
                    'Social Handles Results',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ResultCard(
                    title: result.name ?? 'Social Profiles',
                    subtitle: result.location ?? result.email ?? '',
                    icon: Icons.share,
                    accentColor: Colors.indigo,
                    data: {
                      'Facebook': result.facebook ?? '-',
                      'Instagram': result.instagram ?? '-',
                      'LinkedIn': result.linkedin ?? '-',
                      'Twitter / X': result.twitter ?? '-',
                      if (result.email != null) 'Email': result.email,
                      if (result.number != null) 'Number': result.number,
                      if (result.location != null) 'Location': result.location,
                    },
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
