import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:faulkner_county_museum_tour/objects/artifact.dart';
import 'package:faulkner_county_museum_tour/objects/room.dart';
import 'package:faulkner_county_museum_tour/storage.dart';
import 'package:faulkner_county_museum_tour/theme.dart';

/// Popups that moderators use to add, edit, and delete rooms and artifacts.
/// They only show up when Storage.data.isAdmin is true.
/// The saving is done by Jack's functions in storage.dart.

/// Short message at the bottom of the screen ("Saved", errors, etc.)
void showAdminMessage(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Checks a typed exhibit number. Returns an error message, or null if it's ok.
/// An empty box is allowed (the artifact just won't have a number).
String? _checkCode(String text, String? editingName) {
  if (text.isEmpty) return null;
  if (text.length != 4) return 'Exhibit numbers are 4 digits';
  final owner = Storage.data.getArtifactByRef(int.parse(text));
  if (owner != null && owner.name != editingName) {
    return 'Already used by ${owner.name}';
  }
  return null;
}

/// Text box for a 4 digit exhibit number.
Widget _codeField(TextEditingController controller, String? editingName) {
  return TextFormField(
    controller: controller,
    decoration: const InputDecoration(
      labelText: 'Exhibit number (4 digits)',
      hintText: 'e.g. 1001',
    ),
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(4),
    ],
    validator: (value) => _checkCode((value ?? '').trim(), editingName),
  );
}

/// Cancel and Save buttons used by every editor popup.
List<Widget> _cancelSave(BuildContext dialogContext, GlobalKey<FormState> formKey) {
  return [
    TextButton(
      onPressed: () => Navigator.pop(dialogContext, false),
      child: const Text('Cancel'),
    ),
    FilledButton(
      style: FilledButton.styleFrom(backgroundColor: MuseumColors.green),
      onPressed: () {
        if (formKey.currentState!.validate()) {
          Navigator.pop(dialogContext, true);
        }
      },
      child: const Text('Save'),
    ),
  ];
}

/// Add a new artifact to [roomName], or edit [artifact] if one is given.
Future<void> showArtifactEditor(
  BuildContext context, {
  required String roomName,
  Artifact? artifact,
}) async {
  final isNew = artifact == null;
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: artifact?.name ?? '');
  final descriptionController =
      TextEditingController(text: artifact?.description ?? '');
  final codeController =
      TextEditingController(text: artifact?.ref?.toString() ?? '');
      bool important = artifact?.important ?? false;

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(isNew ? 'Add Artifact' : 'Edit Artifact'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    final name = (value ?? '').trim();
                    if (name.isEmpty) return 'Enter a name';
                    final taken = Storage.data.artifacts.containsKey(name);
                    if (taken && name != artifact?.name) {
                      return 'Another artifact already has this name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  minLines: 3,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter a description'
                      : null,
                ),
                const SizedBox(height: 12),
                _codeField(codeController, artifact?.name),
                const SizedBox(height: 4),
                StatefulBuilder(
                  builder: (context, setState) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mark as important'),
                    value: important,
                    activeColor: MuseumColors.maroon,
                    onChanged: (value) => setState(() => important = value),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: _cancelSave(dialogContext, formKey),
      );
    },
  );
  if (saved != true) return;

  final name = nameController.text.trim();
  final description = descriptionController.text.trim();
  final codeText = codeController.text.trim();
  final int? code = codeText.isEmpty ? null : int.parse(codeText);

  try {
    if (isNew) {
      final created = Storage.data.createArtifact(name, description, roomName);
      if (created == null) {
        throw Exception('an artifact named $name already exists');
      }
      if (code != null) await Storage.data.assignReference(created, code);
      if (important) await Storage.data.setImportant(created, true);
    } else {
      // Firestore updates replace the objects in Storage, so grab the current one
      final original = artifact!;
      final current = Storage.data.artifacts[original.name] ?? original;
      if (description != current.description) {
        await Storage.data.editDescription(current, description);
      }
      if (code != current.ref) {
        if (code == null) {
          await Storage.data.removeReference(artifact: current);
        } else {
          await Storage.data.assignReference(current, code);
        }
      }
      if (important != current.important) {
        await Storage.data.setImportant(current, important);
      }
      if (name != current.name) {
        await Storage.data.editTitle(current, name);
      }
    }
    if (context.mounted) showAdminMessage(context, 'Saved $name');
  } catch (error) {
    if (context.mounted) showAdminMessage(context, 'Could not save: $error');
  }
}

