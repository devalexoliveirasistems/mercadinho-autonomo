class Product {
  final String id;
  final String nome;
  final String? descricao;
  final double preco;
  final int estoque;
  final String? imagemUrl;
  final bool ativo;
  final String? categoria;

  const Product({
    required this.id,
    required this.nome,
    this.descricao,
    required this.preco,
    required this.estoque,
    this.imagemUrl,
    required this.ativo,
    this.categoria,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    final categoriaMap = map['categories'];

    return Product(
      id: map['id'] as String,
      nome: map['nome'] as String,
      descricao: map['descricao'] as String?,
      preco: (map['preco'] as num).toDouble(),
      estoque: map['estoque'] as int,
      imagemUrl: map['imagem_url'] as String?,
      ativo: map['ativo'] as bool,
      categoria: categoriaMap is Map ? categoriaMap['nome'] as String? : null,
    );
  }
}
