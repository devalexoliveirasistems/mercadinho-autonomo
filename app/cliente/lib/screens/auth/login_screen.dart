import 'package:flutter/material.dart';
import 'package:passkeys/authenticator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/remembered_login_service.dart';
import '../../services/profile_service.dart';

import '../cliente/cliente_home_screen.dart';
import '../dono/dono_home_screen.dart';

import 'forgot_password_screen.dart';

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

  final PasskeyAuthenticator _passkeyAuthenticator = PasskeyAuthenticator();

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

  Future<void> _abrirTelaPrincipal() async {
    final profileService = ProfileService();

    try {
      final role = await profileService.carregarMeuRole();

      if (!mounted) {
        return;
      }

      if (role == 'dono') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DonoHomeScreen()),
        );
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ClienteHomeScreen()),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível carregar o perfil da conta.'),
        ),
      );
    }
  }

  // ============================================================
  // LOGIN NORMAL
  //
  // Somente e-mail + senha.
  // Nunca chama registerPasskey().
  // Nunca chama signInWithPasskey().
  // ============================================================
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

      await _abrirTelaPrincipal();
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

  // ============================================================
  // LOGIN COM PIN / BIOMETRIA
  //
  // Este é o ÚNICO lugar onde signInWithPasskey()
  // é chamado.
  //
  // Se a credencial não existir ou não puder ser usada,
  // oferecemos o cadastro.
  // ============================================================
  Future<void> _entrarComPasskey() async {
    if (_entrando) {
      return;
    }

    setState(() {
      _entrando = true;
    });

    try {
      final resposta = await Supabase.instance.client.auth.signInWithPasskey(
        _passkeyAuthenticator,
      );

      if (resposta.session == null) {
        throw const AuthException('Não foi possível iniciar a sessão.');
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

      final erro = e.message.toLowerCase();

      // Uma credencial inexistente ou inválida neste contexto
      // significa que precisamos oferecer o cadastro.
      final precisaCadastrarPasskey =
          erro.contains('webauthn_credential_not_found') ||
          erro.contains('credential not found') ||
          erro.contains('no credentials') ||
          erro.contains('credential verification failed');

      if (precisaCadastrarPasskey) {
        await _oferecerCadastroPasskey();
        return;
      }

      String mensagem = 'Não foi possível entrar com PIN ou biometria.';

      if (erro.contains('email_not_confirmed') ||
          erro.contains('email not confirmed')) {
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
          content: Text(
            'Não foi possível usar o PIN ou a biometria deste aparelho.',
          ),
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

  // ============================================================
  // OFERECER CADASTRO DA PASSKEY
  //
  // Só acontece quando o usuário clicou explicitamente
  // no botão de PIN/biometria e a credencial não foi encontrada.
  // ============================================================
  Future<void> _oferecerCadastroPasskey() async {
    if (!mounted) {
      return;
    }

    final cadastrar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cadastrar biometria?'),
          content: const Text(
            'Não encontramos uma credencial de PIN ou biometria '
            'para esta conta neste aparelho.\n\n'
            'Deseja cadastrar agora?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('AGORA NÃO'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('CADASTRAR'),
            ),
          ],
        );
      },
    );

    if (cadastrar != true || !mounted) {
      return;
    }

    await _cadastrarPasskeyComSenha();
  }

  // ============================================================
  // CADASTRO DA PASSKEY
  //
  // O usuário precisa confirmar a senha da conta antes
  // de registrar uma nova Passkey.
  // ============================================================
  Future<void> _cadastrarPasskeyComSenha() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Digite seu e-mail antes de cadastrar a biometria.'),
        ),
      );

      return;
    }

    final senha = await _pedirSenhaParaCadastrarPasskey();

    if (senha == null || senha.isEmpty) {
      return;
    }

    try {
      if (mounted) {
        setState(() {
          _entrando = true;
        });
      }

      // Primeiro autentica a conta com senha.
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: senha,
      );

      // Só depois registra a Passkey.
      await Supabase.instance.client.auth.registerPasskey(
        _passkeyAuthenticator,
        friendlyName: 'Mercado Autônomo',
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN ou biometria cadastrados com sucesso!'),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ClienteHomeScreen()),
      );
    } on AuthException catch (e) {
      if (!mounted) {
        return;
      }

      final erro = e.message.toLowerCase();

      // Se a credential já existe, não tentamos criar outra.
      if (erro.contains('webauthn_credential_exists') ||
          erro.contains('credential already exists')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Esta biometria já está cadastrada para esta conta.'),
          ),
        );

        return;
      }

      if (erro.contains('invalid login credentials')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A senha informada está incorreta.')),
        );

        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível cadastrar o PIN ou a biometria.'),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível cadastrar o PIN ou a biometria.'),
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

  Future<String?> _pedirSenhaParaCadastrarPasskey() async {
    final controller = TextEditingController();

    final senha = await showDialog<String>(
      context: context,
      builder: (context) {
        bool mostrarSenha = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Confirmar senha'),
              content: TextField(
                controller: controller,
                obscureText: !mostrarSenha,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Senha',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setDialogState(() {
                        mostrarSenha = !mostrarSenha;
                      });
                    },
                    icon: Icon(
                      mostrarSenha ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('CANCELAR'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(controller.text);
                  },
                  child: const Text('CONTINUAR'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();

    return senha;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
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
                  'Bem-vindo!',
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

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: _entrando ? null : _entrarComPasskey,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('ENTRAR COM PIN OU BIOMETRIA'),
                ),

                const SizedBox(height: 8),

                TextButton(
                  onPressed: _entrando
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ForgotPasswordScreen(),
                            ),
                          );
                        },
                  child: const Text('ESQUECI MINHA SENHA'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
