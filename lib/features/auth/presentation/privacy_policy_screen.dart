import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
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
          'Privacy Policy',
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
                    colors: [Color(0xFF2178D0), Color(0xFF1AA7EC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRONTOW Privacy Policy',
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
                      'Your privacy is important to us. This policy explains how we collect, use, and protect your information.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.95),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Privacy Policy Content
              _buildSection(
                '1. Information We Collect',
                'We collect information to provide better services to all our users. The types of information we collect include:\n\n'
                '1.1 Personal Information:\n'
                '• Name, email address, and phone number\n'
                '• Delivery addresses and billing information\n'
                '• Date of birth and gender (optional)\n'
                '• Profile pictures (optional)\n\n'
                '1.2 Usage Information:\n'
                '• App usage patterns and preferences\n'
                '• Device information and unique identifiers\n'
                '• Location data (when permission is granted)\n'
                '• Transaction history and order details\n\n'
                '1.3 Technical Information:\n'
                '• IP address and browser information\n'
                '• Cookies and similar technologies\n'
                '• Log files and analytics data',
              ),

              _buildSection(
                '2. How We Use Your Information',
                'We use the information we collect to:\n\n'
                '• Provide, maintain, and improve our services\n'
                '• Process orders and manage deliveries\n'
                '• Send important notifications about your account\n'
                '• Provide customer support and resolve issues\n'
                '• Personalize your experience and recommendations\n'
                '• Conduct research and analytics to improve our platform\n'
                '• Prevent fraud and maintain security\n'
                '• Comply with legal obligations and enforce our terms',
              ),

              _buildSection(
                '3. Information Sharing and Disclosure',
                'We do not sell, trade, or rent your personal information to third parties. We may share your information only in the following circumstances:\n\n'
                '3.1 Service Providers:\n'
                '• Delivery partners for order fulfillment\n'
                '• Payment processors for secure transactions\n'
                '• Cloud storage and hosting providers\n'
                '• Analytics and customer service tools\n\n'
                '3.2 Legal Requirements:\n'
                '• When required by law or legal process\n'
                '• To protect our rights, property, or safety\n'
                '• In case of business merger or acquisition\n\n'
                '3.3 With Your Consent:\n'
                '• When you explicitly agree to share information\n'
                '• For marketing partners (only with opt-in consent)',
              ),

              _buildSection(
                '4. Data Security',
                'We implement appropriate security measures to protect your personal information:\n\n'
                '• Encryption of sensitive data in transit and at rest\n'
                '• Secure payment processing through certified providers\n'
                '• Regular security assessments and updates\n'
                '• Limited access to personal information on a need-to-know basis\n'
                '• Multi-factor authentication for admin accounts\n'
                '• Regular backup and disaster recovery procedures\n\n'
                'However, no method of transmission over the internet is 100% secure, and we cannot guarantee absolute security.',
              ),

              _buildSection(
                '5. Your Privacy Rights',
                'You have the following rights regarding your personal information:\n\n'
                '5.1 Access and Portability:\n'
                '• Request a copy of your personal data\n'
                '• Download your data in a structured format\n\n'
                '5.2 Correction and Updates:\n'
                '• Update or correct your personal information\n'
                '• Modify your preferences and settings\n\n'
                '5.3 Deletion:\n'
                '• Request deletion of your personal data\n'
                '• Close your account permanently\n\n'
                '5.4 Control:\n'
                '• Opt-out of marketing communications\n'
                '• Manage cookie preferences\n'
                '• Control location data sharing',
              ),

              _buildSection(
                '6. Cookies and Tracking Technologies',
                'We use cookies and similar technologies to:\n\n'
                '• Remember your preferences and login status\n'
                '• Analyze how you use our services\n'
                '• Provide personalized content and advertisements\n'
                '• Improve our services and user experience\n\n'
                'Cookie Types:\n'
                '• Essential cookies (required for basic functionality)\n'
                '• Analytics cookies (for usage statistics)\n'
                '• Preference cookies (to remember your settings)\n'
                '• Marketing cookies (for personalized ads)\n\n'
                'You can control cookies through your browser settings, but disabling some cookies may affect functionality.',
              ),

              _buildSection(
                '7. Third-Party Services',
                'Our app integrates with third-party services that have their own privacy policies:\n\n'
                '• Payment Gateways (Razorpay, etc.)\n'
                '• Social Media Platforms\n'
                '• Analytics Services (Google Analytics)\n'
                '• Cloud Storage Providers\n'
                '• Delivery and Logistics Partners\n\n'
                'We encourage you to review the privacy policies of these third-party services. We are not responsible for their privacy practices.',
              ),

              _buildSection(
                '8. Children\'s Privacy',
                'Our services are not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13.\n\n'
                'If you are a parent or guardian and believe your child has provided us with personal information, please contact us immediately. We will delete such information from our records.',
              ),

              _buildSection(
                '9. International Data Transfers',
                'Your information may be transferred to and processed in countries other than your own. We ensure adequate protection through:\n\n'
                '• Standard contractual clauses\n'
                '• Adequacy decisions by relevant authorities\n'
                '• Certification schemes and codes of conduct\n'
                '• Your explicit consent when required\n\n'
                'We take steps to ensure your privacy rights are protected regardless of where your information is processed.',
              ),

              _buildSection(
                '10. Data Retention',
                'We retain your personal information for as long as necessary to:\n\n'
                '• Provide our services to you\n'
                '• Comply with legal obligations\n'
                '• Resolve disputes and enforce agreements\n'
                '• Maintain security and prevent fraud\n\n'
                'Retention Periods:\n'
                '• Account information: Until account deletion\n'
                '• Transaction records: 7 years (for legal compliance)\n'
                '• Analytics data: 26 months\n'
                '• Marketing data: Until you opt-out\n'
                '• Log files: 90 days',
              ),

              _buildSection(
                '11. Changes to This Privacy Policy',
                'We may update this Privacy Policy from time to time. When we do:\n\n'
                '• We will notify you through the app or email\n'
                '• We will update the "Last Updated" date\n'
                '• Significant changes will require your renewed consent\n'
                '• You can review the updated policy at any time\n\n'
                'Continued use of our services after changes constitutes acceptance of the updated policy.',
              ),

              _buildSection(
                '12. Contact Us',
                'If you have questions, concerns, or requests regarding this Privacy Policy or your personal information:\n\n'
                '📧 Email: privacy@prontow.com\n'
                '📱 Phone: +91-XXX-XXX-XXXX\n'
                '🏢 Address: [Your Business Address]\n'
                '🌐 Website: www.prontow.com/privacy\n\n'
                'Data Protection Officer: dpo@prontow.com\n\n'
                'We will respond to your inquiries within 30 days.',
              ),

              // Footer
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Column(
                  children: [
                    Text(
                      'Your Privacy Matters',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2178D0),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'We are committed to protecting your privacy and handling your data responsibly. If you have any concerns, please don\'t hesitate to contact us.',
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
            color: const Color(0xFF2178D0),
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