import 'package:equatable/equatable.dart';

/// Curated university entry from [UniversityCatalog].
class UniversityOption extends Equatable {
  final String id;
  final String shortName;
  final String name;
  final String city;

  const UniversityOption({
    required this.id,
    required this.shortName,
    required this.name,
    required this.city,
  });

  @override
  List<Object?> get props => [id, shortName, name, city];
}
