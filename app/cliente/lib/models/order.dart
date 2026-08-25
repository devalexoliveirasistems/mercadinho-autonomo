class Order {
  final String id;
  final String usuarioId;
  final String status;
  final double total;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.usuarioId,
    required this.status,
    required this.total,
    required this.createdAt,
  });

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as String,
      usuarioId: map['usuario_id'] as String,
      status: map['status'] as String,
      total: (map['total'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
