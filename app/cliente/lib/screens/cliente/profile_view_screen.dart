import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/profile_service.dart';
import 'profile_screen.dart';

class ProfileViewScreen extends StatefulWidget {
  const ProfileViewScreen({super.key});

  @override
  State<ProfileViewScreen> createState() => _ProfileViewScreenState();
}

class _ProfileViewScreenState extends State<ProfileViewScreen> {
  final ProfileService _profileService = ProfileService();

  Map<String, dynamic>? _perfil;
  String _email = '';
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarPerfil();
  }

  Future<void> _carregarPerfil() async {
    try {
      final usuario = Supabase.instance.client.auth.currentUser;

      if (usuario == null) {
        throw Exception('Usuário não autenticado.');
      }

      final perfil = await _profileService.carregarMeuPerfil();

      if (!mounted) return;

      setState(() {
        _email = usuario.email ?? '';
        _perfil = perfil;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _carregando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível carregar seus dados: $e')),
      );
    }
  }

  String _valor(String campo) {
    final valor = _perfil?[campo];

    if (valor == null || valor.toString().trim().isEmpty) {
      return 'Não informado';
    }

    return valor.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dados pessoais',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const CircleAvatar(
                  radius: 42,
                  child: Icon(Icons.person_outline, size: 42),
                ),

                const SizedBox(height: 16),

                Center(
                  child: Text(
                    _valor('nome'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                _InfoCard(
                  titulo: 'Informações pessoais',
                  itens: [
                    _InfoItem(
                      icone: Icons.email_outlined,
                      titulo: 'E-mail',
                      valor: _email.isEmpty ? 'Não informado' : _email,
                    ),
                    _InfoItem(
                      icone: Icons.phone_outlined,
                      titulo: 'Telefone',
                      valor: _valor('telefone'),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                _InfoCard(
                  titulo: 'Endereço',
                  itens: [
                    _InfoItem(
                      icone: Icons.location_on_outlined,
                      titulo: 'CEP',
                      valor: _valor('cep'),
                    ),
                    _InfoItem(
                      icone: Icons.signpost_outlined,
                      titulo: 'Rua',
                      valor: _valor('rua'),
                    ),
                    _InfoItem(
                      icone: Icons.home_outlined,
                      titulo: 'Número',
                      valor: _valor('numero'),
                    ),
                    _InfoItem(
                      icone: Icons.add_home_outlined,
                      titulo: 'Complemento',
                      valor: _valor('complemento'),
                    ),
                    _InfoItem(
                      icone: Icons.location_city_outlined,
                      titulo: 'Bairro',
                      valor: _valor('bairro'),
                    ),
                    _InfoItem(
                      icone: Icons.location_city,
                      titulo: 'Cidade',
                      valor: _valor('cidade'),
                    ),
                    _InfoItem(
                      icone: Icons.map_outlined,
                      titulo: 'Estado',
                      valor: _valor('estado'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );

                      if (!mounted) return;

                      setState(() {
                        _carregando = true;
                      });

                      await _carregarPerfil();
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text(
                      'EDITAR DADOS',
                      style: TextStyle(fontSize: 17),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String titulo;
  final List<_InfoItem> itens;

  const _InfoCard({required this.titulo, required this.itens});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...itens.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(item.icone, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.titulo,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.valor,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem {
  final IconData icone;
  final String titulo;
  final String valor;

  const _InfoItem({
    required this.icone,
    required this.titulo,
    required this.valor,
  });
}
