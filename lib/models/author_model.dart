class Author {
  final int authorId;
  final String name;

  Author({required this.authorId, required this.name});

  factory Author.fromJson(Map<String, dynamic> json) {
    return Author(authorId: json['authorId'], name: json['name']);
  }
}
