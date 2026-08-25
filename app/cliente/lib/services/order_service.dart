import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/order_item.dart';

class OrderService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> criarPedido(List<CartItem> itens) async {
    if (itens.isEmpty) {
      throw Exception('O carrinho está vazio.');
    }

    final itensJson = itens.map((item) {
      return {'product_id': item.produto.id, 'quantidade': item.quantidade};
    }).toList();

    final resposta = await _supabase.rpc(
      'criar_pedido',
      params: {'p_itens': itensJson},
    );

    return resposta as String;
  }

  Future<List<Order>> listarMeusPedidos() async {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw Exception('Usuário não autenticado.');
    }

    final resposta = await _supabase
        .from('orders')
        .select()
        .eq('usuario_id', usuario.id)
        .order('created_at', ascending: false);

    return (resposta as List)
        .map((item) => Order.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<OrderItem>> listarItensDoPedido(String pedidoId) async {
    final resposta = await _supabase
        .from('order_items')
        .select('''
        id,
        order_id,
        product_id,
        quantidade,
        preco_unitario,
        subtotal,
        products (
          nome
        )
      ''')
        .eq('order_id', pedidoId)
        .order('created_at');

    return (resposta as List)
        .map(
          (item) => OrderItem.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }
}
