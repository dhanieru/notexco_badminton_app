class CourtModel {
  final String id;
  final String name;
  final String type;
  final int pricePerHour;
  final bool isPro;
  final String description;

  const CourtModel({
    required this.id,
    required this.name,
    required this.type,
    required this.pricePerHour,
    this.isPro = false,
    required this.description,
  });
}
