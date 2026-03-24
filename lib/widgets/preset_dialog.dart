import 'package:flutter/material.dart';
import 'package:alices_fateful_dice/models/preset.dart';
import 'package:alices_fateful_dice/services/persistence_service.dart';

/// Shows a dialog to name and save a new preset.
/// Returns the name entered, or null if cancelled.
Future<String?> showSavePresetDialog(BuildContext context) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Save Preset'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Preset name',
          hintText: 'e.g. Fireball, Alice',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (value) {
          if (value.trim().isNotEmpty) Navigator.pop(context, value.trim());
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = controller.text.trim();
            if (name.isNotEmpty) Navigator.pop(context, name);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

/// Shows a dialog to pick a saved preset. Returns the selected preset, or null.
/// Also allows deleting presets via a trailing delete button.
Future<RollPreset?> showLoadPresetDialog(
  BuildContext context,
  PersistenceService persistence,
  PresetType type,
) {
  return showDialog<RollPreset>(
    context: context,
    builder: (context) => _LoadPresetDialog(
      persistence: persistence,
      type: type,
    ),
  );
}

class _LoadPresetDialog extends StatefulWidget {
  final PersistenceService persistence;
  final PresetType type;

  const _LoadPresetDialog({
    required this.persistence,
    required this.type,
  });

  @override
  State<_LoadPresetDialog> createState() => _LoadPresetDialogState();
}

class _LoadPresetDialogState extends State<_LoadPresetDialog> {
  late List<({int globalIndex, RollPreset preset})> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.persistence.loadPresetsWithIndicesByType(widget.type);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Load ${widget.type.displayName} Preset'),
      content: SizedBox(
        width: double.maxFinite,
        child: _entries.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No saved presets yet.',
                  textAlign: TextAlign.center,
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                itemCount: _entries.length,
                itemBuilder: (context, index) {
                  final entry = _entries[index];
                  return ListTile(
                    title: Text(entry.preset.name),
                    subtitle: Text(
                      entry.preset.summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete preset',
                      onPressed: () {
                        widget.persistence.deletePreset(entry.globalIndex);
                        setState(() {
                          _entries = widget.persistence
                              .loadPresetsWithIndicesByType(widget.type);
                        });
                      },
                    ),
                    onTap: () => Navigator.pop(context, entry.preset),
                  );
                },
              ),
      ),
      actions: [
        if (_entries.isNotEmpty)
          TextButton(
            onPressed: _confirmDeleteAll,
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete All'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Future<void> _confirmDeleteAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete All Presets'),
        content: Text(
          'Delete all ${widget.type.displayName} presets? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.persistence.clearPresetsByType(widget.type);
      setState(() {
        _entries = widget.persistence.loadPresetsWithIndicesByType(widget.type);
      });
    }
  }
}

/// A compact row with Save, Load, and optional Reset buttons.
class PresetButtonRow extends StatelessWidget {
  final VoidCallback onSave;
  final VoidCallback onLoad;
  final VoidCallback? onReset;

  const PresetButtonRow({
    super.key,
    required this.onSave,
    required this.onLoad,
    this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton.icon(
          onPressed: onSave,
          icon: const Icon(Icons.save_outlined, size: 18),
          label: const Text('Save Preset'),
        ),
        const SizedBox(width: 12),
        TextButton.icon(
          onPressed: onLoad,
          icon: const Icon(Icons.folder_open_outlined, size: 18),
          label: const Text('Load Preset'),
        ),
        if (onReset != null) ...[
          const SizedBox(width: 12),
          TextButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt, size: 18),
            label: const Text('Reset'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
