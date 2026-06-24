import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/legal_strings.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';

/// Design colors for Terms and Privacy screen
class _TermsPrivacyColors {
  static const Color title = Color(0xFF494D4F);
  static const Color tabSelected = Color(0xFFF16D34);
  static const Color tabUnselected = Color(0xFF494D4F);
  static const Color contentHeading = Color(0xFF000000);
  static const Color contentBody = Color(0xFF000000);
  static const Color divider = Color(0xFFCAC4D0);
}

class TermsAndPrivacyScreen extends StatefulWidget {
  const TermsAndPrivacyScreen({super.key});

  @override
  State<TermsAndPrivacyScreen> createState() => _TermsAndPrivacyScreenState();
}

class _TermsAndPrivacyScreenState extends State<TermsAndPrivacyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: _TermsPrivacyColors.title,
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.settings);
            }
          },
        ),
        centerTitle: true,
        title: Text(
          LegalStrings.termsAndPrivacyTitle,
          style: context.appTypography.topBarTitle.copyWith(
            color: _TermsPrivacyColors.title,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                indicator: const UnderlineTabIndicator(
                  borderSide: BorderSide(
                    color: _TermsPrivacyColors.tabSelected,
                    width: 3,
                  ),
                ),
                indicatorSize: TabBarIndicatorSize.label,
                labelColor: _TermsPrivacyColors.tabSelected,
                unselectedLabelColor: _TermsPrivacyColors.tabUnselected,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.normal,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.normal,
                ),
                tabs: const [
                  Tab(text: LegalStrings.termsOfServiceTab),
                  Tab(text: LegalStrings.privacyPolicyTab),
                ],
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: _TermsPrivacyColors.divider,
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.lg,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.04),
                  offset: Offset(0, 2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: TabBarView(
                controller: _tabController,
                children: [_TermsOfServiceContent(), _PrivacyPolicyContent()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TermsOfServiceContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: 16,
      ),
      children: const [
        _Section(
          title: '1. Acceptance of Terms',
          body:
              'Welcome to ViHi, a video-based service booking platform operated by Neosenth India Private Limited (Company, we, us, or our).\n\nBy accessing or using the ViHi platform, website, or mobile application (collectively, the Service), you agree to be bound by these Terms of Service (Terms). If you do not agree to these Terms, you should not access or use the Service.\n\nWe may update these Terms from time to time. When we make material changes, we will update the Last Updated date and may notify users through the platform or email. Your continued use of the Service after such changes constitutes acceptance of the updated Terms.\n\nYour use of ViHi is also subject to our Privacy Policy.',
        ),
        _Section(
          title: '2. Description of Service',
          body:
              'ViHi is a platform that enables freelancers (Talent) and clients (Hirers) to connect through video-based profiles and discovery tools.\n\nThe platform may provide features such as:\n• Video profile creation and hosting\n• Talent discovery and service booking\n• AI-powered recommendations and matching\n• In-platform messaging and communication\n• Payment facilitation through third-party providers\n\nPlatform Role\nViHi acts solely as a technology platform that facilitates connections between Talent and Hirers. Neosenth is not a party to any agreement between users, and we do not guarantee the quality, legality, or completion of services offered through the platform.\n\nIndependent Contractors\nTalent using the platform operate as independent contractors. Nothing in these Terms creates an employment, partnership, or agency relationship between Neosenth and any user.',
        ),
        _Section(
          title: '3. User Accounts',
          body:
              '3.1 Registration\nTo access certain features of ViHi, you must create an account. You agree to:\n• Provide accurate and complete information\n• Maintain and update your information as necessary\n• Keep your login credentials secure\n• Notify us immediately of any unauthorized use of your account\n• Be responsible for activities that occur under your account\n\n3.2 Account Types\nViHi supports different account roles:\n• Talent Account – for freelancers seeking opportunities\n• Hirer Account – for individuals or organizations hiring talent\nUsers may operate as both Talent and Hirer within the same account.\n\n3.3 Age Requirement\nYou must be at least 18 years old to create an account or use the Service.',
        ),
        _Section(
          title: '4. User Content and Video Profiles',
          body:
              '4.1 Ownership of Content\nYou retain ownership of the content you upload to ViHi, including videos, images, and profile information. By uploading content, you grant the Company a non-exclusive, worldwide, royalty-free license to host, display, reproduce, distribute, and promote such content for the purposes of operating and improving the platform.\n\n4.2 Content Guidelines\nYou agree that content you upload will not:\n• Contain false or misleading information\n• Include sexually explicit or pornographic material\n• Promote violence, harassment, discrimination, or hate\n• Infringe intellectual property rights of others\n• Violate privacy rights of individuals\n• Contain malware, viruses, or harmful code\n• Include spam or deceptive promotional content\n• Impersonate another person or organization\n\n4.3 Content Removal\nWe reserve the right to remove or restrict any content that violates these Terms or may harm users or the platform. Repeated violations may result in suspension or termination of your account.',
        ),
        _Section(
          title: '5. Platform Intellectual Property',
          body:
              'All intellectual property related to the ViHi platform, including but not limited to software, product design, user interface, branding and trademarks, algorithms and technology, is owned by Neosenth India Private Limited.\n\nUsers are granted a limited, non-exclusive, non-transferable license to access and use the platform in accordance with these Terms. You may not copy, distribute, reverse engineer, or exploit any part of the platform without written permission.',
        ),
        _Section(
          title: '6. Payments and Fees',
          body:
              '6.1 Subscription Model\nViHi may operate on a subscription-based pricing model. Pricing and billing terms will be communicated within the platform. Unless otherwise stated, subscription fees are non-refundable, except where required by law.\n\n6.2 Payment Processing\nPayments are processed through secure third-party payment providers. For certain services, the platform may facilitate escrow or payment holding until work is completed and approved. ViHi does not guarantee payment performance or the successful completion of services between users.\n\n6.3 Payment Disputes\nIf a dispute arises regarding payment for services between users, we encourage users to attempt to resolve the issue directly. Where necessary, ViHi may assist with mediation or temporarily hold funds while a dispute is reviewed.',
        ),
        _Section(
          title: '7. User Conduct',
          body:
              'When using ViHi, you agree not to:\n• Violate any applicable laws or regulations\n• Impersonate another person or entity\n• Harass, threaten, or abuse other users\n• Send spam or unsolicited communications\n• Upload malicious software or harmful content\n• Attempt to gain unauthorized access to our systems\n• Interfere with platform functionality\n• Scrape, harvest, or collect data from the platform without permission\n• Use bots, automation, or scripts to manipulate the platform\n• Circumvent platform algorithms or security features\n• Create multiple accounts to abuse promotions or services',
        ),
        _Section(
          title: '8. AI Features and Recommendations',
          body:
              'ViHi may use automated systems and algorithms to recommend Talent or opportunities based on profile data and platform activity. These recommendations are provided for convenience and do not guarantee outcomes, accuracy, or hiring decisions.',
        ),
        _Section(
          title: '9. Dispute Resolution',
          body:
              '9.1 Disputes Between Users\nViHi is not responsible for disputes between Talent and Hirers. Users are encouraged to resolve disputes directly. In certain cases, our support team may assist in mediation.\n\n9.2 Disputes With the Company\nAny dispute arising out of these Terms shall first be attempted to be resolved through good faith negotiations. If unresolved, the dispute shall be settled through arbitration in accordance with the Arbitration and Conciliation Act, 1996 (India). The seat of arbitration shall be Bangalore, India and proceedings shall be conducted in English.',
        ),
        _Section(
          title: '10. Disclaimers',
          body:
              'The Service is provided as is and as available. To the maximum extent permitted by law, the Company disclaims all warranties, express or implied.\n\nWe do not guarantee:\n• The quality or accuracy of user content\n• The performance or reliability of Talent or Hirers\n• Uninterrupted or error-free platform operation\n• Results from AI-powered matching or recommendations',
        ),
        _Section(
          title: '11. Limitation of Liability',
          body:
              'To the maximum extent permitted by law, Neosenth shall not be liable for any indirect, incidental, special, consequential, or punitive damages.',
        ),
        _Section(
          title: '12. Indemnification',
          body:
              'You agree to indemnify and hold harmless Neosenth India Private Limited, its directors, employees, and affiliates from any claims, damages, liabilities, or expenses arising from:\n• Your use of the platform\n• Your violation of these Terms\n• Infringement of any third-party rights\n• Disputes between you and other users',
        ),
        _Section(
          title: '13. Account Suspension and Termination',
          body:
              'We may suspend or terminate your account if:\n• You violate these Terms\n• Your activity poses risk to other users or the platform\n• Required by law or regulatory authorities\n\nUpon termination:\n• Your access to the platform will cease\n• Your content may be removed\n• Outstanding disputes or payments may be held until resolved\n\nUsers may also delete their account through account settings.',
        ),
        _Section(
          title: '14. Force Majeure',
          body:
              'We are not responsible for delays or failures in service caused by events beyond our reasonable control, including natural disasters, internet outages, or government actions.',
        ),
        _Section(
          title: '15. Governing Law',
          body:
              'These Terms shall be governed by and interpreted in accordance with the laws of India.',
        ),
        _Section(
          title: '16. Survival',
          body:
              'The following provisions shall survive termination of this Agreement:\n• Intellectual Property\n• Limitation of Liability\n• Indemnification\n• Dispute Resolution\n• Governing Law',
        ),
        _Section(
          title: '17. Contact Us',
          body:
              'If you have questions about these Terms, please contact us at:\n\nGeneral Support\nhello@neosenth.com',
        ),
        SizedBox(height: 24),
      ],
    );
  }
}

