

import 'package:depom_cepte/features/registration/providers/registration_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BranchInfoScreen extends StatelessWidget {
  const BranchInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RegistrationProvider>(context, listen: false);
    const businessTypes = ['Kafe', 'Mağaza', 'Restoran', 'Küçük Depo', 'Diğer'];

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: provider.formKeyStep1,
        child: ListView(
          children: [
            
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.business,
                    color: Color(0xFF3B82F6),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'İşletmenizi Tanıyalım',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Şube veya İşletme Adı',
                prefixIcon: const Icon(Icons.store, color: Color(0xFF3B82F6)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                helperText: 'Örnek: Merkez Şube, Ana Mağaza',
                helperStyle: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onChanged: (value) => provider.branchName = value.trim(),
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'İşletme adı zorunludur';
                }
                if (value!.trim().length < 3) {
                  return 'İşletme adı en az 3 karakter olmalıdır';
                }
                if (value.trim().length > 50) {
                  return 'İşletme adı en fazla 50 karakter olabilir';
                }
                
                if (RegExp(r'^[a-zA-ZçğıöşüÇĞIİÖŞÜ\s]+$')
                        .hasMatch(value.trim()) ==
                    false) {
                  return 'İşletme adı sadece harf ve boşluk içerebilir';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            
            DropdownButtonFormField<String>(
              initialValue: provider.businessType,
              decoration: InputDecoration(
                labelText: 'İşletme Türü',
                prefixIcon:
                    const Icon(Icons.category, color: Color(0xFF3B82F6)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                helperText: 'İşletmenizin türünü seçiniz',
                helperStyle: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              items: businessTypes.map((String type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  provider.businessType = value;
                }
              },
              validator: (value) =>
                  value == null ? 'İşletme türü seçiniz' : null,
            ),
            const SizedBox(height: 20),

            
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Yetkili Adı Soyadı',
                prefixIcon: const Icon(Icons.person, color: Color(0xFF3B82F6)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                helperText: 'Örnek: Ahmet Yılmaz',
                helperStyle: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onChanged: (value) => provider.contactName = value.trim(),
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Yetkili adı zorunludur';
                }
                if (value!.trim().length < 2) {
                  return 'Yetkili adı en az 2 karakter olmalıdır';
                }
                if (value.trim().length > 50) {
                  return 'Yetkili adı en fazla 50 karakter olabilir';
                }
                
                if (RegExp(r'^[a-zA-ZçğıöşüÇĞIİÖŞÜ\s]+$')
                        .hasMatch(value.trim()) ==
                    false) {
                  return 'Yetkili adı sadece harf ve boşluk içerebilir';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Yetkili Telefon Numarası',
                prefixIcon: const Icon(Icons.phone, color: Color(0xFF3B82F6)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                helperText: 'Örnek: 0555 123 45 67',
                helperStyle: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              keyboardType: TextInputType.phone,
              onChanged: (value) => provider.contactPhone = value.trim(),
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Telefon numarası zorunludur';
                }
                
                final phoneRegex = RegExp(r'^(\+90|0)?[5][0-9]{9}$');
                final cleanPhone = value!.replaceAll(RegExp(r'[\s\-\(\)]'), '');
                if (!phoneRegex.hasMatch(cleanPhone)) {
                  return 'Geçerli bir Türkiye telefon numarası giriniz';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Adres',
                prefixIcon:
                    const Icon(Icons.location_on, color: Color(0xFF3B82F6)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                helperText: 'Şube veya işletme adresi',
                helperStyle: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onChanged: (value) => provider.address = value.trim(),
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Adres zorunludur';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
