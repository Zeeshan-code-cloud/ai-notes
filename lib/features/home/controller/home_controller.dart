import '../../../core/base/base_controller.dart';
import '../../../core/services/usage_service.dart';

class HomeController extends BaseController {
  final UsageService usageService = UsageService();

  String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return "Good Morning";
    } else if (hour >= 12 && hour < 17) {
      return "Good Afternoon";
    } else if (hour >= 17 && hour < 21) {
      return "Good Evening";
    } else {
      return "Good Night";
    }
  }
}
