import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../models/doctor_model.dart';
import '../widgets/doctor_card.dart';
import '../widgets/doctor_filter_sheet.dart';
import '../widgets/doctor_map_view.dart';

class NearbyDoctorsScreen extends StatefulWidget {
  const NearbyDoctorsScreen({super.key});

  @override
  State<NearbyDoctorsScreen> createState() => _NearbyDoctorsScreenState();
}

class _NearbyDoctorsScreenState extends State<NearbyDoctorsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  String _sortBy = 'nearest';
  double _minRating = 0;
  List<DoctorModel> _doctors = [];
  List<DoctorModel> _filteredDoctors = [];
  final Set<String> _favorites = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadDoctors();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDoctors() async {
    setState(() => _isLoading = true);
    // TODO: Replace with Google Places API call
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() {
      _doctors = DoctorModel.mockList();
      _filteredDoctors = List.from(_doctors);
      _isLoading = false;
    });
  }

  void _onSearch(String query) {
    setState(() {
      _filteredDoctors = _doctors.where((d) {
        final q = query.toLowerCase();
        return d.name.toLowerCase().contains(q) ||
            d.hospitalName.toLowerCase().contains(q) ||
            d.specialization.toLowerCase().contains(q);
      }).toList();
    });
  }

  void _applyFilters({required String sortBy, required double minRating}) {
    setState(() {
      _sortBy = sortBy;
      _minRating = minRating;
      _filteredDoctors = _doctors
          .where((d) => d.rating >= minRating)
          .toList();
      if (sortBy == 'nearest') {
        _filteredDoctors.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      } else if (sortBy == 'rating') {
        _filteredDoctors.sort((a, b) => b.rating.compareTo(a.rating));
      }
    });
  }

  void _toggleFavorite(String doctorId) {
    setState(() {
      if (_favorites.contains(doctorId)) {
        _favorites.remove(doctorId);
      } else {
        _favorites.add(doctorId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.nearbyDoctors),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: _showFilterSheet,
            tooltip: 'Filter',
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.list_rounded), text: 'List'),
            Tab(icon: Icon(Icons.map_rounded), text: 'Map'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _buildSearchBar(isDark),
          ),

          // Sort chips
          _buildSortChips(isDark),

          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildListView(isDark),
                DoctorMapView(doctors: _filteredDoctors),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : const Color(0xFFF5F8FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearch,
        style: AppTextStyles.bodyMedium,
        decoration: InputDecoration(
          hintText: AppStrings.searchClinics,
          hintStyle: AppTextStyles.bodyMedium.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
          prefixIcon: const Icon(Icons.search_rounded,
              size: 20, color: AppColors.primary),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    _onSearch('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSortChips(bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Text(
            '${_filteredDoctors.length} found  •',
            style: AppTextStyles.bodySmall.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(width: 10),
          _SortChip(
            label: 'Nearest',
            icon: Icons.near_me_rounded,
            isSelected: _sortBy == 'nearest',
            onTap: () => _applyFilters(
                sortBy: 'nearest', minRating: _minRating),
          ),
          const SizedBox(width: 8),
          _SortChip(
            label: 'Top Rated',
            icon: Icons.star_rounded,
            isSelected: _sortBy == 'rating',
            onTap: () =>
                _applyFilters(sortBy: 'rating', minRating: _minRating),
          ),
          const SizedBox(width: 8),
          _SortChip(
            label: 'Open Now',
            icon: Icons.access_time_rounded,
            isSelected: _sortBy == 'open',
            onTap: () =>
                _applyFilters(sortBy: 'open', minRating: _minRating),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(bool isDark) {
    if (_isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (_, __) => _DoctorCardSkeleton(),
      );
    }

    if (_filteredDoctors.isEmpty) {
      return const EmptyState(
        icon: Icons.local_hospital_rounded,
        title: AppStrings.noDoctorsFound,
        subtitle: 'Try adjusting your filters or search terms.',
        iconColor: AppColors.primary,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: _filteredDoctors.length,
      itemBuilder: (context, index) {
        final doctor = _filteredDoctors[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: DoctorCard(
            doctor: doctor,
            isFavorite: _favorites.contains(doctor.id),
            onFavoriteToggle: () => _toggleFavorite(doctor.id),
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.doctorDetail,
              arguments: doctor,
            ),
          ),
        );
      },
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DoctorFilterSheet(
        currentSort: _sortBy,
        minRating: _minRating,
        onApply: _applyFilters,
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color: isSelected ? Colors.white : AppColors.primary),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: isSelected ? Colors.white : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      height: 130,
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.borderLight,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
