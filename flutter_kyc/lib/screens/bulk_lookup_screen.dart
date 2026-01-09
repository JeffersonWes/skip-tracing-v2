import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' as xl;
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';

/// Bulk Excel Lookup screen for batch processing.
///
/// Allows users to upload an Excel file, select features to query,
/// and download results as an Excel file.
class BulkLookupScreen extends StatefulWidget {
  const BulkLookupScreen({super.key});

  @override
  State<BulkLookupScreen> createState() => _BulkLookupScreenState();
}

class _BulkLookupScreenState extends State<BulkLookupScreen> {
  final ApiClient _client = ApiClient();

  List<Map<String, dynamic>> _parsedRows = [];
  String? _fileName;
  bool _isProcessing = false;
  double _progress = 0;
  String? _error;
  List<Map<String, dynamic>>? _results;
  bool _consent = false;

  // Feature selections
  final Map<String, bool> _selectedFeatures = {
    'lpg': false,
    'upi': false,
    'address': false,
    'employment': false,
    'skip_tracing': false,
    'social_handles': false,
    'pan_mobile': false,
  };

  final Map<String, String> _featureLabels = {
    'lpg': 'LPG Connection',
    'upi': 'UPI/Bank Details',
    'address': 'Address (Cache)',
    'employment': 'Employment Records',
    'skip_tracing': 'Skip Tracing',
    'social_handles': 'Social Handles',
    'pan_mobile': 'PAN to Mobile',
  };

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final bytes = await file.readAsBytes();
        final excel = xl.Excel.decodeBytes(bytes);

        final sheet = excel.tables[excel.tables.keys.first];
        if (sheet == null || sheet.rows.isEmpty) {
          setState(() => _error = 'Empty or invalid Excel file');
          return;
        }

        // Parse headers (first row)
        final headers = sheet.rows.first
            .map((cell) => cell?.value?.toString().toLowerCase() ?? '')
            .toList();

        // Parse data rows
        final rows = <Map<String, dynamic>>[];
        for (var i = 1; i < sheet.rows.length; i++) {
          final row = sheet.rows[i];
          final rowData = <String, dynamic>{};

          for (var j = 0; j < headers.length; j++) {
            final header = headers[j];
            final value = row.length > j ? row[j]?.value?.toString() ?? '' : '';

            if (header.contains('name'))
              rowData['name'] = value;
            else if (header.contains('phone') || header.contains('mobile'))
              rowData['phone'] = value;
            else if (header.contains('dob') || header.contains('birth'))
              rowData['dob'] = value;
            else if (header.contains('email'))
              rowData['email'] = value;
            else if (header.contains('location') || header.contains('city'))
              rowData['location'] = value;
            else if (header.contains('pan'))
              rowData['pan'] = value;
          }

          if (rowData.isNotEmpty) rows.add(rowData);
        }

