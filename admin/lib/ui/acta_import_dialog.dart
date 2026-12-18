import 'package:banquillo/features/match_setup/domain/acta_import.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_repository.dart';
import '../data/models.dart';
import '../data/providers.dart';

/// Importa el acta de la federación en un partido: se pega el enlace del acta
/// (o su texto), se reconoce cuál de los dos equipos es el del club y se
/// guarda el resultado y la alineación (titulares y suplentes).
Future<void> showActaImport(BuildContext context, {required MatchInfo match}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _ActaImportDialog(match: match),
    );

class _ActaImportDialog extends ConsumerStatefulWidget {
  const _ActaImportDialog({required this.match});
  final MatchInfo match;

  @override
  ConsumerState<_ActaImportDialog> createState() => _ActaImportDialogState();
}

class _ActaImportDialogState extends ConsumerState<_ActaImportDialog> {
  final _input = TextEditingController();
  Acta? _acta;
  bool _ourIsHome = true;
  bool _busy = false;
  String? _message;
  List<RosterPlayer> _roster = const [];

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// Lee lo pegado: si es un enlace baja antes la página de la federación.
  Future<void> _load() async {
    var text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      if (RegExp(r'^https?://\S+$').hasMatch(text)) {
        text = await ref.read(repositoryProvider).federationPage(text);
      }
      final acta = readActa(text);
      final roster = acta == null
          ? const <RosterPlayer>[]
          : await ref.read(repositoryProvider).listPlayers(widget.match.teamId);
      if (!mounted) return;
      setState(() {
        _roster = roster;
        _acta = acta;
        _message = acta == null ? 'No se ha podido leer el acta.' : null;
        if (acta != null) {
          _ourIsHome = detectOurSideIsHome(
            acta,
            opponent: widget.match.opponent,
            matchIsHome: widget.match.isHome,
          );
        }
      });
    } on ApiException {
      if (mounted) {
        setState(() => _message = 'No se ha podido descargar la página.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Jugadores de la plantilla cuyo dorsal difiere del que lleva en el acta:
  /// se buscan por nombre y se les pone el dorsal del acta.
  List<RosterPlayer> _renumbered(ActaSide ours) {
    final roster = [
      for (var i = 0; i < _roster.length; i++)
        d.Player(
          id: i,
          teamId: 0,
          firstName: _roster[i].firstName,
          lastName: _roster[i].lastName,
          defaultNumber: _roster[i].number,
        ),
    ];
    final matches = matchRoster(ours.players, roster);
    return [
      for (var i = 0; i < ours.players.length; i++)
        if (matches[i] != null &&
            ours.players[i].number > 0 &&
            ours.players[i].number <= 99 &&
            _roster[matches[i]!.id!].number != ours.players[i].number)
          RosterPlayer(
            id: _roster[matches[i]!.id!].id,
            firstName: _roster[matches[i]!.id!].firstName,
            lastName: _roster[matches[i]!.id!].lastName,
            number: ours.players[i].number,
            position: _roster[matches[i]!.id!].position,
          ),
    ];
  }

  Future<void> _apply(Acta acta) async {
    final ours = _ourIsHome ? acta.home : acta.away;
    final rival = _ourIsHome ? acta.away : acta.home;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await ref
          .read(repositoryProvider)
          .applyActa(
            widget.match,
            ourScore: ours.score,
            rivalScore: rival.score,
            lineup: [
              for (final p in ours.players)
                ActaLineupEntry(
                  number: p.number,
                  name: p.name,
                  starter: p.starter,
                ),
            ],
          );
      for (final p in _renumbered(ours)) {
        await ref.read(repositoryProvider).updatePlayer(p);
      }
      ref.invalidate(playersProvider(widget.match.teamId));
      if (mounted) Navigator.of(context).pop();
    } on ApiException {
      if (mounted) {
        setState(() {
          _busy = false;
          _message = 'No se ha podido guardar el acta.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final acta = _acta;
    final ours = acta == null ? null : (_ourIsHome ? acta.home : acta.away);
    final rival = acta == null ? null : (_ourIsHome ? acta.away : acta.home);
    final hasData = widget.match.status != MatchStatus.scheduled;
    return AlertDialog(
      title: const Text('Importar acta'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _input,
                minLines: 2,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Enlace del acta o su texto',
                  alignLabelWithHint: true,
                  suffixIcon: IconButton(
                    tooltip: 'Leer acta',
                    icon: const Icon(Icons.download),
                    onPressed: _busy ? null : _load,
                  ),
                ),
              ),
              if (_busy) const LinearProgressIndicator(),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_message!, style: TextStyle(color: scheme.error)),
                ),
              if (acta != null && ours != null && rival != null) ...[
                const SizedBox(height: 16),
                const Text('¿Cuál es tu equipo?'),
                const SizedBox(height: 6),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: true, label: Text(acta.home.team)),
                    ButtonSegment(value: false, label: Text(acta.away.team)),
                  ],
                  selected: {_ourIsHome},
                  onSelectionChanged: (s) =>
                      setState(() => _ourIsHome = s.first),
                ),
                const SizedBox(height: 12),
                Text(
                  'Resultado: ${ours.score} - ${rival.score}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${ours.players.where((p) => p.starter).length} titulares · '
                  '${ours.players.where((p) => !p.starter).length} suplentes',
                ),
                if (_renumbered(ours).isNotEmpty)
                  Text(
                    'Se actualizará el dorsal de '
                    '${_renumbered(ours).length} jugadores de la plantilla.',
                  ),
                if (hasData) ...[
                  const SizedBox(height: 8),
                  Text(
                    'El partido ya tiene datos: el resultado y la alineación '
                    'se sustituirán por los del acta.',
                    style: TextStyle(color: scheme.error),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _busy || acta == null ? null : () => _apply(acta),
          child: const Text('Guardar acta'),
        ),
      ],
    );
  }
}
