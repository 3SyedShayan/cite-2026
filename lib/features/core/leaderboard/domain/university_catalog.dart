import 'package:detox/features/core/leaderboard/models/university_option.dart';

/// Curated static university directory (0 Firestore reads).
abstract class UniversityCatalog {
  static const List<UniversityOption> all = [
    UniversityOption(
      id: 'nust',
      shortName: 'NUST',
      name: 'National University of Sciences & Technology',
      city: 'Islamabad',
    ),
    UniversityOption(
      id: 'paf_iast',
      shortName: 'PAF-IAST',
      name: 'Pak-Austria Fachhochschule: Institute of Applied Sciences & Technology',
      city: 'Haripur',
    ),
    UniversityOption(
      id: 'comsats',
      shortName: 'COMSATS',
      name: 'COMSATS University Islamabad',
      city: 'Islamabad',
    ),
    UniversityOption(
      id: 'fast',
      shortName: 'FAST',
      name: 'FAST National University of Computer & Emerging Sciences',
      city: 'Islamabad',
    ),
  ];

  static final Map<String, UniversityOption> _byId = {
    for (final uni in all) uni.id: uni,
  };

  /// Returns the [UniversityOption] for [id], or `null` if unknown/unset.
  static UniversityOption? byId(String? id) => id == null ? null : _byId[id];
}
