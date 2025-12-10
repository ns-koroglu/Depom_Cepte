import 'dart:async';

import 'package:depom_cepte/core/models/user_model.dart';
import 'package:depom_cepte/core/providers/user_provider.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final StreamController<void> _refreshController =
      StreamController<void>.broadcast();

  @override
  void dispose() {
    _refreshController.close();
    super.dispose();
  }

  void _refreshStream() {
    _refreshController.add(null);
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.red;
      case UserRole.depo:
        return Colors.blue;
      case UserRole.tezgah:
        return Colors.green;
    }
  }

  Future<void> _deleteUser(BuildContext context, UserModel userToDelete) async {
    final currentUser = Provider.of<UserProvider>(context, listen: false).user;
    if (currentUser?.uid == userToDelete.uid) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Kendinizi silemezsiniz.'),
        backgroundColor: Colors.orange,
      ));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kullanıcıyı Sil'),
        content: Text(
            '${userToDelete.name ?? userToDelete.email} adlı kullanıcıyı kalıcı olarak silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('İptal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('SİL'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      try {
        final currentSession = Supabase.instance.client.auth.currentSession;
        if (currentSession == null) {
          throw Exception('Oturum bulunamadı. Lütfen tekrar giriş yapın.');
        }

        final accessToken = currentSession.accessToken;

        final response = await Supabase.instance.client.functions.invoke(
          'delete-user',
          body: {'userIdToDelete': userToDelete.uid},
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
          },
        );

        if (response.status != 200) {
          final errorMessage =
              response.data?['error'] ?? 'Bilinmeyen sunucu hatası';
          throw Exception(errorMessage);
        }

        scaffoldMessenger.showSnackBar(const SnackBar(
          content: Text('Kullanıcı başarıyla silindi!'),
          backgroundColor: Colors.green,
        ));

        _refreshStream();
      } catch (e) {
        scaffoldMessenger.showSnackBar(SnackBar(
          content: Text('Hata: ${e.toString()}'),
          backgroundColor: Colors.red,
        ));
        print('Delete user error: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();
    final adminUser = Provider.of<UserProvider>(context, listen: false).user;
    final currentBranchId = adminUser?.branchId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kullanıcı Yönetimi'),
      ),
      body: StreamBuilder<void>(
        stream: _refreshController.stream,
        builder: (context, snapshot) {
          return StreamBuilder<List<UserModel>>(
            
            stream: currentBranchId != null
                ? dbService.getUsersStreamByBranch(currentBranchId)
                : dbService.getUsersStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Hata: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("Hiç kullanıcı bulunamadı."));
              }
              final users = snapshot.data!;
              users.sort((a, b) =>
                  (a.name ?? a.email ?? '').compareTo(b.name ?? b.email ?? ''));

              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: _getRoleColor(user.role),
                        child: Text(
                          (user.name ?? user.email ?? 'U')
                              .substring(0, 1)
                              .toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        user.name ?? 'İsim belirtilmemiş',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.email ?? 'E-posta yok',
                            style: TextStyle(
                              color: Colors.grey[800],
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _getRoleColor(user.role).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    _getRoleColor(user.role).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              user.role.displayName,
                              style: TextStyle(
                                color: _getRoleColor(user.role),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (user.mustChangePassword)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.orange.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: const Text(
                                'Şifre Değiştir',
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () =>
                                _showRoleEditDialog(context, user, dbService),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () => _deleteUser(context, user),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (adminUser?.branchId != null) {
            _showAddUserDialog(context, adminUser!.branchId!);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Kullanıcı şube bilgisi bulunamadı.')));
          }
        },
        tooltip: 'Yeni Kullanıcı Ekle',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddUserDialog(BuildContext context, String branchId) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    UserRole selectedRole = UserRole.depo;
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Yeni Kullanıcı Ekle',
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 24),
                      Form(
                        key: formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: nameController,
                              decoration:
                                  const InputDecoration(labelText: 'Ad Soyad'),
                              validator: (v) =>
                                  v!.isEmpty ? 'Ad soyad zorunludur' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration:
                                  const InputDecoration(labelText: 'E-posta'),
                              validator: (v) {
                                if (v!.isEmpty) return 'E-posta zorunludur';
                                if (!v.contains('@')) {
                                  return 'Geçerli e-posta girin';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: passwordController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Geçici Şifre',
                                helperText:
                                    'Kullanıcı ilk girişte şifresini değiştirecek',
                              ),
                              validator: (v) =>
                                  v!.length < 6 ? 'En az 6 karakter' : null,
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<UserRole>(
                              initialValue: selectedRole,
                              decoration: const InputDecoration(
                                  labelText: 'Kullanıcı Rolü'),
                              items: UserRole.values.map((role) {
                                return DropdownMenuItem(
                                  value: role,
                                  child: Text(role.displayName),
                                );
                              }).toList(),
                              onChanged: (role) {
                                if (role != null) {
                                  setDialogState(() => selectedRole = role);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isLoading
                                  ? null
                                  : () => Navigator.pop(dialogContext),
                              child: const Text('İptal'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      if (formKey.currentState!.validate()) {
                                        setDialogState(() => isLoading = true);
                                        final scaffoldMessenger =
                                            ScaffoldMessenger.of(context);
                                        try {
                                          final currentSession = Supabase
                                              .instance
                                              .client
                                              .auth
                                              .currentSession;
                                          if (currentSession == null) {
                                            throw Exception(
                                                'Oturum bulunamadı. Lütfen tekrar giriş yapın.');
                                          }

                                          final accessToken =
                                              currentSession.accessToken;

                                          final response = await Supabase
                                              .instance.client.functions
                                              .invoke(
                                            'create-new-user',
                                            body: {
                                              'email':
                                                  emailController.text.trim(),
                                              'password': passwordController
                                                  .text
                                                  .trim(),
                                              'name':
                                                  nameController.text.trim(),
                                              'role': selectedRole.name,
                                              'branchId': branchId,
                                            },
                                            headers: {
                                              'Authorization':
                                                  'Bearer $accessToken',
                                              'Content-Type':
                                                  'application/json',
                                            },
                                          );
                                          if (response.status != 200) {
                                            throw Exception(
                                                response.data['error'] ??
                                                    'Bilinmeyen sunucu hatası');
                                          }
                                          Navigator.pop(dialogContext);
                                          scaffoldMessenger
                                              .showSnackBar(const SnackBar(
                                            content: Text(
                                                'Kullanıcı başarıyla eklendi!'),
                                            backgroundColor: Colors.green,
                                          ));

                                          _refreshStream();
                                        } catch (e) {
                                          scaffoldMessenger
                                              .showSnackBar(SnackBar(
                                            content: Text('Hata: $e'),
                                            backgroundColor: Colors.red,
                                          ));
                                        } finally {
                                          if (dialogContext.mounted) {
                                            setDialogState(
                                                () => isLoading = false);
                                          }
                                        }
                                      }
                                    },
                              child: isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : const Text('Ekle'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRoleEditDialog(
      BuildContext context, UserModel user, DatabaseService dbService) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user.name ?? '');
    final emailController = TextEditingController(text: user.email ?? '');
    UserRole selectedRole = user.role;
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Kullanıcıyı Düzenle',
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 24),
                      Form(
                        key: formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: nameController,
                              decoration:
                                  const InputDecoration(labelText: 'Ad Soyad'),
                              validator: (v) =>
                                  v!.isEmpty ? 'Ad soyad zorunludur' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration:
                                  const InputDecoration(labelText: 'E-posta'),
                              validator: (v) {
                                if (v!.isEmpty) return 'E-posta zorunludur';
                                if (!v.contains('@')) {
                                  return 'Geçerli e-posta girin';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<UserRole>(
                              initialValue: selectedRole,
                              decoration: const InputDecoration(
                                  labelText: 'Kullanıcı Rolü'),
                              items: UserRole.values.map((role) {
                                return DropdownMenuItem(
                                  value: role,
                                  child: Text(role.displayName),
                                );
                              }).toList(),
                              onChanged: (role) {
                                if (role != null) {
                                  setDialogState(() => selectedRole = role);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isLoading
                                  ? null
                                  : () => Navigator.pop(dialogContext),
                              child: const Text('İptal'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      if (formKey.currentState!.validate()) {
                                        setDialogState(() => isLoading = true);
                                        final scaffoldMessenger =
                                            ScaffoldMessenger.of(context);
                                        try {
                                          final existingUser =
                                              await dbService.getUser(user.uid);
                                          if (existingUser == null) {
                                            throw Exception(
                                                'Kullanıcı bulunamadı. Kullanıcı silinmiş olabilir.');
                                          }

                                          final result = await dbService
                                              .updateUser(user.uid, {
                                            'name': nameController.text.trim(),
                                            'email':
                                                emailController.text.trim(),
                                            'role': selectedRole.name,
                                          });

                                          if (result == null) {
                                            throw Exception(
                                                'Kullanıcı güncellenemedi. Kullanıcı bulunamadı veya yetkiniz yok.');
                                          }

                                          Navigator.pop(dialogContext);
                                          scaffoldMessenger
                                              .showSnackBar(const SnackBar(
                                            content: Text(
                                                'Kullanıcı başarıyla güncellendi!'),
                                            backgroundColor: Colors.green,
                                          ));

                                          _refreshStream();
                                        } catch (e) {
                                          scaffoldMessenger
                                              .showSnackBar(SnackBar(
                                            content: Text('Hata: $e'),
                                            backgroundColor: Colors.red,
                                          ));
                                        } finally {
                                          if (dialogContext.mounted) {
                                            setDialogState(
                                                () => isLoading = false);
                                          }
                                        }
                                      }
                                    },
                              child: isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : const Text('Güncelle'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
