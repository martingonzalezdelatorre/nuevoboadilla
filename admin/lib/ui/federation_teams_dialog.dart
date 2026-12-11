import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_repository.dart';
import '../data/federation_teams.dart';
import '../data/models.dart';
import '../data/providers.dart';

/// Importa los equipos del club desde su página de la federación (rffm.es):
/// se pega el enlace del club o de cualquiera de sus equipos.
Future<void> showFederationTeamsImport(BuildContext context) =>
    showDialog<void>(
      context: context,
      builder: (_) => const _FederationTeamsDialog(),
    );

class _FederationTeamsDialog extends ConsumerStatefulWidget {
  const _FederationTeamsDialog();

  @override
  ConsumerState<_FederationTeamsDialog> createState() =>
      _FederationTeamsDialogState();
}

class _FederationTeamsDialogState
    extends ConsumerState<_FederationTeamsDialog> {
  final _link = TextEditingController();
  bool _busy = false;
  String? _message;
  List<FederationTeam> _found = const [];
  final _selected = <String>{};

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  String _key(String s) => s.trim().toLowerCase();

  Set<String> get _existing => {
    for (final t in ref.read(teamsProvider).value ?? const <Team>[])
      _key(t.name),
  };

  bool _isNew(FederationTeam t) => !_existing.contains(_key(t.fullName));

  String _error(ApiException e) => switch (e.status) {
    400 => 'Solo se pueden abrir páginas de la federación (rffm.es).',
    429 => 'Demasiados intentos. Espera un minuto.',
    502 => 'La web de la federación no responde.',
    _ => 'No se pudo completar (${e.status}).',
  };

  Future<void> _search() async {
    final url = _link.text.trim();
    if (url.isEmpty) return;
    setState(() {
      _busy = true;
      _message = null;
      _found = const [];
      _selected.clear();
    });
    try {
      final repo = ref.read(repositoryProvider);
      var page = parseFederationPage(await repo.federationPage(url));
      // Con la página de un equipo se va a la de su club.
      if (page.teams.isEmpty && page.clubCode != null) {
        page = parseFederationPage(
          await repo.federationPage(
            'https://www.rffm.es/fichaclub/${page.clubCode}',
          ),
        );
      }
      if (page.teams.isEmpty) {
        _message = 'No se han encontrado equipos en esa página.';
      } else {
        _found = page.teams;
        for (final t in page.teams) {
          if (t.inCompetition && _isNew(t)) _selected.add(t.code);
        }
      }
    } on ApiException catch (e) {
      _message = _error(e);
    } catch (_) {
      _message = 'No se pudo leer la página.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toggleAll() => setState(() {
    if (_selected.isNotEmpty) {
      _selected.clear();
    } else {
      for (final t in _found) {
        if (_isNew(t)) _selected.add(t.code);
      }
    }
  });

  Future<void> _import() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    var done = 0;
    try {
      final repo = ref.read(repositoryProvider);
      final catalog = await ref.read(categoriesProvider.future);
      for (final t in _found) {
        if (!_selected.contains(t.code)) continue;
        await repo.saveTeam(
          name: t.fullName,
          category: catalogCategory(t.category, catalog),
          division: t.division,
        );
        done++;
      }
      ref.invalidate(teamsProvider);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            done == 1 ? 'Se importó 1 equipo.' : 'Se importaron $done equipos.',
          ),
        ),
      );
    } on ApiException catch (e) {
      ref.invalidate(teamsProvider);
      _message = done == 0
          ? _error(e)
          : 'Se importaron $done equipos y falló uno (${e.status}).';
    } catch (_) {
      ref.invalidate(teamsProvider);
      _message = 'No se pudieron guardar los equipos.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Importar equipos de la federación'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _link,
                keyboardType: TextInputType.url,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Enlace de tu club o de un equipo en rffm.es',
                  hintText: 'https://www.rffm.es/fichaclub/…',
                  suffixIcon: IconButton(
                    tooltip: 'Buscar equipos',
                    icon: const Icon(Icons.search),
                    onPressed: _busy ? null : _search,
                  ),
                ),
                onSubmitted: (_) => _search(),
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(),
                ),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_message!, style: TextStyle(color: scheme.error)),
                ),
              if (_found.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text('${_found.length} equipos encontrados'),
                    ),
                    TextButton(
                      onPressed: _busy ? null : _toggleAll,
                      child: Text(
                        _selected.isEmpty ? 'Marcar todos' : 'Quitar todos',
                      ),
                    ),
                  ],
                ),
                for (final t in _found) _row(t),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _busy || _selected.isEmpty ? null : _import,
          child: Text('Importar ${_selected.length}'),
        ),
      ],
    );
  }

  Widget _row(FederationTeam t) {
    final isNew = _isNew(t);
    final notes = [
      if (t.division.isNotEmpty) 'División: ${t.division}',
      'Categoría: ${t.category}',
      if (!t.inCompetition) 'No está en competición',
      if (!isNew) 'Ya existe',
    ];
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: _selected.contains(t.code),
      onChanged: _busy || !isNew
          ? null
          : (v) => setState(() {
              v == true ? _selected.add(t.code) : _selected.remove(t.code);
            }),
      title: Text(t.fullName),
      subtitle: Text(notes.join(' · ')),
    );
  }
}

String _plain(String s) => s
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ü', 'u')
    .trim();

/// El nombre que usa el catálogo para esa categoría («Juvenil» para
/// «JUVENIL»); si no está, la palabra con la inicial en mayúscula.
String catalogCategory(String raw, List<Category> catalog) {
  for (final c in catalog) {
    if (_plain(c.name) == _plain(raw)) return c.name;
  }
  final w = raw.trim();
  return w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase();
}
