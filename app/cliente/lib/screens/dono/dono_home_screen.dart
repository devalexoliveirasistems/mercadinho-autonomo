import 'package:flutter/material.dart';

import 'produtos_dono_screen.dart';

class DonoHomeScreen extends StatefulWidget {
  const DonoHomeScreen({super.key});

  @override
  State<DonoHomeScreen> createState() => _DonoHomeScreenState();
}

class _DonoHomeScreenState extends State<DonoHomeScreen> {
  int _indiceAtual = 0;

  final List<Widget> _telas = const [
    Center(
      child: Text(
        'Dashboard do Dono',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    ),
    ProdutosDonoScreen(),
    Center(
      child: Text(
        'Estoque',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    ),
    Center(
      child: Text(
        'Vendas',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    ),
    Center(
      child: Text(
        'Configurações',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Painel do Dono'), centerTitle: true),
      body: _telas[_indiceAtual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceAtual,
        onDestinationSelected: (indice) {
          setState(() {
            _indiceAtual = indice;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Produtos',
          ),
          NavigationDestination(
            icon: Icon(Icons.warehouse_outlined),
            selectedIcon: Icon(Icons.warehouse),
            label: 'Estoque',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Vendas',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Config.',
          ),
        ],
      ),
    );
  }
}
