import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:animate_do/animate_do.dart';

class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        'Error',
        'Could not launch $url',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Enhanced App Bar with Logo Animation
          SliverAppBar(
            expandedHeight: 220,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 20),
              title: FadeInUp(
                child: const Text(
                  'About MediCare',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              background: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF4A90E2), Color(0xFF6BCB77)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                  ),
                  // Animated background elements
                  Positioned(
                    top: 50,
                    right: 20,
                    child: FadeInDown(
                      delay: const Duration(milliseconds: 500),
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 30,
                    left: 30,
                    child: FadeInUp(
                      delay: const Duration(milliseconds: 700),
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  // Central Logo with animation
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 30),
                        ZoomIn(
                          delay: const Duration(milliseconds: 300),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.medical_services,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(height: 35,)
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Content with staggered animations
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // App Info Card
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: _buildAppInfoCard(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Features Card
                  FadeInUp(
                    delay: const Duration(milliseconds: 600),
                    child: _buildFeaturesCard(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Team Card
                  FadeInUp(
                    delay: const Duration(milliseconds: 800),
                    child: _buildTeamCard(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Contact & Links Card
                  FadeInUp(
                    delay: const Duration(milliseconds: 1000),
                    child: _buildContactCard(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Legal Info Card
                  FadeInUp(
                    delay: const Duration(milliseconds: 1200),
                    child: _buildLegalCard(),
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfoCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.blue.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    color: Colors.blue,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  'App Information',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            _buildInfoRow('Version', '1.0.0'),
            const SizedBox(height: 12),
            _buildInfoRow('Last Updated', 'December 2024'),
            const SizedBox(height: 12),
            _buildInfoRow('Size', '~15 MB'),
            const SizedBox(height: 12),
            _buildInfoRow('Platform', 'Android & iOS'),
            
            const SizedBox(height: 20),
            
            const Text(
              'MediCare is your personal medicine reminder and health companion. Never miss a dose again with our smart notification system and comprehensive medicine management features.',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF5A6B7C),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ),
        const Text(' : ', style: TextStyle(fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF2C3E50),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturesCard() {
    final features = [
      {
        'icon': Icons.alarm,
        'title': 'Smart Reminders',
        'description': 'Never miss a dose with intelligent notifications',
        'color': Colors.orange,
      },
      {
        'icon': Icons.track_changes,
        'title': 'Medicine Tracking',
        'description': 'Keep track of all your medications in one place',
        'color': Colors.green,
      },
      {
        'icon': Icons.analytics,
        'title': 'Health Analytics',
        'description': 'Monitor your medication adherence and patterns',
        'color': Colors.purple,
      },
      {
        'icon': Icons.security,
        'title': 'Data Security',
        'description': 'Your health data is encrypted and secure',
        'color': Colors.red,
      },
    ];

    return Card(
      elevation: 8,
      shadowColor: Colors.green.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.star,
                    color: Colors.green,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  'Key Features',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            ...features.map((feature) => _buildFeatureItem(
              icon: feature['icon'] as IconData,
              title: feature['title'] as String,
              description: feature['description'] as String,
              color: feature['color'] as Color,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.purple.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.group,
                    color: Colors.purple,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  'Development Team',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              'MediCare is developed by a passionate team of healthcare technology enthusiasts dedicated to improving medication adherence and patient health outcomes.',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF5A6B7C),
                height: 1.6,
              ),
            ),
            
            const SizedBox(height: 16),
            
            const Text(
              '🎯 Our Mission',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
            
            const SizedBox(height: 8),
            
            const Text(
              'To make healthcare more accessible and help people manage their medications effectively through innovative technology solutions.',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF5A6B7C),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.cyan.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.cyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.contact_support,
                    color: Colors.cyan,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  'Contact & Links',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            _buildContactItem(
              icon: Icons.email,
              title: 'Email Support',
              subtitle: 'support@medicare.com',
              color: Colors.blue,
              onTap: () => _launchURL('mailto:support@medicare.com'),
            ),
            
            _buildContactItem(
              icon: Icons.web,
              title: 'Website',
              subtitle: 'www.medicare.com',
              color: Colors.green,
              onTap: () => _launchURL('https://medicare.com'),
            ),
            
            _buildContactItem(
              icon: Icons.privacy_tip,
              title: 'Privacy Policy',
              subtitle: 'View our privacy policy',
              color: Colors.orange,
              onTap: () => _launchURL('https://medicare.com/privacy'),
            ),
            
            _buildContactItem(
              icon: Icons.article,
              title: 'Terms of Service',
              subtitle: 'View terms and conditions',
              color: Colors.purple,
              onTap: () => _launchURL('https://medicare.com/terms'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegalCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.grey.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.gavel,
                    color: Colors.grey,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  'Legal Information',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              '© 2024 MediCare. All rights reserved.',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
            
            const SizedBox(height: 12),
            
            const Text(
              'This app is designed to assist with medication management. It should not replace professional medical advice. Always consult healthcare professionals for medical decisions.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF5A6B7C),
                height: 1.5,
              ),
            ),
            
            const SizedBox(height: 12),
            
            const Text(
              'Made with ❤️ for better healthcare',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4A90E2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
