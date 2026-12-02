import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_card.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;
  bool _sosActive = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.emergency),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSOSButton(),
            const SizedBox(height: 24),
            _buildEmergencyContactsCard(isDark),
            const SizedBox(height: 20),
            _buildQuickCallGrid(isDark),
            const SizedBox(height: 20),
            _buildNearbyHospitalsCard(isDark),
            const SizedBox(height: 20),
            _buildFirstAidCard(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildSOSButton() {
    return Center(
      child: GestureDetector(
        onLongPress: _activateSOS,
        onTap: () => _callNumber('911'),
        child: AnimatedBuilder(
          animation: _pulseAnim,
          builder: (context, child) {
            return Transform.scale(
              scale: _sosActive ? _pulseAnim.value : 1.0,
              child: child,
            );
          },
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [AppColors.error, AppColors.error.withOpacity(0.8)],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.error.withOpacity(0.4),
                  blurRadius: _sosActive ? 40 : 20,
                  spreadRadius: _sosActive ? 10 : 0,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.sos_rounded, color: Colors.white, size: 52),
                const SizedBox(height: 6),
                Text('CALL 911',
                    style: AppTextStyles.titleSmall
                        .copyWith(color: Colors.white, letterSpacing: 1)),
                Text('Tap to call • Hold for SOS',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: Colors.white70)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyContactsCard(bool isDark) {
    final contacts = [
      _Contact('Emergency Services', 'Police / Ambulance / Fire', '911',
          Icons.local_police_rounded, AppColors.error),
      _Contact('Health Helpline', 'National Health Helpline', '104',
          Icons.medical_services_rounded, AppColors.primary),
      _Contact('Skin Emergency', 'Dermatology Advice Line',
          '1-800-DERM-123', Icons.face_retouching_natural_rounded,
          AppColors.secondary),
    ];

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.contacts_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Text(AppStrings.emergencyContacts,
                  style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: 14),
          ...contacts.map((c) => _ContactTile(
              contact: c,
              onCall: () => _callNumber(c.number),
              showDivider: c != contacts.last)),
        ],
      ),
    );
  }

  Widget _buildQuickCallGrid(bool isDark) {
    final items = [
      _QuickAction(Icons.local_hospital_rounded, 'Hospital',
          AppColors.error, () => _callNumber('911')),
      _QuickAction(Icons.local_pharmacy_rounded, 'Pharmacy',
          AppColors.secondary, () => _findNearby('pharmacy')),
      _QuickAction(Icons.directions_rounded, 'Navigate',
          AppColors.primary, () => _findNearby('hospital')),
      _QuickAction(Icons.share_location_rounded, 'Share Location',
          AppColors.accent, () {}),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _QuickActionTile(item: items[i], isDark: isDark),
    );
  }

  Widget _buildNearbyHospitalsCard(bool isDark) {
    final hospitals = [
      ('City General Hospital', '0.8 km', '⭐ 4.5', true),
      ('Metro Medical Center', '1.4 km', '⭐ 4.3', true),
      ('SkinCare Emergency Clinic', '2.1 km', '⭐ 4.7', false),
    ];

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_hospital_rounded,
                  color: AppColors.error, size: 18),
              const SizedBox(width: 8),
              Text(AppStrings.nearbyHospitals,
                  style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: 14),
          ...hospitals.map((h) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: (h.$4 ? AppColors.success : AppColors.error)
                            .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.local_hospital_rounded,
                          color: h.$4 ? AppColors.success : AppColors.error,
                          size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.$1, style: AppTextStyles.titleSmall),
                          Text(
                              '${h.$2} • ${h.$3} • ${h.$4 ? "Open" : "Closed"}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              )),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.directions_rounded,
                          color: AppColors.primary, size: 20),
                      onPressed: () => _findNearby('hospital'),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildFirstAidCard(bool isDark) {
    final tips = [
      (Icons.water_drop_rounded, 'For Burns',
          'Cool with running water for 10–20 min. Do not apply ice or butter.',
          AppColors.error),
      (Icons.healing_rounded, 'For Severe Rash',
          'Rinse with cool water, avoid scratching. Apply calamine lotion.',
          AppColors.warning),
      (Icons.warning_rounded, 'Anaphylaxis',
          'Use EpiPen if available and call 911 immediately.',
          AppColors.riskVeryHigh),
    ];

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.medical_information_rounded,
                  color: AppColors.secondary, size: 18),
              const SizedBox(width: 8),
              Text('First Aid Quick Reference',
                  style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: 14),
          ...tips.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: t.$4.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(t.$1, color: t.$4, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.$2, style: AppTextStyles.titleSmall),
                          Text(t.$3,
                              style: AppTextStyles.bodySmall
                                  .copyWith(height: 1.4)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Future<void> _callNumber(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _findNearby(String type) async {
    final uri =
        Uri.parse('https://www.google.com/maps/search/$type+near+me');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _activateSOS() {
    setState(() => _sosActive = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('SOS Activated — Calling Emergency Services'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
    _callNumber('911');
    Future.delayed(
        const Duration(seconds: 3),
        () => mounted ? setState(() => _sosActive = false) : null);
  }
}

class _Contact {
  final String name, role, number;
  final IconData icon;
  final Color color;
  const _Contact(
      this.name, this.role, this.number, this.icon, this.color);
}

class _ContactTile extends StatelessWidget {
  final _Contact contact;
  final VoidCallback onCall;
  final bool showDivider;
  const _ContactTile(
      {required this.contact,
      required this.onCall,
      required this.showDivider});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: contact.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(contact.icon, color: contact.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.name, style: AppTextStyles.titleSmall),
                    Text(contact.role,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textSecondaryLight)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onCall,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: contact.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.phone_rounded,
                          color: contact.color, size: 14),
                      const SizedBox(width: 4),
                      Text(contact.number,
                          style: AppTextStyles.labelMedium
                              .copyWith(color: contact.color)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(this.icon, this.label, this.color, this.onTap);
}

class _QuickActionTile extends StatelessWidget {
  final _QuickAction item;
  final bool isDark;
  const _QuickActionTile({required this.item, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: item.color.withOpacity(0.25)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(item.icon, color: item.color, size: 19),
            ),
            const SizedBox(height: 6),
            Text(item.label,
                style: AppTextStyles.labelSmall,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
