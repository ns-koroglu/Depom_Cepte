

import 'package:flutter/material.dart';

class RegistrationProvider with ChangeNotifier {
  
  String branchName = '';
  String businessType = 'Kafe';
  String contactName = '';
  String contactPhone = '';
  String address = '';
  String adminName = '';
  final formKeyStep1 = GlobalKey<FormState>();

  
  String? selectedPlanId;

  
  String adminEmail = '';
  String adminPassword = '';
  final formKeyStep3 = GlobalKey<FormState>();

  bool validateStep1() {
    return formKeyStep1.currentState?.validate() ?? false;
  }

  bool validateStep2() {
    
    return selectedPlanId != null;
  }

  bool validateStep3() {
    return formKeyStep3.currentState?.validate() ?? false;
  }

  void nextStep() {
    
    
  }
}