/// Asks before deleting [artifact], then deletes it.
Future<void> confirmDeleteArtifact(BuildContext context, Artifact artifact) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text('Delete ${artifact.name}?'),
        content: const Text('This removes it from the tour for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MuseumColors.maroon),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
  if (yes != true) return;

  try {
    final current = Storage.data.artifacts[artifact.name] ?? artifact;
    await Storage.data.deleteArtifact(current);
    if (context.mounted) showAdminMessage(context, 'Deleted ${artifact.name}');
  } catch (error) {
    if (context.mounted) showAdminMessage(context, 'Could not delete: $error');
  }
}

/// Renames [room].
Future<void> showRoomRenamer(BuildContext context, Room room) async {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: room.name);

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Rename Room'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Room name'),
            textCapitalization: TextCapitalization.words,
            validator: (value) {
              final name = (value ?? '').trim();
              if (name.isEmpty) return 'Enter a name';
              if (name != room.name && Storage.data.rooms.containsKey(name)) {
                return 'There is already a room with this name';
              }
              return null;
            },
          ),
        ),
        actions: _cancelSave(dialogContext, formKey),
      );
    },
  );
  if (saved != true) return;

  final name = nameController.text.trim();
  if (name == room.name) return;
  try {
    final current = Storage.data.rooms[room.name] ?? room;
    await Storage.data.editRoomTitle(current, name);
    if (context.mounted) showAdminMessage(context, 'Renamed to $name');
  } catch (error) {
    if (context.mounted) showAdminMessage(context, 'Could not rename: $error');
  }
}

/// Adds a new room at the end of the tour.
/// A room is saved in Firestore along with its artifacts, so a new room
/// needs its first artifact right away.
Future<void> showRoomAdder(BuildContext context) async {
  final formKey = GlobalKey<FormState>();
  final roomController = TextEditingController();
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final codeController = TextEditingController();

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Add Room'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: roomController,
                  decoration: const InputDecoration(labelText: 'Room name'),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    final name = (value ?? '').trim();
                    if (name.isEmpty) return 'Enter a room name';
                    if (Storage.data.rooms.containsKey(name)) {
                      return 'There is already a room with this name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'First artifact in this room',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Artifact name'),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    final name = (value ?? '').trim();
                    if (name.isEmpty) return 'Enter a name';
                    if (Storage.data.artifacts.containsKey(name)) {
                      return 'Another artifact already has this name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  minLines: 3,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter a description'
                      : null,
                ),
                const SizedBox(height: 12),
                _codeField(codeController, null),
              ],
            ),
          ),
        ),
        actions: _cancelSave(dialogContext, formKey),
      );
    },
  );
  if (saved != true) return;

  final roomName = roomController.text.trim();
  final codeText = codeController.text.trim();

  try {
    // new room goes at the end of the tour
    int lastIndex = -1;
    for (final room in Storage.data.rooms.values) {
      if ((room.index ?? -1) > lastIndex) lastIndex = room.index!;
    }
    final room = Storage.data.createRoom(roomName);
    if (room == null) throw Exception('room $roomName already exists');
    room.index = lastIndex + 1;

    final created = Storage.data.createArtifact(
      nameController.text.trim(),
      descriptionController.text.trim(),
      roomName,
    );
    if (created == null) throw Exception('could not create the artifact');
    if (codeText.isNotEmpty) {
      await Storage.data.assignReference(created, int.parse(codeText));
    }
    if (context.mounted) showAdminMessage(context, 'Added $roomName');
  } catch (error) {
    if (context.mounted) showAdminMessage(context, 'Could not add room: $error');
  }
}

/// Swaps two rooms in the tour order (the up / down arrows on the Rooms screen).
Future<void> swapRooms(BuildContext context, Room a, Room b) async {
  try {
    await Storage.data.swapRoomIndex(a, b);
  } catch (error) {
    if (context.mounted) showAdminMessage(context, 'Could not move room: $error');
  }
}

/// Asks twice-over before deleting [room], since its artifacts go with it.
Future<void> confirmDeleteRoom(BuildContext context, Room room) async {
  final count = Storage.data.artifactsOfRoom(room.name).length;
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, size: 40, color: MuseumColors.maroon),
        title: Text('Delete ${room.name}?'),
        content: Text(
          count == 0
              ? 'This removes the room from the tour for everyone.'
              : 'This also deletes the $count artifact${count == 1 ? '' : 's'} in this room. '
                  'This can\'t be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MuseumColors.maroon),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete Room'),
          ),
        ],
      );
    },
  );
  if (yes != true) return;

  try {
    await Storage.appState!.deleteRoom(room.name);
    if (context.mounted) showAdminMessage(context, 'Deleted ${room.name}');
  } catch (error) {
    if (context.mounted) showAdminMessage(context, 'Could not delete room: $error');
  }
}