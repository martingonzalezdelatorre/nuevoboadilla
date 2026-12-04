import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_sync_remote.dart';
import 'sync_remote.dart';

/// Configuración de la nube, por `--dart-define`:
///
///     flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///                 --dart-define=SUPABASE_ANON_KEY=eyJ...
///
/// La anon key es pública (la protege RLS en el servidor). La `service_role`
/// NO debe usarse nunca en la app. Sin estas variables la app funciona como
/// siempre, solo en local.
class CloudConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}

/// Club al que pertenece el usuario y su papel (`admin` o `coach`).
class ClubMembership {
  const ClubMembership({
    required this.clubId,
    required this.name,
    required this.role,
  });
  final String clubId;
  final String name;
  final String role;
  bool get isAdmin => role == 'admin';
}

/// Cuenta y club en la nube. Es una interfaz para poder sustituirla en tests.
abstract class CloudAuth {
  /// `false` = sin nube (sin variables de configuración): modo solo local.
  bool get configured;

  /// Id del usuario con sesión, o `null`. Emite en cada cambio de sesión.
  Stream<String?> watchUserId();
  String? get userId;
  String? get userEmail;

  Future<void> signIn(String email, String password);

  /// Devuelve `true` si hay que confirmar el correo antes de entrar.
  Future<bool> signUp(String email, String password);
  Future<void> signOut();

  Future<List<ClubMembership>> memberships();
  Future<String> createClub(String name);

  /// Acceso a los datos de la nube para el motor de sincronización.
  SyncRemote get remote;
}

/// Sin nube: la app no pide login ni sincroniza.
class NoCloud implements CloudAuth {
  const NoCloud();
  @override
  bool get configured => false;
  @override
  Stream<String?> watchUserId() => Stream.value(null);
  @override
  String? get userId => null;
  @override
  String? get userEmail => null;
  @override
  Never signIn(String email, String password) => throw UnsupportedError('Sin nube');
  @override
  Never signUp(String email, String password) => throw UnsupportedError('Sin nube');
  @override
  Future<void> signOut() async {}
  @override
  Never memberships() => throw UnsupportedError('Sin nube');
  @override
  Never createClub(String name) => throw UnsupportedError('Sin nube');
  @override
  Never get remote => throw UnsupportedError('Sin nube');
}

class SupabaseCloud implements CloudAuth {
  SupabaseCloud(this._client);
  final SupabaseClient _client;

  @override
  bool get configured => true;

  @override
  Stream<String?> watchUserId() async* {
    yield _client.auth.currentUser?.id;
    yield* _client.auth.onAuthStateChange.map((s) => s.session?.user.id);
  }

  @override
  String? get userId => _client.auth.currentUser?.id;
  @override
  String? get userEmail => _client.auth.currentUser?.email;

  @override
  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<bool> signUp(String email, String password) async {
    final r = await _client.auth.signUp(email: email, password: password);
    return r.session == null;
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<List<ClubMembership>> memberships() async {
    final uid = userId;
    if (uid == null) return const [];
    final rows = await _client
        .from('club_members')
        .select('club_id, role, clubs(name)')
        .eq('user_id', uid)
        .eq('active', true);
    return [
      for (final r in rows)
        ClubMembership(
          clubId: r['club_id'] as String,
          name: ((r['clubs'] as Map?)?['name'] as String?) ?? 'Club',
          role: r['role'] as String,
        ),
    ];
  }

  @override
  Future<String> createClub(String name) async {
    final id = await _client.rpc('create_club', params: {'p_name': name});
    return id as String;
  }

  @override
  SyncRemote get remote => SupabaseSyncRemote(_client);
}

/// Inicializa Supabase si hay configuración. Se llama desde `main`.
Future<void> initCloud() async {
  if (!CloudConfig.isConfigured) return;
  await Supabase.initialize(
    url: CloudConfig.url,
    publishableKey: CloudConfig.anonKey,
  );
}

/// Nube de la app. En los tests se sustituye por una falsa.
final cloudProvider = Provider<CloudAuth>(
  (ref) => CloudConfig.isConfigured
      ? SupabaseCloud(Supabase.instance.client)
      : const NoCloud(),
);

/// Usuario con sesión (`null` = sin sesión).
final cloudUserIdProvider = StreamProvider<String?>(
  (ref) => ref.watch(cloudProvider).watchUserId(),
);
