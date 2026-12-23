import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_chip.dart';

enum _Nag { untilConfirmed, count, off }

/// Ein Zahlenfeld, nur Ziffern.
class NumberField extends StatelessWidget {
  const NumberField(this.controller, this.label, {super.key, this.onChanged});

  final VoidCallback? onChanged;

  final TextEditingController controller;
  final String label;

  /// Die eingegebene Zahl zwischen [min] und [max], sonst [fallback].
  static int read(
    TextEditingController field,
    int fallback,
    int max, {
    int min = 1,
  }) => (int.tryParse(field.text) ?? fallback).clamp(min, max);

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: (_) => onChanged?.call(),
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(4),
    ],
    decoration: InputDecoration(labelText: label),
  );
}

/// Was für das erneute Erinnern eingestellt ist.
class NagController {
  NagController(int? minutes, int? count)
    : _mode = switch (count) {
        null => _Nag.untilConfirmed,
        0 => _Nag.off,
        _ => _Nag.count,
      },
      _minutes = TextEditingController(text: '${minutes ?? 5}'),
      // Ohne eigene Anzahl steht 3 im Feld.
      _count = TextEditingController(
        text: '${count == null || count == 0 ? 3 : count}',
      );

  _Nag _mode;
  final TextEditingController _minutes;
  final TextEditingController _count;

  int get minutes => NumberField.read(_minutes, 5, 1440);

  /// `null` heißt: bis zur Bestätigung, 0 heißt: aus.
  int? get count => switch (_mode) {
    _Nag.off => 0,
    _Nag.untilConfirmed => null,
    _Nag.count => NumberField.read(_count, 3, 99),
  };

  void dispose() {
    _minutes.dispose();
    _count.dispose();
  }
}

class NagFields extends StatefulWidget {
  const NagFields(this.controller, {super.key, this.onChanged});

  /// Nach jeder Änderung, wenn sofort gespeichert werden soll.
  final VoidCallback? onChanged;

  final NagController controller;

  @override
  State<NagFields> createState() => _NagFieldsState();
}

class _NagFieldsState extends State<NagFields> {
  @override
  Widget build(BuildContext context) {
    final nag = widget.controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr('Erneut erinnern, wenn nicht bestätigt'),
          style: const TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (mode, label) in [
              (_Nag.untilConfirmed, tr('Bis bestätigt')),
              (_Nag.count, tr('Feste Anzahl')),
              (_Nag.off, tr('Aus')),
            ])
              AppChip(
                label: label,
                selected: mode == nag._mode,
                onPressed: () {
                  setState(() => nag._mode = mode);
                  widget.onChanged?.call();
                },
              ),
          ],
        ),
        if (nag._mode != _Nag.off) ...[
          const SizedBox(height: 14),
          NumberField(
            nag._minutes,
            tr('Abstand in Minuten'),
            onChanged: widget.onChanged,
          ),
        ],
        if (nag._mode == _Nag.count) ...[
          const SizedBox(height: 12),
          NumberField(nag._count, tr('Wie oft'), onChanged: widget.onChanged),
        ],
      ],
    );
  }
}
