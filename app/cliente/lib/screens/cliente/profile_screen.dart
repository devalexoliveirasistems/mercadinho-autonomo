import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _profileService = ProfileService();

  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _cepController = TextEditingController();
  final _ruaController = TextEditingController();
  final _numeroController = TextEditingController();
  final _complementoController = TextEditingController();
  final _bairroController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _estadoController = TextEditingController();

  bool _carregando = true;
  bool _salvando = false;

  String _email = '';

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

      _email = usuario.email ?? '';

      if (perfil != null) {
        _nomeController.text = perfil['nome'] as String? ?? '';
        _telefoneController.text = perfil['telefone'] as String? ?? '';
        _cepController.text = perfil['cep'] as String? ?? '';
        _ruaController.text = perfil['rua'] as String? ?? '';
        _numeroController.text = perfil['numero'] as String? ?? '';
        _complementoController.text = perfil['complemento'] as String? ?? '';
        _bairroController.text = perfil['bairro'] as String? ?? '';
        _cidadeController.text = perfil['cidade'] as String? ?? '';
        _estadoController.text = (perfil['estado'] as String? ?? '')
            .toUpperCase();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível carregar seus dados: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _salvando = true;
    });

    try {
      await _profileService.atualizarMeuPerfil(
        nome: _nomeController.text.trim(),
        telefone: _telefoneController.text.trim(),
        cep: _cepController.text.trim(),
        rua: _ruaController.text.trim(),
        numero: _numeroController.text.trim(),
        complemento: _complementoController.text.trim(),
        bairro: _bairroController.text.trim(),
        cidade: _cidadeController.text.trim(),
        estado: _estadoController.text.trim().toUpperCase(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dados salvos com sucesso!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível salvar seus dados: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _salvando = false;
        });
      }
    }
  }

  InputDecoration _decoracao(String label, IconData icone) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icone),
      border: const OutlineInputBorder(),
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    _cepController.dispose();
    _ruaController.dispose();
    _numeroController.dispose();
    _complementoController.dispose();
    _bairroController.dispose();
    _cidadeController.dispose();
    _estadoController.dispose();
    super.dispose();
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
      body: SafeArea(
        child: _carregando
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'Dados pessoais',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Mantenha seus dados atualizados.',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 24),

                    TextFormField(
                      controller: _nomeController,
                      textCapitalization: TextCapitalization.words,
                      decoration: _decoracao('Nome', Icons.person_outline),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Digite seu nome.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      initialValue: _email,
                      readOnly: true,
                      decoration: _decoracao('E-mail', Icons.email_outlined),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _telefoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _decoracao('Telefone', Icons.phone_outlined),
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Endereço',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _cepController,
                      keyboardType: TextInputType.number,
                      decoration: _decoracao('CEP', Icons.location_on_outlined),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _ruaController,
                      decoration: _decoracao('Rua', Icons.signpost_outlined),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _numeroController,
                      keyboardType: TextInputType.number,
                      decoration: _decoracao('Número', Icons.home_outlined),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _complementoController,
                      decoration: _decoracao(
                        'Complemento',
                        Icons.add_home_outlined,
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _bairroController,
                      decoration: _decoracao(
                        'Bairro',
                        Icons.location_city_outlined,
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _cidadeController,
                      decoration: _decoracao('Cidade', Icons.location_city),
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _estadoController,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 2,
                      decoration: _decoracao('Estado (UF)', Icons.map_outlined),
                    ),

                    const SizedBox(height: 8),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _salvando ? null : _salvar,
                        child: _salvando
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'SALVAR ALTERAÇÕES',
                                style: TextStyle(fontSize: 17),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
      ),
    );
  }
}
