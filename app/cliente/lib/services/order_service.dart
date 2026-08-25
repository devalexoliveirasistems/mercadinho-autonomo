import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart_item.dart';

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
}
