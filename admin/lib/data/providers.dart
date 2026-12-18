import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_repository.dart';
import 'models.dart';

/// Se sobrescribe en `main` con la implementación sobre la API.
final repositoryProvider = Provider<AdminRepository>(
  (ref) => throw UnimplementedError('repositoryProvider sin configurar'),
);

/// `true` mientras hay sesión iniciada.
final signedInProvider = StreamProvider<bool>((ref) async* {
  final repo = ref.watch(repositoryProvider);
  yield repo.signedIn;
  yield* repo.authChanges();
});

final profileProvider = FutureProvider<Profile?>((ref) {
  ref.watch(signedInProvider);
  return ref.watch(repositoryProvider).loadProfile();
});

/// Club elegido por el administrador; se olvida al cambiar de sesión.
class SelectedClub extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(signedInProvider);
    return null;
  }

  void select(String id) => state = id;
}

final selectedClubProvider = NotifierProvider<SelectedClub, String?>(
  SelectedClub.new,
);

final clubsProvider = FutureProvider<List<Club>>((ref) async {
  final profile = await ref.watch(profileProvider.future);
  if (profile == null || !profile.isAdmin) return const [];
  return ref.watch(repositoryProvider).listClubs();
});

/// El club que se está viendo. Solo el administrador elige: para los demás es
/// `null` y la API les da lo que les corresponde.
final activeClubProvider = Provider<String?>((ref) {
  if (!(ref.watch(profileProvider).value?.isAdmin ?? false)) return null;
  return ref.watch(selectedClubProvider) ??
      ref.watch(clubsProvider).value?.where((c) => !c.pending).firstOrNull?.id;
});

final categoriesProvider = FutureProvider<List<Category>>((ref) {
  ref.watch(signedInProvider);
  return ref.watch(repositoryProvider).listCategories();
});

final usersProvider = FutureProvider.family<List<ClubUser>, String>(
  (ref, clubId) => ref.watch(repositoryProvider).listUsers(clubId),
);

final playersProvider = FutureProvider.autoDispose
    .family<List<RosterPlayer>, String>((ref, teamId) {
      ref.watch(signedInProvider);
      return ref.watch(repositoryProvider).listPlayers(teamId);
    });

final staffProvider = FutureProvider.autoDispose
    .family<List<StaffMember>, String>((ref, teamId) {
      ref.watch(signedInProvider);
      return ref.watch(repositoryProvider).listStaff(teamId);
    });

final teamsProvider = StreamProvider<List<Team>>((ref) {
  ref.watch(signedInProvider);
  return ref
      .watch(repositoryProvider)
      .watchTeams(clubId: ref.watch(activeClubProvider));
});

final matchesProvider = StreamProvider<List<MatchInfo>>((ref) {
  ref.watch(signedInProvider);
  return ref
      .watch(repositoryProvider)
      .watchMatches(clubId: ref.watch(activeClubProvider));
});

final lineupProvider = StreamProvider.family<List<LineupPlayer>, String>((
  ref,
  matchId,
) {
  ref.watch(signedInProvider);
  return ref.watch(repositoryProvider).watchLineup(matchId);
});

/// Segundo a segundo, para refrescar los relojes de los partidos en juego.
final tickProvider = StreamProvider<DateTime>(
  (ref) => Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now()),
);

/// Equipos por id, para mostrar el nombre en las listas de partidos.
final teamNamesProvider = Provider<Map<String, Team>>((ref) {
  final teams = ref.watch(teamsProvider).value ?? const [];
  return {for (final t in teams) t.id: t};
});

/// Alineaciones de los partidos empezados de un equipo, por partido. Con ellas
/// se cuentan convocatorias y titularidades de cada jugador.
final teamLineupsProvider = FutureProvider.autoDispose
    .family<Map<String, List<LineupPlayer>>, String>((ref, teamId) async {
      final repo = ref.watch(repositoryProvider);
      final matches = [
        for (final m in await ref.watch(matchesProvider.future))
          if (m.teamId == teamId && m.status != MatchStatus.scheduled) m,
      ];
      final lineups = await Future.wait([
        for (final m in matches) repo.listLineup(m.id),
      ]);
      return {
        for (var i = 0; i < matches.length; i++) matches[i].id: lineups[i],
      };
    });
