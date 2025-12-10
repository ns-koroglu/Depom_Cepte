

import 'package:flutter/widgets.dart';

class AnalyticsService {
  
  

  
  
  NavigatorObserver getAnalyticsObserver() => NavigatorObserver();

  Future<void> logLogin() async {
    debugPrint('Analytics: Login logged');
  }

  Future<void> logSignUp() async {
    debugPrint('Analytics: SignUp logged');
  }

  Future<void> logProductCreated() async {
    debugPrint('Analytics: Product created logged');
  }

  Future<void> logStockTransaction(
      {required String type, required String productId}) async {
    debugPrint('Analytics: Stock transaction logged - $type: $productId');
  }

  Future<void> logReportGenerated({required String reportType}) async {
    debugPrint('Analytics: Report generated logged - $reportType');
  }
}
