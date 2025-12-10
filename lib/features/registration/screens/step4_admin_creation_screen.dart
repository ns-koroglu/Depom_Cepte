

import 'package:depom_cepte/features/registration/providers/registration_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminCreationScreen extends StatelessWidget {
  const AdminCreationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RegistrationProvider>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: provider.formKeyStep3,
        child: ListView(
          children: [
            Text('Yönetici Hesabını Oluştur',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
                'Bu hesap, şubenizi yönetmek için kullanılacak ana hesap olacaktır.'),
            const SizedBox(height: 24),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Yönetici E-posta'),
              keyboardType: TextInputType.emailAddress,
              onChanged: (value) => provider.adminEmail = value.trim(),
              validator: (value) =>
                  (value?.isEmpty ?? true) ? 'E-posta zorunludur' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Yönetici Şifresi'),
              obscureText: true,
              onChanged: (value) => provider.adminPassword = value.trim(),
              validator: (value) => (value?.length ?? 0) < 6
                  ? 'Şifre en az 6 karakter olmalıdır'
                  : null,
            ),
            
          ],
        ),
      ),
    );
  }
}
