import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> carregarMeuPerfil() async {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw Exception('Usuário não autenticado.');
    }

    final resposta = await _supabase
        .from('profiles')
        .select(
          'nome, telefone, cep, rua, numero, complemento, bairro, cidade, estado, role',
        )
        .eq('id', usuario.id)
        .maybeSingle();

    return resposta;
  }

  Future<String?> carregarMeuRole() async {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw Exception('Usuário não autenticado.');
    }

    final resposta = await _supabase
        .from('profiles')
        .select('role')
        .eq('id', usuario.id)
        .maybeSingle();

    return resposta?['role'] as String?;
  }

  Future<void> atualizarMeuPerfil({
    required String nome,
    required String telefone,
    required String cep,
    required String rua,
    required String numero,
    required String complemento,
    required String bairro,
    required String cidade,
    required String estado,
  }) async {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw Exception('Usuário não autenticado.');
    }

    await _supabase
        .from('profiles')
        .update({
          'nome': nome,
          'telefone': telefone,
          'cep': cep,
          'rua': rua,
          'numero': numero,
          'complemento': complemento,
          'bairro': bairro,
          'cidade': cidade,
          'estado': estado,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', usuario.id);
  }
}
