import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Terms & Conditions',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1BA158), Color(0xFF70C650)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRONTOW Terms & Conditions',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Last Updated: November 13, 2025',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Please read these terms carefully before using our services.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.95),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Terms Content
              _buildSection(
                '1. Acceptance of Terms',
                'By accessing and using the PRONTOW mobile application and services, you accept and agree to be bound by the terms and provision of this agreement. If you do not agree to abide by the above, please do not use this service.',
              ),

              _buildSection(
                '2. Service Description',
                'PRONTOW is a comprehensive platform that provides:\n\n'
                '• E-commerce marketplace for books, notebooks, and educational materials\n'
                '• Gaming and prediction platform with virtual trading\n'
                '• Wallet services for secure transactions\n'
                '• Order tracking and delivery services\n'
                '• User profile and address management\n\n'
                'We reserve the right to modify, suspend, or discontinue any aspect of the service at any time.',
              ),

              _buildSection(
                '3. User Registration and Account',
                '3.1 Account Creation: Users must provide accurate, current, and complete information during registration.\n\n'
                '3.2 Account Security: You are responsible for maintaining the confidentiality of your account credentials.\n\n'
                '3.3 Age Requirement: Users must be at least 18 years old or have parental consent to use our services.\n\n'
                '3.4 Account Termination: We reserve the right to suspend or terminate accounts that violate these terms.',
              ),

              _buildSection(
                '4. E-commerce Terms',
                '4.1 Product Information: We strive to display accurate product information, but cannot guarantee complete accuracy.\n\n'
                '4.2 Pricing: All prices are subject to change without notice. Prices displayed include applicable taxes.\n\n'
                '4.3 Order Processing: Orders are subject to acceptance and availability. We reserve the right to cancel orders.\n\n'
                '4.4 Payment: We accept various payment methods as displayed during checkout. All transactions are secure.\n\n'
                '4.5 Delivery: Delivery times are estimates and may vary based on location and product availability.',
              ),

              _buildSection(
                '5. Gaming and Prediction Platform',
                '5.1 Virtual Trading: Our gaming platform offers virtual trading experiences with virtual currency.\n\n'
                '5.2 No Real Money Gambling: All gaming activities use virtual credits and do not constitute real money gambling.\n\n'
                '5.3 Fair Play: Users must engage in fair play. Any manipulation or fraudulent activity will result in account suspension.\n\n'
                '5.4 Game Rules: Specific game rules are available within each game section and must be followed.\n\n'
                '5.5 Virtual Rewards: All rewards earned are virtual and cannot be exchanged for real money.',
              ),

              _buildSection(
                '6. Wallet and Payment Terms',
                '6.1 Wallet Balance: Users can maintain a virtual wallet balance for transactions within the platform.\n\n'
                '6.2 Refunds: Refunds will be processed according to our refund policy and may take 5-7 business days.\n\n'
                '6.3 Transaction History: Complete transaction history is available in the user account section.\n\n'
                '6.4 Payment Security: All payment processing is handled through secure, encrypted channels.',
              ),

              _buildSection(
                '7. User Conduct',
                'Users agree not to:\n\n'
                '• Violate any applicable laws or regulations\n'
                '• Transmit harmful, offensive, or inappropriate content\n'
                '• Interfere with the proper functioning of the service\n'
                '• Attempt to gain unauthorized access to any part of the service\n'
                '• Use the service for any commercial purpose without permission\n'
                '• Engage in any fraudulent or deceptive practices',
              ),

              _buildSection(
                '8. Privacy and Data Protection',
                '8.1 Data Collection: We collect information necessary to provide our services as outlined in our Privacy Policy.\n\n'
                '8.2 Data Security: We implement appropriate security measures to protect user data.\n\n'
                '8.3 Data Sharing: We do not sell personal information to third parties without consent.\n\n'
                '8.4 Cookies: We use cookies to enhance user experience and analyze service usage.',
              ),

              _buildSection(
                '9. Intellectual Property',
                '9.1 Platform Content: All content, trademarks, and intellectual property on PRONTOW belong to us or our licensors.\n\n'
                '9.2 User Content: Users retain ownership of content they create but grant us license to use it on our platform.\n\n'
                '9.3 Copyright Protection: We respect intellectual property rights and expect users to do the same.\n\n'
                '9.4 DMCA Compliance: We comply with copyright laws and will respond to valid DMCA notices.',
              ),

              _buildSection(
                '10. Disclaimers and Limitation of Liability',
                '10.1 Service Availability: We do not guarantee uninterrupted service availability.\n\n'
                '10.2 Content Accuracy: While we strive for accuracy, we cannot guarantee all information is error-free.\n\n'
                '10.3 Liability Limitation: Our liability is limited to the maximum extent permitted by law.\n\n'
                '10.4 Third-Party Services: We are not responsible for third-party services or content.',
              ),

              _buildSection(
                '11. Modifications to Terms',
                'We reserve the right to modify these terms at any time. Users will be notified of significant changes through:\n\n'
                '• In-app notifications\n'
                '• Email notifications (if provided)\n'
                '• Updates to this terms page\n\n'
                'Continued use of the service after changes constitutes acceptance of new terms.',
              ),

              _buildSection(
                '12. Governing Law and Dispute Resolution',
                '12.1 Governing Law: These terms are governed by the laws of India.\n\n'
                '12.2 Jurisdiction: Any disputes will be resolved in the courts of [Your City], India.\n\n'
                '12.3 Alternative Dispute Resolution: We encourage resolution through mediation before litigation.\n\n'
                '12.4 Class Action Waiver: Users agree to resolve disputes individually, not as part of class action.',
              ),

              _buildSection(
                '13. Contact Information',
                'For questions about these Terms & Conditions, please contact us:\n\n'
                '📧 Email: support@prontow.com\n'
                '📱 Phone: +91-XXX-XXX-XXXX\n'
                '🏢 Address: [Your Business Address]\n'
                '🌐 Website: www.prontow.com\n\n'
                'We strive to respond to all inquiries within 24-48 hours.',
              ),

              // Footer
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  children: [
                    Text(
                      'Thank you for using PRONTOW!',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1BA158),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'By continuing to use our services, you acknowledge that you have read, understood, and agree to these Terms & Conditions.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1BA158),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: GoogleFonts.poppins(
            fontSize: 14,
            height: 1.6,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}