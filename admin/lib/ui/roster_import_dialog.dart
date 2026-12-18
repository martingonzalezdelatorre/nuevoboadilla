import 'package:banquillo/core/import/text_extractors.dart';
import 'package:banquillo/features/match_setup/domain/acta_import.dart';
import 'package:banquillo/features/teams/domain/roster_import.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_repository.dart';
import '../data/models.dart';
import '../data/federation_teams.dart';
import '../data/ocr.dart';
import '../data/providers.dart';

/// Importa una lista de jugadores: pegada, de un archivo, de capturas de otra
/// aplicación o del acta de la federación. Todo acaba como texto, que se puede
/// corregir antes de guardar, y lo lee el mismo código que en la app.
Future<void> showRosterImport(
  BuildContext context, {
  required String teamId,
  required List<RosterPlayer> roster,
}) => showDialog<void>(
  context: context,
  builder: (_) => _RosterImportDialog(teamId: teamId, roster: roster),
);

const _images = ['png', 'jpg', 'jpeg', 'webp', 'bmp'];
const _files = ['txt', 'csv', 'tsv', 'xlsx', 'html', 'htm'];

class _RosterImportDialog extends ConsumerStatefulWidget {
  const _RosterImportDialog({required this.teamId, required this.roster});

  final String teamId;
  final List<RosterPlayer> roster;

  @override
  ConsumerState<_RosterImportDialog> createState() =>
      _RosterImportDialogState();
}

class _RosterImportDialogState extends ConsumerState<_RosterImportDialog> {
  final _text = TextEditingController();
  final _link = TextEditingController();
  bool _busy = false;
  String? _message;

  /// Acta leída, a falta de decir cuál de los dos equipos es el del club.
  Acta? _acta;

  /// Cuerpo técnico de la ficha del equipo, que se guarda junto a los jugadores.
  List<StaffMember> _staff = const [];

  @override
  void dispose() {
    _text.dispose();
    _link.dispose();
    super.dispose();
  }

