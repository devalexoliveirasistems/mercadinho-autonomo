import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/product.dart';
import '../../services/cart_service.dart';
import '../../services/product_service.dart';

import 'cart_screen.dart';
import 'orders_screen.dart';
import 'profile_view_screen.dart';

class ClienteHomeScreen extends StatefulWidget {
  const ClienteHomeScreen({super.key});

  @override
  State<ClienteHomeScreen> createState() => _ClienteHomeScreenState();
}

class _ClienteHomeScreenState extends State<ClienteHomeScreen> {
  final ProductService _productService = ProductService();
  final CartService _cartService = CartService();
  final TextEditingController _buscaController = TextEditingController();

  late Future<List<Product>> _produtosFuture;
  Timer? _bannerTimer;

  String _categoriaSelecionada = 'Todas';
  String _busca = '';
  int _bannerIndex = 0;

  final List<Map<String, String>> _mensagensBanner = [
    {
      'icone': '🛍️',
      'titulo': 'Bem-vindo ao Mercado Autônomo',
      'subtitulo': 'Boas compras!',
    },
    {
      'icone': '✨',
      'titulo': 'Confira nossas novidades',
      'subtitulo': 'Produtos esperando por você.',
    },
    {
      'icone': '🛒',
      'titulo': 'Compra rápida e simples',
      'subtitulo': 'Escolha, adicione e pronto.',
    },
  ];

  @override
  void initState() {
    super.initState();

    _produtosFuture = _productService.listarProdutos();

    _buscaController.addListener(() {
      setState(() {
        _busca = _buscaController.text.trim().toLowerCase();
      });
    });

    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _bannerIndex = (_bannerIndex + 1) % _mensagensBanner.length;
      });
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _atualizarProdutos() async {
    setState(() {
      _produtosFuture = _productService.listarProdutos();
    });

    await _produtosFuture;
  }

  List<Product> _filtrarProdutos(List<Product> produtos) {
    return produtos.where((produto) {
      final correspondeCategoria =
          _categoriaSelecionada == 'Todas' ||
          produto.categoria == _categoriaSelecionada;

      final correspondeBusca =
          _busca.isEmpty ||
          produto.nome.toLowerCase().contains(_busca) ||
          (produto.descricao?.toLowerCase().contains(_busca) ?? false);

      return correspondeCategoria && correspondeBusca;
    }).toList();
  }

  List<String> _obterCategorias(List<Product> produtos) {
    final categorias = produtos
        .map((produto) => produto.categoria)
        .whereType<String>()
        .where((categoria) => categoria.trim().isNotEmpty)
        .toSet()
        .toList();

    categorias.sort();

    return ['Todas', ...categorias];
  }

  Future<void> _confirmarSaida() async {
    final navigator = Navigator.of(context);

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sair da conta?'),
          content: const Text(
            'Você precisará entrar novamente para acessar o Mercado Autônomo.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('CANCELAR'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('SAIR'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) {
      return;
    }

    await Supabase.instance.client.auth.signOut();

    if (!mounted) {
      return;
    }

    navigator.pushNamedAndRemoveUntil('/', (route) => false);
  }

  void _abrirCarrinho() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(cartService: _cartService),
      ),
    );
  }

  void _abrirConta() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                leading: CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(
                  'Minha conta',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Meus pedidos'),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OrdersScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Dados pessoais'),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileViewScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sair'),
                onTap: _confirmarSaida,
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _adicionarProduto(Product produto) {
    _cartService.adicionarProduto(produto);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${produto.nome} adicionado ao carrinho.'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }

        _confirmarSaida();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Mercado Autônomo',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              onPressed: _abrirConta,
              icon: const Icon(Icons.person_outline),
              tooltip: 'Minha conta',
            ),
          ],
        ),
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
            final categorias = _obterCategorias(produtos);
            final produtosFiltrados = _filtrarProdutos(produtos);

            return RefreshIndicator(
              onRefresh: _atualizarProdutos,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // BANNER ANIMADO + ATUALIZAR + CARRINHO
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                      child: Container(
                        height: 78,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.green.withValues(alpha: 0.08),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 500),
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0.08, 0),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Row(
                                  key: ValueKey(_bannerIndex),
                                  children: [
                                    Text(
                                      _mensagensBanner[_bannerIndex]['icone']!,
                                      style: const TextStyle(fontSize: 25),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _mensagensBanner[_bannerIndex]['titulo']!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _mensagensBanner[_bannerIndex]['subtitulo']!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 4),

                            SizedBox(
                              width: 40,
                              height: 40,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                onPressed: _atualizarProdutos,
                                icon: const Icon(Icons.refresh, size: 22),
                                tooltip: 'Atualizar produtos',
                              ),
                            ),

                            SizedBox(
                              width: 40,
                              height: 40,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                onPressed: _abrirCarrinho,
                                icon: const Icon(
                                  Icons.shopping_cart_outlined,
                                  size: 22,
                                ),
                                tooltip: 'Carrinho',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // BUSCA
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                      child: TextField(
                        controller: _buscaController,
                        decoration: InputDecoration(
                          hintText: 'Buscar produto...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _busca.isNotEmpty
                              ? IconButton(
                                  onPressed: _buscaController.clear,
                                  icon: const Icon(Icons.clear),
                                )
                              : null,
                          filled: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // CATEGORIAS
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 46,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: categorias.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final categoria = categorias[index];

                          final selecionada =
                              categoria == _categoriaSelecionada;

                          return ChoiceChip(
                            label: Text(categoria),
                            selected: selecionada,
                            onSelected: (_) {
                              setState(() {
                                _categoriaSelecionada = categoria;
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // PRODUTOS
                  if (produtosFiltrados.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Nenhum produto encontrado.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final produto = produtosFiltrados[index];

                          return _ProdutoCard(
                            produto: produto,
                            onAdicionar: () {
                              _adicionarProduto(produto);
                            },
                          );
                        }, childCount: produtosFiltrados.length),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.55,
                            ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProdutoCard extends StatelessWidget {
  final Product produto;
  final VoidCallback onAdicionar;

  const _ProdutoCard({required this.produto, required this.onAdicionar});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 130,
            child: Container(
              color: Colors.transparent,
              alignment: Alignment.center,
              child:
                  produto.imagemUrl != null &&
                      produto.imagemUrl!.trim().isNotEmpty
                  ? Image.network(
                      produto.imagemUrl!,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (_, _, _) {
                        return const Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: Colors.green,
                        );
                      },
                    )
                  : const Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: Colors.green,
                    ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produto.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (produto.categoria != null &&
                    produto.categoria!.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    produto.categoria!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
                const SizedBox(height: 7),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'R\$ ${produto.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            produto.estoque > 0
                                ? 'Estoque: ${produto.estoque}'
                                : 'Sem estoque',
                            style: TextStyle(
                              fontSize: 11,
                              color: produto.estoque > 0
                                  ? Colors.grey.shade700
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: produto.estoque > 0 ? onAdicionar : null,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: const CircleBorder(),
                        ),
                        child: const Icon(Icons.add, size: 22),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
