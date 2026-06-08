class Service {
  final String id;
  final String providerId;
  final String providerName;
  final String title;
  final String category;
  final String description;
  final int price;
  final String? imageUrl;
  final String? location;

  Service({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    this.imageUrl,
    this.location,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['_id'],
      providerId:
          json['provider'] is Map ? json['provider']['_id'] : json['provider'],
      providerName:
          json['provider'] is Map ? json['provider']['name'] : 'Unknown',
      title: json['title'],
      category: json['category'],
      description: json['description'],
      price: json['price'],
      imageUrl: json['imageUrl'],
      location: json['location'],
    );
  }
}
