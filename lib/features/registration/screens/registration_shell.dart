

import 'package:depom_cepte/features/authentication/screens/login_screen.dart';
import 'package:depom_cepte/features/registration/providers/registration_provider.dart';
import 'package:depom_cepte/features/registration/screens/step1_branch_info_screen.dart';
import 'package:depom_cepte/features/registration/screens/step2_plan_selection_screen.dart';
import 'package:depom_cepte/features/registration/screens/step4_admin_creation_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegistrationShell extends StatelessWidget {
  const RegistrationShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegistrationProvider(),
      child: const _RegistrationShellView(),
    );
  }
}

class _RegistrationShellView extends StatefulWidget {
  const _RegistrationShellView();

  @override
  State<_RegistrationShellView> createState() => _RegistrationShellViewState();
}

class _RegistrationShellViewState extends State<_RegistrationShellView> {
  late final PageController _pageController;
  int _currentPage = 0;
  bool _isLoading = false;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pages = [
      const BranchInfoScreen(),
      PlanSelectionScreen(onPurchaseSuccess: () {
        _pageController.nextPage(
            duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
      }),
      const AdminCreationScreen(),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeSetup() async {
    setState(() {
      _isLoading = true;
    });
    final provider = Provider.of<RegistrationProvider>(context, listen: false);

    try {
      
      final response = await Supabase.instance.client.functions.invoke(
        'create-business-and-admin', 
        body: {
          'branchName': provider.branchName,
          'contactPhone': provider.contactPhone,
          'address': provider.address,
          'adminEmail': provider.adminEmail,
          'adminPassword': provider.adminPassword,
          'contactName': provider.contactName,
        },
      );

      
      if (response.status != 200) {
        
        final responseBody = response.data as Map<String, dynamic>;
        throw Exception(
            'Sunucu hatası: ${responseBody['error'] ?? 'Bilinmeyen bir hata oluştu.'}');
      }

      debugPrint('Edge Function başarıyla çalıştı: ${response.data}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'İşletme kaydınız başarıyla oluşturuldu! Lütfen giriş yapın.'),
              backgroundColor: Colors.green),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      debugPrint('Kurulum hatası (Edge Function): $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kayıt başarısız: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onBottomButtonPressed() {
    final provider = Provider.of<RegistrationProvider>(context, listen: false);

    if (_currentPage == _pages.length - 1) {
      if (provider.validateStep3()) {
        _completeSetup();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lütfen yönetici bilgilerini eksiksiz doldurun.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } else {
      _nextPage();
    }
  }

  void _nextPage() {
    final provider = Provider.of<RegistrationProvider>(context, listen: false);
    bool canProceed = false;
    String errorMessage = '';

    switch (_currentPage) {
      case 0:
        canProceed = provider.validateStep1();
        errorMessage =
            'Lütfen tüm şube bilgilerini eksiksiz ve doğru doldurun.';
        break;
      case 1:
        canProceed = provider.validateStep2();
        errorMessage = 'Lütfen bir abonelik paketi seçin.';
        break;
    }

    if (canProceed) {
      if (_currentPage < _pages.length - 1) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      }
    } else if (errorMessage.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _previousPage,
              )
            : null,
        title: Text('Yeni Şube Kaydı - Adım ${_currentPage + 1}'),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (page) => setState(() => _currentPage = page),
        children: _pages,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _onBottomButtonPressed,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  _currentPage == _pages.length - 1
                      ? 'KURULUMU TAMAMLA'
                      : 'İLERLE',
                ),
        ),
      ),
    );
  }
}
