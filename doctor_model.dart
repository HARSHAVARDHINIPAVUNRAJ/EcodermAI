class DoctorModel {
  final String id;
  final String name;
  final String hospitalName;
  final String specialization;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final String address;
  final String phone;
  final String? photoUrl;
  final bool isOpenNow;
  final String consultationHours;
  final double latitude;
  final double longitude;
  final List<String> availableDays;
  final int consultationFee;
  final bool hasOnlineBooking;
  final List<String> languages;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.hospitalName,
    required this.specialization,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.address,
    required this.phone,
    this.photoUrl,
    required this.isOpenNow,
    required this.consultationHours,
    required this.latitude,
    required this.longitude,
    required this.availableDays,
    required this.consultationFee,
    required this.hasOnlineBooking,
    this.languages = const ['English'],
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) => DoctorModel(
        id: json['id'] as String,
        name: json['name'] as String,
        hospitalName: json['hospital_name'] as String,
        specialization: json['specialization'] as String,
        rating: (json['rating'] as num).toDouble(),
        reviewCount: json['review_count'] as int,
        distanceKm: (json['distance_km'] as num).toDouble(),
        address: json['address'] as String,
        phone: json['phone'] as String,
        photoUrl: json['photo_url'] as String?,
        isOpenNow: json['is_open_now'] as bool,
        consultationHours: json['consultation_hours'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        availableDays: List<String>.from(json['available_days'] ?? []),
        consultationFee: json['consultation_fee'] as int? ?? 0,
        hasOnlineBooking: json['has_online_booking'] as bool? ?? false,
        languages: List<String>.from(json['languages'] ?? ['English']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'hospital_name': hospitalName,
        'specialization': specialization,
        'rating': rating,
        'review_count': reviewCount,
        'distance_km': distanceKm,
        'address': address,
        'phone': phone,
        'photo_url': photoUrl,
        'is_open_now': isOpenNow,
        'consultation_hours': consultationHours,
        'latitude': latitude,
        'longitude': longitude,
        'available_days': availableDays,
        'consultation_fee': consultationFee,
        'has_online_booking': hasOnlineBooking,
        'languages': languages,
      };

  static List<DoctorModel> mockList() => [
        const DoctorModel(
          id: 'd1',
          name: 'Dr. Sarah Mitchell',
          hospitalName: 'City Dermatology Center',
          specialization: 'Dermatologist & Skin Surgeon',
          rating: 4.9,
          reviewCount: 312,
          distanceKm: 0.8,
          address: '45 Park Avenue, Medical District',
          phone: '+1 (555) 234-5678',
          isOpenNow: true,
          consultationHours: 'Mon–Sat: 9AM – 6PM',
          latitude: 37.7749,
          longitude: -122.4194,
          availableDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
          consultationFee: 150,
          hasOnlineBooking: true,
          languages: ['English', 'Spanish'],
        ),
        const DoctorModel(
          id: 'd2',
          name: 'Dr. James Okonkwo',
          hospitalName: 'Metro Skin & Allergy Clinic',
          specialization: 'Board-Certified Dermatologist',
          rating: 4.7,
          reviewCount: 189,
          distanceKm: 1.4,
          address: '112 Health Boulevard, Suite 3',
          phone: '+1 (555) 876-5432',
          isOpenNow: true,
          consultationHours: 'Mon–Fri: 8AM – 5PM',
          latitude: 37.7819,
          longitude: -122.4115,
          availableDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          consultationFee: 120,
          hasOnlineBooking: true,
        ),
        const DoctorModel(
          id: 'd3',
          name: 'Dr. Priya Nair',
          hospitalName: 'Advanced Skin Care Institute',
          specialization: 'Cosmetic & Medical Dermatologist',
          rating: 4.8,
          reviewCount: 256,
          distanceKm: 2.1,
          address: '78 Wellness Way, North District',
          phone: '+1 (555) 345-6789',
          isOpenNow: false,
          consultationHours: 'Tue–Sun: 10AM – 7PM',
          latitude: 37.7689,
          longitude: -122.4301,
          availableDays: ['Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          consultationFee: 180,
          hasOnlineBooking: false,
          languages: ['English', 'Hindi', 'Tamil'],
        ),
        const DoctorModel(
          id: 'd4',
          name: 'Dr. Michael Chen',
          hospitalName: 'General Hospital – Dermatology Dept.',
          specialization: 'Pediatric & Adult Dermatologist',
          rating: 4.5,
          reviewCount: 134,
          distanceKm: 3.6,
          address: '200 Hospital Road, East Wing',
          phone: '+1 (555) 456-7890',
          isOpenNow: true,
          consultationHours: 'Mon–Fri: 9AM – 4PM',
          latitude: 37.7860,
          longitude: -122.4050,
          availableDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          consultationFee: 100,
          hasOnlineBooking: true,
          languages: ['English', 'Mandarin'],
        ),
        const DoctorModel(
          id: 'd5',
          name: 'Dr. Amara Hassan',
          hospitalName: 'SkinHealth Plus Clinic',
          specialization: 'Dermatologist & Trichologist',
          rating: 4.6,
          reviewCount: 98,
          distanceKm: 4.2,
          address: '33 Green Street, West Side',
          phone: '+1 (555) 567-8901',
          isOpenNow: true,
          consultationHours: 'Mon–Sat: 11AM – 8PM',
          latitude: 37.7700,
          longitude: -122.4250,
          availableDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
          consultationFee: 130,
          hasOnlineBooking: false,
          languages: ['English', 'Arabic', 'French'],
        ),
      ];
}
