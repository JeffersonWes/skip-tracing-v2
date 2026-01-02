import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';

/// Reusable search form widget with consent checkbox.
/// 
/// Used across all search screens, matching Flask's search form pattern.
class SearchForm extends StatefulWidget {
  final String title;
  final String inputLabel;
  final String inputHint;
  final String? secondaryInputLabel;
  final String? secondaryInputHint;
  final String? tertiaryInputLabel;
  final String? tertiaryInputHint;
  final bool isLoading;
  final String? Function(String)? validator;
  final void Function(String value, String? secondaryValue, String? tertiaryValue, bool consent) onSearch;
  
  const SearchForm({
    super.key,
    required this.title,
    required this.inputLabel,
    required this.inputHint,
    this.secondaryInputLabel,
    this.secondaryInputHint,
    this.tertiaryInputLabel,
    this.tertiaryInputHint,
    required this.isLoading,
    this.validator,
    required this.onSearch,
  });
  
  @override
  State<SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<SearchForm> {
  final _formKey = GlobalKey<FormState>();
  final _primaryController = TextEditingController();
  final _secondaryController = TextEditingController();
  final _tertiaryController = TextEditingController();
  bool _consent = false;
  late String _checkId;
  
  @override
  void initState() {
    super.initState();
    _generateCheckId();
  }
  
  void _generateCheckId() {
    _checkId = 'CHECK-${const Uuid().v4().substring(0, 8).toUpperCase()}';
  }
  
  @override
  void dispose() {
    _primaryController.dispose();
    _secondaryController.dispose();
    _tertiaryController.dispose();
    super.dispose();
  }
  
  void _handleSearch() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSearch(
        _primaryController.text.trim(),
        widget.secondaryInputLabel != null ? _secondaryController.text.trim() : null,
        widget.tertiaryInputLabel != null ? _tertiaryController.text.trim() : null,
        _consent,
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.cardDecoration,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            
            // Input fields row
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                // Primary input
                SizedBox(
                  width: 280,
                  child: TextFormField(
                    controller: _primaryController,
                    decoration: InputDecoration(
                      labelText: widget.inputLabel,
                      hintText: widget.inputHint,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'This field is required';
                      }
                      if (widget.validator != null) {
                        return widget.validator!(value);
                      }
                      return null;
                    },
                  ),
                ),
                
                // Secondary input (if provided)
                if (widget.secondaryInputLabel != null)
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      controller: _secondaryController,
                      decoration: InputDecoration(
                        labelText: widget.secondaryInputLabel,
                        hintText: widget.secondaryInputHint,
                      ),
                      validator: widget.secondaryInputLabel!.contains('*')
                          ? (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'This field is required';
                              }
                              return null;
                            }
                          : null,
                    ),
                  ),
                
                // Tertiary input (if provided)
                if (widget.tertiaryInputLabel != null)
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      controller: _tertiaryController,
                      decoration: InputDecoration(
                        labelText: widget.tertiaryInputLabel,
                        hintText: widget.tertiaryInputHint,
                      ),
                    ),
                  ),
                
                // Check ID (readonly)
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
                  Expanded(
                    child: Text(
                      'By proceeding, I acknowledge that we have been granted explicit consent by the user to perform this check on their behalf.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Search button
            ElevatedButton.icon(
              onPressed: _consent && !widget.isLoading ? _handleSearch : null,
              icon: widget.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.search),
              label: Text(widget.isLoading ? 'Searching...' : 'Search'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
