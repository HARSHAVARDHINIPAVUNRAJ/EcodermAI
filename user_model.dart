class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final int? age;
  final String? gender;
  final double? height;
  final double? weight;
  final String skinType;
  final String? allergies;
  final String? existingConditions;
  final String? medications;
  final double outdoorHours;
  final double waterIntake;
  final String lifestyle;
  final List<String> favoriteDoctors;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.age,
    this.gender,
    this.height,
    this.weight,
    this.skinType = 'Normal',
    this.allergies,
    this.existingConditions,
    this.medications,
    this.outdoorHours = 2.0,
    this.waterIntake = 2.0,
    this.lifestyle = 'Moderately Active',
    this.favoriteDoctors = const [],
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        uid: json['uid'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        photoUrl: json['photoUrl'] as String?,
        age: json['age'] as int?,
        gender: json['gender'] as String?,
        height: (json['height'] as num?)?.toDouble(),
        weight: (json['weight'] as num?)?.toDouble(),
        skinType: json['skinType'] as String? ?? 'Normal',
        allergies: json['allergies'] as String?,
        existingConditions: json['existingConditions'] as String?,
        medications: json['medications'] as String?,
        outdoorHours: (json['outdoorHours'] as num? ?? 2.0).toDouble(),
        waterIntake: (json['waterIntake'] as num? ?? 2.0).toDouble(),
        lifestyle: json['lifestyle'] as String? ?? 'Moderately Active',
        favoriteDoctors:
            List<String>.from(json['favoriteDoctors'] ?? []),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'email': email,
        'photoUrl': photoUrl,
        'age': age,
        'gender': gender,
        'height': height,
        'weight': weight,
        'skinType': skinType,
        'allergies': allergies,
        'existingConditions': existingConditions,
        'medications': medications,
        'outdoorHours': outdoorHours,
        'waterIntake': waterIntake,
        'lifestyle': lifestyle,
        'favoriteDoctors': favoriteDoctors,
        'createdAt': createdAt.toIso8601String(),
      };

  double get bmi {
    if (height == null || weight == null || height! <= 0) return 0;
    final h = height! / 100;
    return weight! / (h * h);
  }

  String get bmiLabel {
    final b = bmi;
    if (b == 0) return 'N/A';
    if (b < 18.5) return 'Underweight';
    if (b < 25) return 'Normal';
    if (b < 30) return 'Overweight';
    return 'Obese';
  }

  UserModel copyWith({
    String? name,
    String? photoUrl,
    int? age,
    String? gender,
    double? height,
    double? weight,
    String? skinType,
    String? allergies,
    String? existingConditions,
    String? medications,
    double? outdoorHours,
    double? waterIntake,
    String? lifestyle,
    List<String>? favoriteDoctors,
  }) =>
      UserModel(
        uid: uid,
        name: name ?? this.name,
        email: email,
        photoUrl: photoUrl ?? this.photoUrl,
        age: age ?? this.age,
        gender: gender ?? this.gender,
        height: height ?? this.height,
        weight: weight ?? this.weight,
        skinType: skinType ?? this.skinType,
        allergies: allergies ?? this.allergies,
        existingConditions:
            existingConditions ?? this.existingConditions,
        medications: medications ?? this.medications,
        outdoorHours: outdoorHours ?? this.outdoorHours,
        waterIntake: waterIntake ?? this.waterIntake,
        lifestyle: lifestyle ?? this.lifestyle,
        favoriteDoctors: favoriteDoctors ?? this.favoriteDoctors,
        createdAt: createdAt,
      );
}
