class Advert {
  const Advert({
    required this.branchId,
    required this.type,
    required this.slot,
    this.imageUrl,
  });

  final int branchId;
  final String type; // 'banner' or 'most_searched'
  final int slot;
  final String? imageUrl;

  factory Advert.fromJson(Map<String, dynamic> json, String baseUrl) {
    final image = json['image'] as String?;
    return Advert(
      branchId: json['branchId'] as int,
      type: json['type'] as String,
      slot: json['slot'] as int,
      imageUrl: image == null || image.isEmpty
          ? null
          : Uri.parse(baseUrl).resolve(image).toString(),
    );
  }
}
