import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';
import '../models/doctor_model.dart';

class DoctorDetailScreen extends StatefulWidget {
  const DoctorDetailScreen({super.key});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final doctor =
        ModalRoute.of(context)?.settings.arguments as DoctorModel? ??
            DoctorModel.mockList().first;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor:
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Container(
                margin:
                    const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      _isFavorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      key: ValueKey(_isFavorite),
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  onPressed: () =>
                      setState(() => _isFavorite = !_isFavorite),
                ),
              ),
            ],
            title: Text('Doctor Profile',
                style: AppTextStyles.appBarTitle
                    .copyWith(color: Colors.white)),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeroBackground(doctor),
            ),
          ),
          SliverPadding(
            padding:
                const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 20),
                _buildInfoCard(doctor, isDark),
                const SizedBox(height: 16),
                _buildStatsRow(doctor),
                const SizedBox(height: 16),
                _buildContactCard(doctor, isDark),
                const SizedBox(height: 16),
                _buildAvailabilityCard(doctor, isDark),
                const SizedBox(height: 16),
                _buildLanguagesCard(doctor, isDark),
                const SizedBox(height: 24),
                GradientButton(
                  label: 'Book Appointment',
                  onPressed: doctor.hasOnlineBooking ? () {} : null,
                  icon: Icons.calendar_today_rounded,
                  height: 54,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Call',
                        onPressed: () =>
                            _callNumber(doctor.phone),
                        type: AppButtonType.secondary,
                        icon: Icons.phone_rounded,
                        size: AppButtonSize.medium,
                        customColor: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: 'Directions',
                        onPressed: () => _openMaps(
                            doctor.latitude, doctor.longitude),
                        type: AppButtonType.outlined,
                        icon: Icons.directions_rounded,
                        size: AppButtonSize.medium,
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBackground(DoctorModel doctor) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
          child: Row(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const Icon(Icons.person_rounded,
                    color: Colors.white, size: 44),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(doctor.name,
                        style: AppTextStyles.titleLarge
                            .copyWith(color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(doctor.specialization,
                        style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white.withOpacity(0.9))),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(
                            color: doctor.isOpenNow
                                ? AppColors.success
                                : Colors.red.shade300,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          doctor.isOpenNow ? 'Open Now' : 'Closed',
                          style: AppTextStyles.labelMedium
                              .copyWith(color: Colors.white.withOpacity(0.85)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(DoctorModel doctor, bool isDark) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(doctor.hospitalName, style: AppTextStyles.titleSmall),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  size: 14, color: AppColors.textSecondaryLight),
              const SizedBox(width: 4),
              Expanded(
                child: Text(doctor.address,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    )),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ...List.generate(5, (i) {
                return Icon(
                  i < doctor.rating.floor()
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: AppColors.warning,
                  size: 18,
                );
              }),
              const SizedBox(width: 8),
              Text(
                '${doctor.rating} (${doctor.reviewCount} reviews)',
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.warning),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(DoctorModel doctor) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.near_me_rounded,
            value: '${doctor.distanceKm.toStringAsFixed(1)} km',
            label: 'Distance',
            color: AppColors.tertiary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: Icons.payments_rounded,
            value: '\$${doctor.consultationFee}',
            label: 'Consult Fee',
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: Icons.event_available_rounded,
            value: '${doctor.availableDays.length} days',
            label: 'Available',
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildContactCard(DoctorModel doctor, bool isDark) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Contact Information', style: AppTextStyles.titleSmall),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.phone_rounded,
            value: doctor.phone,
            color: AppColors.success,
            onTap: () => _callNumber(doctor.phone),
          ),
          const Divider(height: 16),
          _InfoRow(
            icon: Icons.access_time_rounded,
            value: doctor.consultationHours,
            color: AppColors.primary,
          ),
          const Divider(height: 16),
          _InfoRow(
            icon: Icons.calendar_today_rounded,
            value: doctor.availableDays.join(' · '),
            color: AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityCard(DoctorModel doctor, bool isDark) {
    const allDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weekly Availability', style: AppTextStyles.titleSmall),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: allDays.map((day) {
              final isAvailable = doctor.availableDays.contains(day);
              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isAvailable
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        day.substring(0, 1),
                        style: AppTextStyles.labelMedium.copyWith(
                          color: isAvailable
                              ? Colors.white
                              : AppColors.textSecondaryLight,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isAvailable
                          ? AppColors.primary
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguagesCard(DoctorModel doctor, bool isDark) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.language_rounded,
                  color: AppColors.tertiary, size: 18),
              const SizedBox(width: 8),
              Text('Languages Spoken', style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: doctor.languages.map((lang) {
              return Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.tertiary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.tertiary.withOpacity(0.3)),
                ),
                child: Text(lang,
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.tertiary)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Future<void> _callNumber(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _openMaps(double lat, double lng) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const _StatTile(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 6),
          Text(value,
              style: AppTextStyles.titleSmall.copyWith(color: color)),
          Text(label,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  final VoidCallback? onTap;
  const _InfoRow(
      {required this.icon,
      required this.value,
      required this.color,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(value, style: AppTextStyles.bodyMedium)),
          if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: color, size: 18),
        ],
      ),
    );
  }
}
