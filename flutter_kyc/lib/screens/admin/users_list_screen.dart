import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/admin_provider.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';

/// Admin Users List Screen.
///
/// Flask equivalent: admin_users.html
/// Lists all users with add, view, edit, delete actions.
class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        actions: [
          ElevatedButton.icon(
            onPressed: () => _showUserDialog(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add User'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/admin/users'),
      body: Consumer<AdminProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.users.isEmpty) {
            return const LoadingWidget(message: 'Loading users...');
          }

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
                    onRetry: provider.loadUsers,
                  ),

                // Users table
                Container(
                  decoration: AppTheme.cardDecoration,
                  child: provider.users.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(48),
                          child: EmptyState(
                            title: 'No Users Found',
                            subtitle: 'Add your first user to get started',
                            icon: Icons.people_outline,
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('ID')),
                              DataColumn(label: Text('Mobile')),
                              DataColumn(label: Text('Name')),
                              DataColumn(label: Text('PAN')),
                              DataColumn(label: Text('Created')),
                              DataColumn(label: Text('Actions')),
                            ],
                            rows: provider.users.map((user) {
                              return DataRow(
                                cells: [
                                  DataCell(Text('${user.id}')),
                                  DataCell(Text(user.mobile)),
                                  DataCell(Text(user.fullName)),
                                  DataCell(Text(user.pan ?? '-')),
                                  DataCell(
                                    Text(
                                      user.createdAt != null
                                          ? DateFormat(
                                              'MMM d, yyyy',
                                            ).format(user.createdAt!)
                                          : '-',
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.visibility,
                                            size: 20,
                                          ),
                                          color: Colors.blue,
                                          tooltip: 'View Details',
                                          onPressed: () {
                                            Navigator.pushNamed(
                                              context,
                                              '/admin/users/${user.id}',
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            size: 20,
                                          ),
                                          color: Colors.orange,
                                          tooltip: 'Edit',
                                          onPressed: () => _showUserDialog(
                                            context,
                                            user: user,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            size: 20,
                                          ),
                                          color: Colors.red,
                                          tooltip: 'Delete',
                                          onPressed: () =>
                                              _confirmDelete(context, user),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showUserDialog(BuildContext context, {User? user}) {
    final formKey = GlobalKey<FormState>();
    final mobileController = TextEditingController(text: user?.mobile ?? '');
    final firstNameController = TextEditingController(
      text: user?.firstName ?? '',
    );
    final lastNameController = TextEditingController(
      text: user?.lastName ?? '',
    );
    final panController = TextEditingController(text: user?.pan ?? '');
    final emailController = TextEditingController(text: user?.email ?? '');
    String gender = user?.gender ?? '';
    DateTime? dob = user?.dob;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          final screenWidth = MediaQuery.of(context).size.width;
          final dialogWidth = screenWidth < 500 ? screenWidth * 0.9 : 400.0;

          return AlertDialog(
            title: Text(user == null ? 'Add New User' : 'Edit User'),
            content: SizedBox(
              width: dialogWidth,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: mobileController,
                        decoration: const InputDecoration(
                          labelText: 'Mobile *',
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (v) =>
                            v?.isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: firstNameController,
                        decoration: const InputDecoration(
                          labelText: 'First Name',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: lastNameController,
                        decoration: const InputDecoration(
                          labelText: 'Last Name',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: panController,
                        decoration: const InputDecoration(labelText: 'PAN'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: gender.isEmpty ? null : gender,
                        decoration: const InputDecoration(labelText: 'Gender'),
                        hint: const Text('Select'),
                        items: const [
                          DropdownMenuItem(value: 'Male', child: Text('Male')),
                          DropdownMenuItem(
                            value: 'Female',
                            child: Text('Female'),
                          ),
                          DropdownMenuItem(
                            value: 'Other',
                            child: Text('Other'),
                          ),
                        ],
                        onChanged: (v) => setState(() => gender = v ?? ''),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: dob ?? DateTime(1990),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(() => dob = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth',
                          ),
                          child: Text(
                            dob != null
                                ? DateFormat('yyyy-MM-dd').format(dob!)
                                : 'Select date',
                          ),
                        ),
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
                      gender: gender.isNotEmpty ? gender : null,
                      dob: dob,
                    );

                    final provider = context.read<AdminProvider>();
                    bool success;

                    if (user == null) {
                      success = await provider.createUser(newUser);
                    } else {
                      success = await provider.updateUser(user.id!, newUser);
                    }

                    if (success && dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  }
                },
                child: Text(user == null ? 'Create' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, User user) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete User'),
        content: Text(
          'Are you sure you want to delete "${user.fullName}"? '
          'All associated data will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await context.read<AdminProvider>().deleteUser(user.id!);
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
