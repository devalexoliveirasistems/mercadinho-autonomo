import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/remembered_login_service.dart';
import '../cliente/cliente_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  final RememberedLoginService _rememberedLoginService =
      RememberedLoginService();

  bool _mostrarSenha = false;
  bool _lembrarConta = false;
  bool _carregandoEmail = true;
  bool _entrando = false;

  @override
  void initState() {
    super.initState();
    _carregarEmailLembrado();
  }

  Future<void> _carregarEmailLembrado() async {
    try {
      final email = await _rememberedLoginService.carregarEmail();

      if (!mounted) {
        return;
      }

      if (email != null && email.trim().isNotEmpty) {
        _emailController.text = email;
        _lembrarConta = true;
      }
    } finally {
      if (mounted) {
        setState(() {
          _carregandoEmail = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_entrando) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _entrando = true;
    });

    try {
      final email = _emailController.text.trim();

      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: _senhaController.text,
      );

      if (_lembrarConta) {
        await _rememberedLoginService.salvarEmail(email);
      } else {
        await _rememberedLoginService.limparEmail();
      }

      if (!mounted) {
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ClienteHomeScreen()),
      );
    } on AuthException catch (e) {
      if (!mounted) {
        return;
      }

      String mensagem = 'Não foi possível entrar.';

      final erro = e.message.toLowerCase();

      if (erro.contains('invalid login credentials')) {
        mensagem = 'E-mail ou senha incorretos.';
      } else if (erro.contains('email not confirmed')) {
        mensagem = 'Este e-mail ainda não foi confirmado.';
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagem)));
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ocorreu um erro ao entrar. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _entrando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrar')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),

                const Icon(Icons.person_outline, size: 80, color: Colors.green),

                const SizedBox(height: 24),

                const Text(
                  'Bem-vindo de volta!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Entre para acessar o Mercado Autônomo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 40),

                if (_carregandoEmail)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: LinearProgressIndicator(),
                  ),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Digite seu e-mail.';
                    }

                    if (!value.contains('@')) {
                      return 'Digite um e-mail válido.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _senhaController,
                  obscureText: !_mostrarSenha,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) {
                    _entrar();
                  },
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _mostrarSenha = !_mostrarSenha;
                        });
                      },
                      icon: Icon(
                        _mostrarSenha ? Icons.visibility_off : Icons.visibility,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Digite sua senha.';
                    }

                    if (value.length < 6) {
                      return 'A senha deve ter pelo menos 6 caracteres.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 8),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _lembrarConta,
                  onChanged: _entrando
                      ? null
                      : (value) {
                          setState(() {
                            _lembrarConta = value ?? false;
                          });
                        },
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Lembrar desta conta'),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _entrando ? null : _entrar,
                    child: _entrando
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('ENTRAR', style: TextStyle(fontSize: 17)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
