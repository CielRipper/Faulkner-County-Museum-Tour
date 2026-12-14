import 'package:faulkner_county_museum_tour/app_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:faulkner_county_museum_tour/objects/room.dart';
import 'package:faulkner_county_museum_tour/storage.dart';
import 'package:faulkner_county_museum_tour/theme.dart';
import 'package:faulkner_county_museum_tour/widgets/adminDialogs.dart';
import 'package:faulkner_county_museum_tour/widgets/artifactPopup.dart';
import 'package:faulkner_county_museum_tour/widgets/museumWidgets.dart';

/// List of artifacts in the room that was tapped.
class ArtifactScreen extends StatelessWidget {
  const ArtifactScreen({super.key, required this.room});

  final Room room;

  @override
  Widget build(BuildContext context) {
    context.watch<ApplicationState>();

    /// Room only stores artifact names, so get the full artifacts from Storage.
    final artifacts = Storage.data.artifactsOfRoom(room.name);

    Widget body;
    if (artifacts.isEmpty) {
      body = const Center(child: Text('No artifacts in this room yet.'));
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: artifacts.length,
        itemBuilder: (context, index) {
          final artifact = artifacts[index];

          // Same layout as the room cards: photo on top, name below.
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                showArtifactPopup(context, artifact);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  /// Placeholder until we have artifact photos.
                  MuseumImage(height: 140, iconSize: 48, reference: artifact.ref.toString()),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                    child: Row(
                        children: [
                        if (artifact.important)
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(Icons.star, color: MuseumColors.maroon, size: 22),
                          ),
                        Expanded(
                          child: Text(
                            artifact.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        // the number on the exhibit sign
                        if (artifact.ref != null) Text('Exhibit #${artifact.ref}'),
                        const Icon(
                          Icons.chevron_right,
                          color: MuseumColors.green,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(room.name),
        actions: [
          // go to the next room, hidden in the last room
          if (findNextRoom(room.name).isNotEmpty)
            IconButton(
              icon: const Icon(Icons.arrow_forward, size: 32),
              onPressed: () => showRoomChangePopup(context, findNextRoom(room.name)),
            ),
        ],
      ),
      body: body,
      // moderators get an Add Artifact button
      floatingActionButton: Storage.data.isAdmin
          ? FloatingActionButton.extended(
              key: const Key('add_artifact'),
              backgroundColor: MuseumColors.green,
              foregroundColor: Colors.white,
              onPressed: () => showArtifactEditor(context, roomName: room.name),
              icon: const Icon(Icons.add),
              label: const Text('Add Artifact'),
            )
          : null,
    );
  }
}