class Landmark {
  final String id;
  final String title;
  final double lat;
  final double lon;
  final String imageUrl;
  final double score;
  final int visitCount;
  final double avgDistance;

  Landmark({
    required this.id,
    required this.title,
    required this.lat,
    required this.lon,
    required this.imageUrl,
    this.score = 0.0,
    this.visitCount = 0,
    this.avgDistance = 0.0,
  });

  factory Landmark.fromJson(Map<String, dynamic> json) {
    String imageUrl = json['image'] as String? ?? '';
    
    if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
      imageUrl = 'https://labs.anontech.info/cse489/exm3/$imageUrl';
    }
    
    return Landmark(
      id: (json['id'] ?? '').toString(),
      title: json['title'] as String? ?? 'Unknown',
      lat: (json['lat'] is String 
          ? double.tryParse(json['lat'] as String) ?? 0.0
          : (json['lat'] as num? ?? 0).toDouble()),
      lon: (json['lon'] is String 
          ? double.tryParse(json['lon'] as String) ?? 0.0
          : (json['lon'] as num? ?? 0).toDouble()),
      imageUrl: imageUrl,
      score: (json['score'] is String 
          ? double.tryParse(json['score'] as String) ?? 0.0
          : (json['score'] as num? ?? 0).toDouble()),
      visitCount: (json['visit_count'] is String 
          ? int.tryParse(json['visit_count'] as String) ?? 0
          : (json['visit_count'] as num? ?? 0).toInt()),
      avgDistance: (json['avg_distance'] is String 
          ? double.tryParse(json['avg_distance'] as String) ?? 0.0
          : (json['avg_distance'] as num? ?? 0).toDouble()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'lat': lat,
      'lon': lon,
      'image': imageUrl,
      'score': score,
      'visit_count': visitCount,
      'avg_distance': avgDistance,
    };
  }
}
