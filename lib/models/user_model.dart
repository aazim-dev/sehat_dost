class UserModel {
  final int? id;
  final String name;
  final String phone;
  final String password;
  final String? village;
  final int? age;

  UserModel({
    this.id,
    required this.name,
    required this.phone,
    required this.password,
    this.village,
    this.age,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'phone': phone,
    'password': password,
    'village': village,
    'age': age,
  };
}