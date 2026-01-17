class Contact {
  final int? id;
  final int? userId;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String? photoPath;
  final String? whatsapp;

  Contact({
    this.id,
    this.userId,
    required this.name,
    required this.phone,
    this.email = '',
    this.address = '',
    this.photoPath,
    this.whatsapp,
  });

  // Convertir Contact -> Map pour SQLite (local)
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'userId': userId,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'photoPath': photoPath,
      'whatsapp': whatsapp,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  // Créer Contact depuis Map SQLite (local)
  factory Contact.fromMap(Map<String, dynamic> map) => Contact(
        id: map['id'] as int?,
        userId: map['userId'] as int?,
        name: map['name'] ?? '',
        phone: map['phone'] ?? '',
        email: map['email'] ?? '',
        address: map['address'] ?? '',
        photoPath: map['photoPath'] as String?,
        whatsapp: map['whatsapp'] as String?,
      );

  // Convertir Contact -> JSON pour l'API
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'photoPath': photoPath,
      'whatsapp': whatsapp,
    };
  }

  // Créer Contact depuis JSON de l'API
  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
        id: json['id'] as int?,
        userId: json['userId'] as int?,
        name: json['name'] ?? '',
        phone: json['phone'] ?? '',
        email: json['email'] ?? '',
        address: json['address'] ?? '',
        photoPath: json['photoPath'] as String?,
        whatsapp: json['whatsapp'] as String?,
      );
}