import 'package:flutter/material.dart';
import 'package:faulkner_county_museum_tour/objects/artifact.dart';
import 'package:faulkner_county_museum_tour/pages/artifactScreen.dart';
import 'package:faulkner_county_museum_tour/storage.dart';
import 'package:faulkner_county_museum_tour/theme.dart';
import 'package:faulkner_county_museum_tour/widgets/adminDialogs.dart';
import 'package:faulkner_county_museum_tour/widgets/museumWidgets.dart';

/// Room names in tour order, sorted by their index in Firestore
/// (the same order as the Rooms screen). Rooms without an index go last.
List<String> roomsInOrder() {
  final rooms = Storage.data.rooms.values
      .where((room) => room.name != 'Unassigned')
      .toList();
  rooms.sort((a, b) => (a.index ?? 999).compareTo(b.index ?? 999));
  return rooms.map((room) => room.name).toList();
}

/// Finds the next room after [roomName] that has artifacts.
/// Returns '' if there isn't one.
String findNextRoom(String roomName) {
  final roomNames = roomsInOrder();
  for (int r = roomNames.indexOf(roomName) + 1; r < roomNames.length; r++) {
    final name = roomNames[r];
    if (Storage.data.artifactsOfRoom(name).isNotEmpty) {
      return name;
    }
  }
  return '';
}

/// Popup that shows an artifact's pictures and description.
void showArtifactPopup(BuildContext context, Artifact artifact) {
  // find where this artifact is in its room so we know what comes next
  final roomArtifacts = Storage.data.artifactsOfRoom(artifact.room);
  final i = roomArtifacts.indexOf(artifact);
  final hasNext = i + 1 < roomArtifacts.length;

  // on the last artifact, find the next room that has artifacts
  String nextRoom = '';
  if (!hasNext) {
    nextRoom = findNextRoom(artifact.room);
  }

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        // artifact name on the left, X to close on the right
        title: Row(
          children: [
            Expanded(child: Text(artifact.name)),
            IconButton(
              icon: const Icon(Icons.close, size: 32, color: MuseumColors.maroon),
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        ),
        // scrolls if the description is long
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // placeholder until we have real photos
              Center(child: MuseumImage(width: 200, height: 150, reference:artifact.ref.toString())),
              const SizedBox(height: 16),
              // highlighted by museum staff
              if (artifact.important)
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.star, color: MuseumColors.maroon, size: 20),
                      SizedBox(width: 6),
                      Text(
                        'Museum highlight',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: MuseumColors.maroon,
                        ),
                      ),
                    ],
                  ),
                ),
              // the number on the exhibit sign
              if (artifact.ref != null)
                Text('Exhibit #${artifact.ref}', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(artifact.description),
              // moderators can edit or delete this artifact
              if (Storage.data.isAdmin) ...[
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      key: const Key('edit_artifact'),
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        showArtifactEditor(
                          context,
                          roomName: artifact.room,
                          artifact: artifact,
                        );
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                    TextButton.icon(
                      key: const Key('delete_artifact'),
                      style: TextButton.styleFrom(
                        foregroundColor: MuseumColors.maroon,
                      ),
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        confirmDeleteArtifact(context, artifact);
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          // back to the previous artifact
          if (i > 0)
            OutlinedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                showArtifactPopup(context, roomArtifacts[i - 1]);
              },
              child: const Icon(Icons.arrow_back, size: 32, color: MuseumColors.green),
            ),
          // greyed out on the first artifact (null means it can't be pressed)
          if (i == 0)
            const OutlinedButton(
              onPressed: null,
              child: Icon(Icons.arrow_back, size: 32, color: Colors.grey),
            ),
          if (hasNext || nextRoom.isNotEmpty)
            OutlinedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                // use the screen's context here, the popup's is gone once it closes
                if (hasNext) {
                  showArtifactPopup(context, roomArtifacts[i + 1]);
                } else {
                  showRoomChangePopup(context, nextRoom);
                }
              },
              child: const Icon(Icons.arrow_forward, size: 32, color: MuseumColors.green),
            ),
        ],
      );
    },
  );
}

/// Lets the visitor know they're moving into a new room.
void showRoomChangePopup(BuildContext context, String roomName) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: const Icon(Icons.meeting_room, size: 48, color: MuseumColors.maroon),
        // "Now entering" small on top, room name big underneath
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Now entering', style: TextStyle(fontSize: 18, color: MuseumColors.muted)),
            Text(roomName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 32)),
          ],
        ),
        // picture of the new room, same as on the room cards
        content: MuseumImage(width: 260, height: 180, reference: roomName),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () {
              Navigator.pop(dialogContext);

              // grab the navigator first, the old room screen is gone after the swap
              final navigator = Navigator.of(context);

              // swap the room list behind the popup to the new room
              final room = Storage.data.rooms[roomName]!;
              navigator.pushReplacement(
                MaterialPageRoute(builder: (_) => ArtifactScreen(room: room)),
              );

              final firstArtifact = Storage.data.artifactsOfRoom(roomName).first;
              showArtifactPopup(navigator.context, firstArtifact);
            },
            child: const Icon(Icons.arrow_forward, size: 32, color: MuseumColors.green),
          ),
        ],
      );
    },
  );
}