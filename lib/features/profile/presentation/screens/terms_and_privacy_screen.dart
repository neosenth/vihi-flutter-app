import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_spacing.dart';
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
      backgroundColor: Colors.white,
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
        title: const Text(
          'Terms and Privacy Policy',
          style: TextStyle(
            color: _TermsPrivacyColors.title,
            fontSize: 18,
            fontWeight: FontWeight.w500,
            height: 1.5,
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
                  Tab(text: 'Terms of Service'),
                  Tab(text: 'Privacy Policy'),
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
      body: TabBarView(
        controller: _tabController,
        children: [_TermsOfServiceContent(), _PrivacyPolicyContent()],
      ),
    );
  }
}

class _TermsOfServiceContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePaddingHorizontal,
        vertical: 20,
      ),
      children: [
        _Section(
          title: '1. Acceptance of Terms',
          body:
              'By accessing or using this platform ("App"), you agree to be bound by these Terms of Service. If you do not agree with any part of these terms, you must not use the App. We reserve the right to update or modify these terms at any time, and continued use of the App constitutes acceptance of those changes.',
        ),
        _Section(
          title: '2. Eligibility',
          body:
              'You must be at least 18 years old to create an account and use the App. By registering, you confirm that all information provided is accurate, complete, and up to date.',
        ),
        _Section(
          title: '3. User Accounts & Responsibilities',
          body:
              'Users are responsible for maintaining the confidentiality of their account credentials. You agree to accept responsibility for all activities that occur under your account. Any misuse, unauthorized access, or suspicious activity must be reported immediately.',
        ),
        _Section(
          title: '4. Service Providers (Gig Workers)',
          body:
              'Service providers must:\n• Provide accurate information about skills, pricing, availability, and experience\n• Deliver services in a professional, lawful, and timely manner\n• Comply with applicable laws, regulations, and community guidelines\n\nThe App does not guarantee the quality of services provided and is not responsible for disputes arising from service delivery.',
        ),
        _Section(
          title: '5. Clients (Service Seekers)',
          body:
              'Clients (service seekers) must:\n• Provide accurate information when posting or requesting services\n• Communicate professionally and pay for services as agreed\n• Comply with applicable laws and platform guidelines\n\nAny attempt to bypass the platform\'s payment or communication systems may result in account suspension.',
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _PrivacyPolicyContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePaddingHorizontal,
        vertical: 20,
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
              'We may collect the following types of information:\n\na. Personal Information\nName, phone number, email address\nProfile details (skills, experience, location)\nIdentity verification details (where required)\n\nb. Account & Usage Information\nLogin activity and device information\nInteraction data such as searches, bookings, and messages\n\nc. Payment Information\nTransaction details and payment status',
        ),
        _Section(
          title: '3. How We Use Your Information',
          body:
              'We use your information to:\n• Create and manage user accounts\n• Match clients with service providers\n• Process payments and send transaction updates\n• Improve app functionality and user experience\n• Ensure safety, security, and fraud prevention\n• Communicate important updates, alerts, or support messages',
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
