import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/base/base_controller.dart';

class SubscriptionController extends BaseController {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  // Dummy Product IDs - Replace with real ones from App Store Connect / Google Play Console
  static const String monthlyId = 'plus_monthly_999';
  static const String yearlyId = 'plus_yearly_4999';

  final RxList<ProductDetails> products = <ProductDetails>[].obs;
  final RxBool isLoading = true.obs;
  final RxString selectedProductId = monthlyId.obs;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    final bool available = await _inAppPurchase.isAvailable();
    if (!available) {
      isLoading.value = false;
      return;
    }

    const Set<String> _kIds = {monthlyId, yearlyId};
    final ProductDetailsResponse response = await _inAppPurchase.queryProductDetails(_kIds);

    if (response.notFoundIDs.isNotEmpty) {
      // Handle not found IDs
    }

    products.value = response.productDetails;
    isLoading.value = false;
  }

  void selectProduct(String productId) {
    selectedProductId.value = productId;
  }

  Future<void> subscribe() async {
    final ProductDetails? product = products.firstWhereOrNull((p) => p.id == selectedProductId.value);
    if (product == null) return;

    final PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
    
    // For non-consumable (subscriptions), use buyNonConsumable
    await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() async {
    await _inAppPurchase.restorePurchases();
    Get.snackbar('Restore', 'Attempting to restore your purchases...');
  }

  Future<void> openTermsOfUse() async {
    final Uri url = Uri.parse('https://your-terms-of-use-url.com');
    if (!await launchUrl(url)) {
      Get.snackbar('Error', 'Could not open Terms of Use');
    }
  }

  Future<void> openPrivacyPolicy() async {
    final Uri url = Uri.parse('https://your-privacy-policy-url.com');
    if (!await launchUrl(url)) {
      Get.snackbar('Error', 'Could not open Privacy Policy');
    }
  }
}