        setState(() {
          _fileName = result.files.single.name;
          _parsedRows = rows;
          _error = null;
          _results = null;
        });
      }
    } catch (e) {
      setState(() => _error = 'Error reading file: $e');
    }
  }

  bool get _canProcess {
    return _parsedRows.isNotEmpty &&
        _consent &&
        _selectedFeatures.values.any((v) => v);
  }

  Future<void> _processData() async {
    setState(() {
      _isProcessing = true;
      _progress = 0;
      _error = null;
    });

    try {
      final features = _selectedFeatures.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      final response = await _client.post(
        '/bulk/process',
        data: {'rows': _parsedRows, 'features': features, 'consent': true},
      );

      setState(() {
        _results = List<Map<String, dynamic>>.from(response);
        _progress = 1.0;
      });
    } catch (e) {
      setState(() => _error = 'Error processing: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  /// Returns the number of columns for each feature in the Excel output
  int _getFeatureColCount(String feature) {
    switch (feature) {
      case 'lpg':
        return 5; // ConsumerID, Name, Address, Provider, Status
      case 'upi':
        return 4; // ID, Holder, Bank, IFSC
      case 'address':
        return 4; // Address, City, State, Pincode
      case 'employment':
        return 4; // UAN, Name, Employer, Status
      case 'skip_tracing':
        return 4; // CurrAddr, PrevAddr, Court, EmpHistory
      case 'social_handles':
        return 4; // Facebook, Instagram, LinkedIn, Twitter
      case 'pan_mobile':
        return 4; // PAN, Name, DOB, Mobile
      default:
        return 1;
    }
  }

  Future<void> _exportResults() async {
    if (_results == null) return;

    try {
      final excel = xl.Excel.createExcel();
      final sheet = excel['Results'];

      // Headers - match Flask implementation
      final features = _selectedFeatures.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      final headers = ['Name', 'Phone', 'DOB', 'Email', 'Location', 'PAN'];

      // Add feature-specific headers (matching Flask feature_headers)
      for (final feat in features) {
        switch (feat) {
          case 'lpg':
            headers.addAll([
              'LPG_ConsumerID',
              'LPG_Name',
              'LPG_Address',
              'LPG_Provider',
              'LPG_Status',
            ]);
            break;
          case 'upi':
            headers.addAll(['UPI_ID', 'UPI_Holder', 'UPI_Bank', 'UPI_IFSC']);
            break;
          case 'address':
            headers.addAll([
              'Addr_Address',
              'Addr_City',
              'Addr_State',
              'Addr_Pincode',
            ]);
            break;
          case 'employment':
            headers.addAll([
              'Emp_UAN',
              'Emp_Name',
              'Emp_Employer',
              'Emp_Status',
            ]);
            break;
          case 'skip_tracing':
            headers.addAll([
              'Skip_CurrAddr',
              'Skip_PrevAddr',
              'Skip_Court',
              'Skip_EmpHistory',
            ]);
            break;
          case 'social_handles':
            headers.addAll([
              'Social_Facebook',
              'Social_Instagram',
              'Social_LinkedIn',
              'Social_Twitter',
            ]);
            break;
          case 'pan_mobile':
            headers.addAll(['PAN_Number', 'PAN_Name', 'PAN_DOB', 'PAN_Mobile']);
            break;
        }
      }

      sheet.appendRow(headers.map((h) => xl.TextCellValue(h)).toList());

      // Data rows
      for (final result in _results!) {
        final input = result['input'] as Map<String, dynamic>? ?? {};
        final results = result['results'] as Map<String, dynamic>? ?? {};
        final errors = result['errors'] as Map<String, dynamic>? ?? {};

        final row = <xl.CellValue>[
          xl.TextCellValue(input['name']?.toString() ?? ''),
          xl.TextCellValue(input['phone']?.toString() ?? ''),
          xl.TextCellValue(input['dob']?.toString() ?? ''),
          xl.TextCellValue(input['email']?.toString() ?? ''),
          xl.TextCellValue(input['location']?.toString() ?? ''),
          xl.TextCellValue(input['pan']?.toString() ?? ''),
        ];

        for (final feat in features) {
          final featureColCount = _getFeatureColCount(feat);

          if (errors.containsKey(feat)) {
            // Fill all columns with error message
            for (var i = 0; i < featureColCount; i++) {
              row.add(xl.TextCellValue(errors[feat].toString()));
            }
          } else if (results.containsKey(feat)) {
            final data = results[feat] as Map<String, dynamic>;
            switch (feat) {
              case 'lpg':
                row.add(
                  xl.TextCellValue(data['consumer_id']?.toString() ?? ''),
                );
                row.add(xl.TextCellValue(data['name']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['address']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['provider']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['status']?.toString() ?? ''));
                break;
              case 'upi':
                row.add(xl.TextCellValue(data['upi_id']?.toString() ?? ''));
                row.add(
                  xl.TextCellValue(
                    data['account_holder_name']?.toString() ?? '',
                  ),
                );
                row.add(xl.TextCellValue(data['bank_name']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['ifsc_code']?.toString() ?? ''));
                break;
              case 'address':
                row.add(xl.TextCellValue(data['address']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['city']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['state']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['pincode']?.toString() ?? ''));
                break;
              case 'employment':
                row.add(xl.TextCellValue(data['uan']?.toString() ?? ''));
                row.add(
                  xl.TextCellValue(data['member_name']?.toString() ?? ''),
                );
                row.add(
                  xl.TextCellValue(data['employer_name']?.toString() ?? ''),
                );
                row.add(xl.TextCellValue(data['status']?.toString() ?? ''));
                break;
              case 'skip_tracing':
                row.add(
                  xl.TextCellValue(data['current_address']?.toString() ?? ''),
                );
                row.add(
                  xl.TextCellValue(data['previous_address']?.toString() ?? ''),
                );
                row.add(
                  xl.TextCellValue(data['court_record']?.toString() ?? ''),
                );
                row.add(
                  xl.TextCellValue(
                    data['employment_history']?.toString() ?? '',
                  ),
                );
                break;
              case 'social_handles':
                row.add(xl.TextCellValue(data['facebook']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['instagram']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['linkedin']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['twitter']?.toString() ?? ''));
                break;
              case 'pan_mobile':
                row.add(xl.TextCellValue(data['pan']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['full_name']?.toString() ?? ''));
                row.add(xl.TextCellValue(data['dob']?.toString() ?? ''));
                row.add(
                  xl.TextCellValue(data['linked_mobile']?.toString() ?? ''),
                );
                break;
            }
          } else {
            // No data found - fill with "No data found"
            for (var i = 0; i < featureColCount; i++) {
              row.add(xl.TextCellValue('No data found'));
            }
          }
        }

        sheet.appendRow(row);
      }

      // Save file
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/bulk_lookup_results.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      // Share file - get the render box for iOS sharePositionOrigin
      final box = context.findRenderObject() as RenderBox?;
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Bulk Lookup Results',
        sharePositionOrigin: box != null
            ? Rect.fromLTWH(0, 0, box.size.width, box.size.height / 2)
            : null,
      );
    } catch (e) {
      setState(() => _error = 'Error exporting: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bulk Excel Lookup')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // File Upload Section
            Container(
              padding: const EdgeInsets.all(24),
              decoration: AppTheme.cardDecoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '1. Upload Excel File',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.upload_file),
                    label: Text(_fileName ?? 'Select Excel File'),
                  ),
                  if (_parsedRows.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${_parsedRows.length} rows loaded',
                        style: TextStyle(color: Colors.green.shade700),
                      ),
                    ),
                  // Preview table
                  if (_parsedRows.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Preview (first 3 rows):',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columnSpacing: 16,
                        columns: const [
                          DataColumn(label: Text('Name')),
                          DataColumn(label: Text('Phone')),
                          DataColumn(label: Text('DOB')),
                          DataColumn(label: Text('Email')),
                        ],
                        rows: _parsedRows.take(3).map((row) {
                          return DataRow(
                            cells: [
                              DataCell(Text(row['name']?.toString() ?? '')),
                              DataCell(Text(row['phone']?.toString() ?? '')),
                              DataCell(Text(row['dob']?.toString() ?? '')),
                              DataCell(Text(row['email']?.toString() ?? '')),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Feature Selection
            Container(
              padding: const EdgeInsets.all(24),
              decoration: AppTheme.cardDecoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '2. Select Features to Fetch',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selectedFeatures.keys.map((key) {
                      return FilterChip(
                        label: Text(_featureLabels[key] ?? key),
                        selected: _selectedFeatures[key]!,
                        onSelected: (selected) {
                          setState(() => _selectedFeatures[key] = selected);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Consent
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
                    onChanged: (v) => setState(() => _consent = v ?? false),
                  ),
                  const Expanded(
                    child: Text(
                      'I acknowledge that consent has been obtained from all users in this file.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Process Button
            ElevatedButton.icon(
              onPressed: _canProcess && !_isProcessing ? _processData : null,
              icon: _isProcessing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(
                _isProcessing ? 'Processing...' : 'Process Bulk Lookup',
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Error
            if (_error != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                ),
              ),

            // Results
            if (_results != null) ...[
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade700,
                        size: 48,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Processed ${_results!.length} rows successfully!',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _exportResults,
                        icon: const Icon(Icons.download),
                        label: const Text('Download Results'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
