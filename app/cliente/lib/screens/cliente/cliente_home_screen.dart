import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../services/product_service.dart';

class ClienteHomeScreen extends StatefulWidget {
  const ClienteHomeScreen({super.key});

  @override
  State<ClienteHomeScreen> createState() => _ClienteHomeScreenState();
}

class _ClienteHomeScreenState extends State<ClienteHomeScreen> {
  final ProductService _productService = ProductService();

  late Future<List<Product>> _produtosFuture;

  @override
  void initState() {
    super.initState();
    _produtosFuture = _productService.listarProdutos();
  }

  Future<void> _atualizarProdutos() async {
    setState(() {
      _produtosFuture = _productService.listarProdutos();
    });

    await _produtosFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mercadinho Autônomo')),
      body: FutureBuilder<List<Product>>(
        future: _produtosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 56),
                    const SizedBox(height: 16),
                    const Text(
                      'Não foi possível carregar os produtos.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _atualizarProdutos,
                      child: const Text('TENTAR NOVAMENTE'),
                    ),
                  ],
                ),
              ),
            );
          }

          final produtos = snapshot.data ?? [];

          if (produtos.isEmpty) {
            return RefreshIndicator(
              onRefresh: _atualizarProdutos,
              child: ListView(
                children: const [
                  SizedBox(height: 180),
                  Center(child: Text('Nenhum produto disponível.')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _atualizarProdutos,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: produtos.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final produto = produtos[index];

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.green.withValues(alpha: 0.1),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 32,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                produto.nome,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (produto.categoria != null &&
                                  produto.categoria!.trim().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  produto.categoria!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                              if (produto.descricao != null &&
                                  produto.descricao!.trim().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  produto.descricao!,
                                  style: TextStyle(color: Colors.grey.shade700),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                'R\$ ${produto.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('Estoque: ${produto.estoque}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
