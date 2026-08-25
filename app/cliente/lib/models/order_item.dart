class OrderItem {
  final String id;
  final String orderId;
  final String productId;
  final String nomeProduto;
  final int quantidade;
  final double precoUnitario;
  final double subtotal;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.nomeProduto,
    required this.quantidade,
    required this.precoUnitario,
    required this.subtotal,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    final produto = map['products'];

    return OrderItem(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      productId: map['product_id'] as String,
      nomeProduto: produto is Map
          ? produto['nome'] as String? ?? 'Produto'
          : 'Produto',
      quantidade: map['quantidade'] as int,
      precoUnitario: (map['preco_unitario'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
    );
  }
}
