class Item {
  final String aid;
  final String name;
  final String title;
  final List<String> content;
  final bool isActive;
  final String imageUrl; 

  Item({
    required this.aid,
    required this.name,
    required this.title,
    required this.content,
    required this.isActive,
    this.imageUrl = '',
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      aid: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content'] != null
        ? List<String>.from(json['content'].map((e) => e.toString()))
        : <String>[],
      isActive: json['isActive'] == true,
      imageUrl: json['imageUrl']?.toString() ?? json['image']?.toString() ?? '',
   );
  }
}