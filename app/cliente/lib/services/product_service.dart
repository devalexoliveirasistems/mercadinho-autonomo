import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';

class ProductService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Product>> listarProdutos() async {
    final resposta = await _supabase
        .from('products')
        .select('''
          id,
          nome,
          descricao,
          preco,
          estoque,
          imagem_url,
          ativo,
          categories (
            nome
          )
        ''')
        .eq('ativo', true)
        .order('nome');

    return (resposta as List)
        .map((item) => Product.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
