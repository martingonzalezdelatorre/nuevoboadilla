import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/player_identity.dart';
import '../domain/team.dart';
import 'providers.dart';
import 'teams_visuals.dart';

/// Abre el formulario de alta/edición de jugador.
Future<void> showPlayerForm(
  BuildContext context, {
  required int teamId,
  Player? player,
  List<Player> roster = const [],
}) {
  return showDialog<void>(
    context: context,
    builder: (_) =>
        _PlayerFormDialog(teamId: teamId, player: player, roster: roster),
  );
}

class _PlayerFormDialog extends ConsumerStatefulWidget {
  const _PlayerFormDialog({
    required this.teamId,
    required this.player,
    required this.roster,
  });
  final int teamId;
  final Player? player;
  final List<Player> roster;

  @override
  ConsumerState<_PlayerFormDialog> createState() => _PlayerFormDialogState();
}

class _PlayerFormDialogState extends ConsumerState<_PlayerFormDialog> {
  final _key = GlobalKey<FormState>();
  late final _first = TextEditingController(text: widget.player?.firstName);
  late final _last = TextEditingController(text: widget.player?.lastName);
  late final _number = TextEditingController(
    text: widget.player?.defaultNumber.toString(),
  );
  late String? _position = widget.player?.position;
  late bool _active = widget.player?.active ?? true;
  late final _code = TextEditingController(text: widget.player?.playerCode);
  late DateTime? _birthDate = widget.player?.birthDate;

  /// Aviso del repositorio: el jugador ya está en otro equipo.
  String? _nameError;
  Uint8List? _photo;
  bool _photoChanged = false;

  @override
  void initState() {
    super.initState();
    _photo = widget.player?.photo;
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _number, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Elige foto y la reduce a ~256 px para que la BBDD no crezca.
  Future<void> _pickPhoto() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 256,
      maxHeight: 256,
      imageQuality: 80,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() {
      _photo = bytes;
      _photoChanged = true;
    });
  }

  /// Aviso (no bloqueante) si otro jugador activo ya usa ese dorsal.
  String? _duplicateWarning(AppLocalizations l) {
    final n = int.tryParse(_number.text);
    if (n == null) return null;
    final other = widget.roster
        .where(
          (p) => p.id != widget.player?.id && p.active && p.defaultNumber == n,
        )
        .firstOrNull;
    return other == null ? null : l.duplicateNumber(n, other.fullName);
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 12),
      firstDate: DateTime(now.year - 60),
      lastDate: now,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    final code = _code.text.trim();
    final base =
        widget.player ??
        Player(teamId: widget.teamId, firstName: '', defaultNumber: 0);
    final saved = base.copyWith(
      firstName: _first.text.trim(),
      lastName: _last.text.trim(),
      defaultNumber: int.parse(_number.text),
      position: _position,
      clearPosition: _position == null,
      photo: _photoChanged ? _photo : null,
      clearPhoto: _photoChanged && _photo == null,
      active: _active,
      birthDate: _birthDate,
      clearBirthDate: _birthDate == null,
      playerCode: code,
      clearPlayerCode: code.isEmpty,
    );
    try {
      await ref.read(teamRepositoryProvider).savePlayer(saved);
    } on PlayerExistsException catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      setState(
        () => _nameError = l.playerExistsInTeam(e.playerName, e.teamName),
      );
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final warning = _duplicateWarning(l);
    final t = tokensOf(context);
    const gap = SizedBox(height: BqSpace.md);
    final smallButton = OutlinedButton.styleFrom(
      minimumSize: const Size(BqTouch.min, BqTouch.min),
    );
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: BqSpace.lg,
        vertical: BqSpace.xl,
      ),
      shape: RoundedRectangleBorder(borderRadius: BqRadius.lgAll),
      title: Text(
        widget.player == null ? l.newPlayer : l.editPlayer,
        style: TextStyle(
          color: t.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: t.brandSoft,
                      foregroundColor: t.onBrandSoft,
                      backgroundImage: _photo != null
                          ? MemoryImage(_photo!)
                          : null,
                      child: _photo == null ? const Icon(Icons.person) : null,
                    ),
                    const SizedBox(width: BqSpace.md),
                    Expanded(
                      child: Wrap(
                        spacing: BqSpace.sm,
                        runSpacing: BqSpace.xs,
                        children: [
                          OutlinedButton(
                            style: smallButton,
                            onPressed: _pickPhoto,
                            child: Text(l.choosePhoto),
                          ),
                          if (_photo != null)
                            TextButton(
                              style: TextButton.styleFrom(
                                minimumSize: const Size(
                                  BqTouch.min,
                                  BqTouch.min,
                                ),
                              ),
                              onPressed: () => setState(() {
                                _photo = null;
                                _photoChanged = true;
                              }),
                              child: Text(l.removePhoto),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BqSpace.lg),
                TextFormField(
                  controller: _first,
                  autofocus: widget.player == null,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l.firstName,
                    errorText: _nameError,
                    errorMaxLines: 3,
                  ),
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l.required : null,
                ),
                gap,
                TextFormField(
                  controller: _last,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l.lastName),
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                ),
                gap,
                InkWell(
                  borderRadius: BqRadius.mdAll,
                  onTap: _pickBirthDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l.birthDate,
                      suffixIcon: _birthDate == null
                          ? const Icon(Icons.calendar_today_outlined)
                          : IconButton(
                              tooltip: l.clearBirthDate,
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  setState(() => _birthDate = null),
                            ),
                    ),
                    child: Text(
                      _birthDate == null
                          ? ''
                          : DateFormat('d MMM yyyy', 'es').format(_birthDate!),
                    ),
                  ),
                ),
                gap,
                TextFormField(
                  controller: _code,
                  decoration: InputDecoration(labelText: l.playerCode),
                ),
                gap,
                TextFormField(
                  controller: _number,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l.number,
                    helperText: warning,
                    helperMaxLines: 2,
                    helperStyle: TextStyle(
                      color: t.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    return (n == null || n < 0 || n > 99)
                        ? l.invalidNumber
                        : null;
                  },
                ),
                gap,
                DropdownButtonFormField<String?>(
                  initialValue: _position,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.position),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l.noPosition)),
                    // Conserva posiciones escritas a mano antes de ser una lista.
                    for (final p in {
                      ...playerPositions,
                      ?widget.player?.position,
                    })
                      DropdownMenuItem(value: p, child: Text(p)),
                  ],
                  onChanged: (v) => _position = v,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: t.brand,
                  title: Text(l.active),
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        BqSpace.xl,
        0,
        BqSpace.xl,
        BqSpace.lg,
      ),
      actions: [
        BqButton(
          label: l.cancel,
          kind: BqButtonKind.outline,
          onPressed: () => Navigator.pop(context),
        ),
        BqButton(label: l.save, icon: Icons.check, onPressed: _save),
      ],
    );
  }
}