  List<ImportEntry> get _entries => parseRoster(
    _text.text,
    roster: [
      for (final p in widget.roster)
        d.Player(
          teamId: 0,
          firstName: p.firstName,
          lastName: p.lastName,
          defaultNumber: p.number,
        ),
    ],
  );

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
      _acta = null;
    });
    try {
      await action();
    } on ApiException catch (e) {
      _message = e.playerExists
          ? e.playerExistsMessage
          : switch (e.status) {
              400 => 'Solo se pueden abrir páginas de la federación (rffm.es).',
              429 => 'Demasiados intentos. Espera un minuto.',
              502 => 'La web de la federación no responde.',
              _ => 'No se pudo completar (${e.status}).',
            };
    } catch (_) {
      _message = 'No se pudo leer. Prueba con otra imagen o pega el texto.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _add(String text) {
    if (text.trim().isEmpty) {
      _message = 'No se ha encontrado texto.';
      return;
    }
    _text.text = [
      if (_text.text.trim().isNotEmpty) _text.text.trimRight(),
      text,
    ].join('\n');
  }

  Future<void> _pickImages() => _run(() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: _images,
    );
    for (final file in picked) {
      final lines = await recognizeImage(await file.readAsBytes());
      // La captura de un acta se lee por celdas sueltas.
      final acta = readActa(ocrLinesToText(lines, cellSeparator: '\n'));
      if (acta != null) {
        _acta = acta;
      } else {
        _add(ocrLinesToText(lines));
      }
    }
  });

  Future<void> _pickFile() => _run(() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: _files,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    _add(switch ((file.extension ?? '').toLowerCase()) {
      'xlsx' => xlsxToText(bytes),
      'csv' || 'tsv' => csvToText(decodeText(bytes)),
      'html' || 'htm' => htmlToText(decodeText(bytes)),
      _ => decodeText(bytes),
    });
  });

  Future<void> _openLink() => _run(() async {
    _staff = const [];
    final html = await ref
        .read(repositoryProvider)
        .federationPage(_link.text.trim());
    // Página de un equipo (rffm.es/fichaequipo/…): trae su lista de jugadores.
    final teamPage = parseFederationPage(html);
    final teamPlayers = teamPage.players;
    if (teamPlayers.isNotEmpty) {
      _staff = teamPage.staff;
      _add(teamPlayers.join('\n'));
      return;
    }
    final acta = readActa(html);
    if (acta != null) {
      _acta = acta;
    } else {
      _add(htmlToText(html));
      _message =
          'La página no es un acta: borra las líneas que no sean jugadores.';
    }
  });

  void _useSide(ActaSide side) => setState(() {
    _acta = null;
    _add(
      [
        for (final p in side.players)
          p.number > 0 ? '${p.number} ${p.name}' : p.name,
      ].join('\n'),
    );
  });

  Future<void> _save(List<ImportEntry> entries) async {
    String cut(String s, int max) => s.length > max ? s.substring(0, max) : s;
    await _run(() async {
      final repo = ref.read(repositoryProvider);
      if (entries.isNotEmpty) {
        await repo.addPlayers(widget.teamId, [
          for (final e in entries)
            RosterPlayer(
              firstName: cut(e.firstName, 80),
              lastName: cut(e.lastName, 120),
              number: e.number,
            ),
        ]);
      }
      if (_staff.isNotEmpty) await repo.saveStaff(widget.teamId, _staff);
      ref
        ..invalidate(playersProvider(widget.teamId))
        ..invalidate(staffProvider(widget.teamId));
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entries = _entries;
    final fresh = [
      for (final e in entries)
        if (!e.alreadyInRoster) e,
    ];
    final acta = _acta;
    return AlertDialog(
      title: const Text('Importar jugadores'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _pickImages,
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('Capturas o fotos'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _pickFile,
                    icon: const Icon(Icons.folder_open),
                    label: const Text('Archivo'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _link,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'Enlace del equipo o de un acta de la federación',
                  suffixIcon: IconButton(
                    tooltip: 'Cargar enlace',
                    icon: const Icon(Icons.download),
                    onPressed: _busy ? null : _openLink,
                  ),
                ),
                onSubmitted: (_) => _openLink(),
              ),
              const SizedBox(height: 12),
              if (acta != null) ...[
                const Text('¿Cuál es tu equipo?'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final side in [acta.home, acta.away])
                      FilledButton.tonal(
                        onPressed: () => _useSide(side),
                        child: Text('${side.team} (${side.players.length})'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _text,
                minLines: 5,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Un jugador por línea (puedes pegar la lista)',
                  hintText: 'GARCIA RUIZ, MARCOS\n7 SANZ ROMERO, MARIO',
                  alignLabelWithHint: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (_busy) const LinearProgressIndicator(),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_message!, style: TextStyle(color: scheme.error)),
                ),
              if (_staff.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Cuerpo técnico (se guarda en el equipo):',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                for (final s in _staff) Text('${s.roleLabel}: ${s.name}'),
              ],
              const SizedBox(height: 8),
              for (final e in entries)
                Text(
                  e.alreadyInRoster
                      ? '${e.fullName}: ya está, no se importa'
                      : '${e.number}  ${e.fullName}',
                  style: e.alreadyInRoster
                      ? TextStyle(color: scheme.error)
                      : null,
                ),
              if (fresh.length > 100)
                Text(
                  'Como máximo 100 de una vez.',
                  style: TextStyle(color: scheme.error),
                ),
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
          onPressed:
              _busy || (fresh.isEmpty && _staff.isEmpty) || fresh.length > 100
              ? null
              : () => _save(fresh),
          child: Text(
            _staff.isEmpty
                ? 'Importar ${fresh.length}'
                : 'Importar ${fresh.length} y cuerpo técnico',
          ),
        ),
      ],
    );
  }
}
