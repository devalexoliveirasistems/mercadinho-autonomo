import '../models/cart_item.dart';
import '../models/product.dart';

class CartService {
  final List<CartItem> _itens = [];

  List<CartItem> get itens => List.unmodifiable(_itens);

  int get quantidadeTotal {
    return _itens.fold(0, (total, item) => total + item.quantidade);
  }

  double get total {
    return _itens.fold(0, (total, item) => total + item.subtotal);
  }

  void adicionarProduto(Product produto) {
    final indice = _itens.indexWhere((item) => item.produto.id == produto.id);

    if (indice == -1) {
      _itens.add(CartItem(produto: produto, quantidade: 1));
      return;
    }

    if (_itens[indice].quantidade < produto.estoque) {
      _itens[indice].quantidade++;
    }
  }

  void removerProduto(Product produto) {
    final indice = _itens.indexWhere((item) => item.produto.id == produto.id);

    if (indice == -1) {
      return;
    }

    if (_itens[indice].quantidade > 1) {
      _itens[indice].quantidade--;
    } else {
      _itens.removeAt(indice);
    }
  }

  void removerItem(Product produto) {
    _itens.removeWhere((item) => item.produto.id == produto.id);
  }

  void limpar() {
    _itens.clear();
  }
}
