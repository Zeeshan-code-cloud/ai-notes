import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../controller/subscription_controller.dart';

class SubscriptionView extends GetView<SubscriptionController> {
  const SubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                Image.asset(
                  AppAssets.subTopBanner,
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.4,
                  fit: BoxFit.contain,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const CustomText(
                        'Unlock All Tools',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const CustomText(
                        'Subscribe to Plus to unlock unlimited design capabilities.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _FeatureCard(
                            icon: AppAssets.subUnlimited,
                            label: 'Unlimited exports',
                            color: const Color(0xFFFFE4C4),
                          ),
                          const SizedBox(width: 12),
                          _FeatureCard(
                            icon: AppAssets.subPremiumFilter,
                            label: 'Premium Filters',
                            color: const Color(0xFFF3E5F5),
                          ),
                          const SizedBox(width: 12),
                          _FeatureCard(
                            icon: AppAssets.subEnhanceQuality,
                            label: 'Enhanced quality',
                            color: const Color(0xFFE8EAF6),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Obx(() {
                        if (controller.isLoading.value) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF8B5CF6),
                            ),
                          );
                        }

                        if (!controller.isStoreAvailable.value ||
                            controller.products.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 20,
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    size: 48,
                                    color: const Color(
                                      0xFF8B5CF6,
                                    ).withValues(alpha: 0.5),
                                  ),
                                  const SizedBox(height: 16),
                                  const CustomText(
                                    'Store Unavailable',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const CustomText(
                                    'Subscription products are currently unavailable. Please try again later.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return Row(
                          children: [
                            _SubscriptionOption(
                              title: 'MONTHLY',
                              price: controller.getPrice(
                                SubscriptionController.monthlyId,
                                '\$ 9.99',
                              ),
                              subtitle: '/month',
                              trial: 'No free trial',
                              isSelected:
                                  controller.selectedProductId.value ==
                                  SubscriptionController.monthlyId,
                              onTap: () => controller.selectProduct(
                                SubscriptionController.monthlyId,
                              ),
                            ),
                            const SizedBox(width: 16),
                            _SubscriptionOption(
                              title: 'YEARLY',
                              price: controller.getPrice(
                                SubscriptionController.yearlyId,
                                '\$ 49.99',
                              ),
                              subtitle: '/ year',
                              trial: '(\$ 4.5 / month)',
                              badge: '-50%',
                              isSelected:
                                  controller.selectedProductId.value ==
                                  SubscriptionController.yearlyId,
                              onTap: () => controller.selectProduct(
                                SubscriptionController.yearlyId,
                              ),
                            ),
                          ],
                        );
                      }),

                      const SizedBox(height: 16),
                      Obx(
                        () => CustomButton(
                          label: 'Subscribe',
                          borderRadius: 16,
                          onPressed:
                              (!controller.isStoreAvailable.value ||
                                  controller.products.isEmpty)
                              ? null
                              : () => controller.subscribe(),
                        ),
                      ),

                      const SizedBox(height: 16),
                      const CustomText(
                        'Auto-renewable. Cancel anytime',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),

                      const SizedBox(height: 8),
                      // Footer Links
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _FooterLink(
                            label: 'Terms of Use',
                            onTap: controller.openTermsOfUse,
                          ),
                          const _FooterDot(),
                          _FooterLink(
                            label: 'Privacy Policy',
                            onTap: controller.openPrivacyPolicy,
                          ),
                          const _FooterDot(),
                          _FooterLink(
                            label: 'Restore',
                            onTap: controller.restorePurchases,
                          ),
                          const _FooterDot(),
                          _FooterLink(
                            label: 'EULA',
                            onTap: controller.openEula,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Close Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            right: 20,
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 20, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;

  const _FeatureCard({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 105,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(icon, width: 24, height: 24),
            const SizedBox(height: 12),
            CustomText(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionOption extends StatelessWidget {
  final String title;
  final String price;
  final String subtitle;
  final String trial;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubscriptionOption({
    required this.title,
    required this.price,
    required this.subtitle,
    required this.trial,
    this.badge,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF8B5CF6)
                      : const Color(0xFFE5E7EB),
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      CustomText(
                        price,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: isSelected
                              ? const Color(0xFFF973D1)
                              : Colors.black,
                        ),
                      ),
                      CustomText(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  CustomText(
                    trial,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            if (badge != null)
              Positioned(
                bottom: -10,
                right: -5,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomText(
                    badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomText(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF6B7280),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _FooterDot extends StatelessWidget {
  const _FooterDot();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: CustomText('•', style: TextStyle(color: Color(0xFF6B7280))),
    );
  }
}
