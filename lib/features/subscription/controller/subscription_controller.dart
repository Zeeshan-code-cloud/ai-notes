import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/base/base_controller.dart';

class SubscriptionController extends BaseController {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  // Product IDs
  static const String monthlyId = 'com.ai.meeting.notes.app.monthly';
  static const String yearlyId = 'com.ai.meeting.notes.app.yearly';

  final RxList<ProductDetails> products = <ProductDetails>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isStoreAvailable = true.obs;
  final RxString selectedProductId = monthlyId.obs;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    isLoading.value = true;
    try {
      final bool available = await _inAppPurchase.isAvailable();
      if (!available) {
        isStoreAvailable.value = false;
        isLoading.value = false;
        return;
      }

      const Set<String> _kIds = {monthlyId, yearlyId};
      final ProductDetailsResponse response = await _inAppPurchase
          .queryProductDetails(_kIds);

      if (response.error != null || response.productDetails.isEmpty) {
        isStoreAvailable.value = false;
      } else {
        products.value = response.productDetails;
        isStoreAvailable.value = true;
        // Default to first product if available
        if (products.isNotEmpty) {
          selectedProductId.value = products.first.id;
        }
      }
    } catch (e) {
      isStoreAvailable.value = false;
      print('Error initializing IAP: $e');
    } finally {
      isLoading.value = false;
    }
  }

  ProductDetails? getProduct(String id) {
    return products.firstWhereOrNull((p) => p.id == id);
  }

  String getPrice(String id, String fallback) {
    final product = getProduct(id);
    return product?.price ?? fallback;
  }

  void selectProduct(String productId) {
    selectedProductId.value = productId;
  }

  Future<void> subscribe() async {
    final ProductDetails? product = products.firstWhereOrNull(
      (p) => p.id == selectedProductId.value,
    );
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
    final Uri url = Uri.parse('https://ai-notes-app-legal.netlify.app/terms-and-conditions');
    if (!await launchUrl(url)) {
      Get.snackbar('Error', 'Could not open Terms of Use');
    }
  }

  Future<void> openPrivacyPolicy() async {
    final Uri url = Uri.parse('https://ai-notes-app-legal.netlify.app/privacy-policy');
    if (!await launchUrl(url)) {
      Get.snackbar('Error', 'Could not open Privacy Policy');
    }
  }
  Future<void> openEula() async {
    final Uri url = Uri.parse('https://ai-notes-app-legal.netlify.app/eula');
    if (!await launchUrl(url)) {
      Get.snackbar('Error', 'Could not open Privacy Policy');
    }
  }
}
