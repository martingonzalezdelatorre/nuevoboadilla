import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_localizations.dart';
import 'import_sources.dart';

/// Fila de botones para cargar el texto a importar sin teclear ni copiar:
/// pegar del portapapeles, elegir un archivo, hacer una foto o elegir una
/// captura y, opcionalmente, descargar una página web.
///
/// Cada origen devuelve texto por [onText]; los errores se avisan en un
/// SnackBar. El texto sigue pudiéndose revisar y corregir en el campo del
/// diálogo antes de importar.
class ImportSourceBar extends StatefulWidget {
  const ImportSourceBar({
    super.key,
    required this.onText,
    this.cellSeparator = ', ',
    this.allowLink = false,
    this.linkTitle,
  });

  final ValueChanged<String> onText;

  /// Cómo se unen las celdas de una misma fila al leer tablas e imágenes:
  /// ', ' para jugadores, '\n' para el calendario.
  final String cellSeparator;
  final bool allowLink;

  /// Título de la ventana del enlace; por defecto, el del calendario.
  final String? linkTitle;

  @override
  State<ImportSourceBar> createState() => _ImportSourceBarState();
}

/// Diálogo para pegar una dirección web. Es un widget con estado para que el
/// campo de texto se libere con el propio diálogo: liberarlo al volver de
/// `showDialog` rompe la animación de cierre («used after being disposed»).
class _LinkDialog extends StatefulWidget {
  const _LinkDialog({this.title});
  final String? title;

  @override
  State<_LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<_LinkDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title ?? l.linkTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(labelText: l.linkLabel),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l.linkLoad),
        ),
      ],
    );
  }
}

class _ImportSourceBarState extends State<ImportSourceBar> {
  bool _busy = false;

  Future<void> _run(Future<String?> Function() read) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final text = await read();
      if (text != null && mounted) widget.onText(text);
    } on ImportException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_message(l, e.error))));
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l.importErrNothing)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _message(AppLocalizations l, ImportError e) => switch (e) {
    ImportError.emptyClipboard => l.importErrEmptyClipboard,
    ImportError.unsupportedFile => l.importErrUnsupported,
    ImportError.noOcr => l.importErrNoOcr,
    ImportError.nothingRead => l.importErrNothing,
    ImportError.network => l.importErrNetwork,
  };

  Future<void> _link() async {
    final address = await showDialog<String>(
      context: context,
      builder: (_) => _LinkDialog(title: widget.linkTitle),
    );
    if (address == null || address.trim().isEmpty) return;
    await _run(() => ImportSources.url(address));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sep = widget.cellSeparator;
    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        OutlinedButton.icon(
          icon: Icon(icon, size: 18),
          label: Text(label),
          onPressed: _busy ? null : onPressed,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.importFrom, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            button(
              Icons.content_paste,
              l.sourcePaste,
              () => _run(ImportSources.clipboard),
            ),
            button(
              Icons.folder_open,
              l.sourceFile,
              () => _run(() => ImportSources.file(cellSeparator: sep)),
            ),
            if (ImportSources.ocrAvailable) ...[
              button(
                Icons.photo_camera_outlined,
                l.sourceCamera,
                () => _run(
                  () => ImportSources.photo(
                    ImageSource.camera,
                    cellSeparator: sep,
                  ),
                ),
              ),
              button(
                Icons.image_outlined,
                l.sourceGallery,
                () => _run(
                  () => ImportSources.photo(
                    ImageSource.gallery,
                    cellSeparator: sep,
                  ),
                ),
              ),
            ],
            if (widget.allowLink) button(Icons.link, l.sourceLink, _link),
          ],
        ),
        if (_busy)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text(l.importReading),
              ],
            ),
          ),
      ],
    );
  }
}
