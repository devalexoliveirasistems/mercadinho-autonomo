import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProdutosDonoScreen extends StatefulWidget {
  const ProdutosDonoScreen({super.key});

  @override
  State<ProdutosDonoScreen> createState() => _ProdutosDonoScreenState();
}

class _ProdutosDonoScreenState extends State<ProdutosDonoScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _carregando = true;
  String? _erro;
  List<Map<String, dynamic>> _produtos = [];
  List<Map<String, dynamic>> _categorias = [];

  @override
  void initState() {
    super.initState();
    _carregarProdutos();
  }

  Future<void> _carregarProdutos() async {
    try {
      setState(() {
        _carregando = true;
        _erro = null;
      });

      final categoriasResposta = await _supabase
          .from('categories')
          .select('id, nome, descricao, ativo')
          .eq('ativo', true)
          .order('ordem');

      _categorias = List<Map<String, dynamic>>.from(categoriasResposta);
      debugPrint(
        'CATEGORIAS: ${_categorias.map((c) => c['nome']).join(' | ')}',
      );

      final resposta = await _supabase
          .from('products')
          .select(
            'id, nome, descricao, preco, estoque, imagem_url, ativo, category_id',
          )
          .order('nome');

      if (!mounted) {
        return;
      }

      setState(() {
        _produtos = List<Map<String, dynamic>>.from(resposta);
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _carregando = false;
        _erro = 'Não foi possível carregar os produtos.';
      });
    }
  }

  Future<void> _abrirCadastroProduto() async {
    final nomeController = TextEditingController();
    final descricaoController = TextEditingController();
    final precoController = TextEditingController();
    final estoqueController = TextEditingController();
    String? categoriaSelecionada;

    try {
      final salvar = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Novo produto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nomeController,
                    decoration: const InputDecoration(labelText: 'Nome'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descricaoController,
                    decoration: const InputDecoration(labelText: 'Descrição'),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: categoriaSelecionada,
                    decoration: const InputDecoration(
                      labelText: 'Categoria',
                      border: OutlineInputBorder(),
                    ),
                    items: _categorias.map((categoria) {
                      return DropdownMenuItem<String>(
                        value: categoria['id'].toString(),
                        child: Text(
                          categoria['nome']?.toString() ?? 'Sem nome',
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      categoriaSelecionada = value;
                    },
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(height: 12),
                  TextField(
                    controller: precoController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Preço'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: estoqueController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Estoque'),
                  ),
                ],
              ),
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
                child: const Text('SALVAR'),
              ),
            ],
          );
        },
      );

      if (salvar != true || !mounted) {
        return;
      }

      final nome = nomeController.text.trim();
      final descricao = descricaoController.text.trim();
      final precoTexto = precoController.text.trim().replaceAll(',', '.');
      final estoqueTexto = estoqueController.text.trim();

      if (nome.isEmpty || precoTexto.isEmpty || estoqueTexto.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preencha nome, preço e estoque.')),
        );
        return;
      }

      final preco = double.tryParse(precoTexto);
      final estoque = int.tryParse(estoqueTexto);

      if (preco == null || estoque == null || preco < 0 || estoque < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preço ou estoque inválido.')),
        );
        return;
      }

      await _supabase.from('products').insert({
        'nome': nome,
        'descricao': descricao.isEmpty ? null : descricao,
        'preco': preco,
        'estoque': estoque,
        'ativo': true,
        'category_id': categoriaSelecionada,
      });

      await _carregarProdutos();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produto cadastrado com sucesso.')),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível cadastrar o produto: $e')),
      );
    } finally {
      nomeController.dispose();
      descricaoController.dispose();
      precoController.dispose();
      estoqueController.dispose();
    }
  }

  Future<void> _editarProduto(Map<String, dynamic> produto) async {
    final nomeController = TextEditingController(
      text: produto['nome']?.toString() ?? '',
    );

    final descricaoController = TextEditingController(
      text: produto['descricao']?.toString() ?? '',
    );

    final precoController = TextEditingController(
      text: produto['preco']?.toString() ?? '',
    );

    final estoqueController = TextEditingController(
      text: produto['estoque']?.toString() ?? '',
    );

    try {
      final salvar = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Editar produto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nomeController,
                    decoration: const InputDecoration(labelText: 'Nome'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descricaoController,
                    decoration: const InputDecoration(labelText: 'Descrição'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: precoController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Preço'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: estoqueController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Estoque'),
                  ),
                ],
              ),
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
                child: const Text('SALVAR'),
              ),
            ],
          );
        },
      );

      if (salvar != true || !mounted) {
        return;
      }

      final id = produto['id'];

      final nome = nomeController.text.trim();
      final descricao = descricaoController.text.trim();
      final precoTexto = precoController.text.trim().replaceAll(',', '.');
      final estoqueTexto = estoqueController.text.trim();

      if (nome.isEmpty || precoTexto.isEmpty || estoqueTexto.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preencha nome, preço e estoque.')),
        );

        return;
      }

      final preco = double.tryParse(precoTexto);
      final estoque = int.tryParse(estoqueTexto);

      if (preco == null || estoque == null || preco < 0 || estoque < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preço ou estoque inválido.')),
        );

        return;
      }

      await _supabase
          .from('products')
          .update({
            'nome': nome,
            'descricao': descricao.isEmpty ? null : descricao,
            'preco': preco,
            'estoque': estoque,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);

      await _carregarProdutos();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produto atualizado com sucesso.')),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível atualizar o produto: $e')),
      );
    } finally {
      nomeController.dispose();
      descricaoController.dispose();
      precoController.dispose();
      estoqueController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produtos')),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirCadastroProduto,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(_erro!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _carregarProdutos,
                child: const Text('TENTAR NOVAMENTE'),
              ),
            ],
          ),
        ),
      );
    }

    if (_produtos.isEmpty) {
      return RefreshIndicator(
        onRefresh: _carregarProdutos,
        child: ListView(
          children: const [
            SizedBox(height: 180),
            Center(child: Text('Nenhum produto cadastrado.')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarProdutos,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _produtos.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final produto = _produtos[index];

          final nome = produto['nome']?.toString() ?? 'Sem nome';
          final descricao = produto['descricao']?.toString() ?? '';
          final preco = produto['preco']?.toString() ?? '0';
          final estoque = produto['estoque']?.toString() ?? '0';

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                child: const Icon(Icons.inventory_2_outlined),
              ),
              title: Text(
                nome,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (descricao.isNotEmpty) Text(descricao),
                    const SizedBox(height: 4),
                    Text(
                      'Preço: R\$ ${double.tryParse(preco)?.toStringAsFixed(2) ?? '0.00'}',
                    ),
                    Text('Estoque: $estoque'),
                  ],
                ),
              ),

              trailing: Material(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Editar produto',
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  onPressed: () {
                    _editarProduto(produto);
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