class _PrivacyPolicyContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: 16,
      ),
      children: [
        _Section(
          title: '1. Introduction',
          body:
              'Your privacy matters to us. This Privacy Policy explains how we collect, use, store, and protect your information when you use our platform ("App"). By using the App, you agree to the practices described in this policy.',
        ),
        _Section(
          title: '2. Information We Collect',
          body:
              'We may collect the following types of information:\n\na. Personal Information\nName, phone number, email address\nProfile details (skills, experience, location)\nIdentity verification details (where required)\n\nb. Account & Usage Information\nLogin activity and device information\nCoarse IP-derived city or region when precise location is not available\nInteraction data such as searches, bookings, and messages\n\nc. Payment Information\nTransaction details and payment status',
        ),
        _Section(
          title: '3. How We Use Your Information',
          body:
              'We use your information to:\n• Create and manage user accounts\n• Match clients with service providers\n• Improve regional discovery results when precise location is not available\n• Process payments and send transaction updates\n• Improve app functionality and user experience\n• Ensure safety, security, and fraud prevention\n• Communicate important updates, alerts, or support messages',
        ),
        _Section(
          title: '4. Sharing of Information',
          body:
              'We do not sell your personal data. Information may be shared only:\n• Between clients and service providers to complete a booking\n• With trusted third-party services (payment gateways, verification services)\n• When required by law or legal authorities',
        ),
        _Section(
          title: '5. Data Storage & Security',
          body:
              'We use reasonable technical and organizational measures to protect your data against unauthorized access, loss, or misuse. While we strive to protect your information, no digital platform can guarantee absolute security.',
        ),
        _Section(
          title: '6. User Control & Choices',
          body:
              'You have the right to:\n• Access and update your personal information\n• Delete or deactivate your account\n• Opt out of non-essential notifications',
        ),
        _Section(
          title: '7. IP Geolocation Attribution',
          body:
              'Coarse IP geolocation is used only to improve regional discovery when precise location is not available. IP geolocation by DB-IP (https://db-ip.com).',
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _TermsPrivacyColors.contentHeading,
              fontSize: 18,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: const TextStyle(
              color: _TermsPrivacyColors.contentBody,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
