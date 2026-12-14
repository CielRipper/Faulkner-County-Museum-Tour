import 'package:faulkner_county_museum_tour/app_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:faulkner_county_museum_tour/objects/room.dart';
import 'package:faulkner_county_museum_tour/storage.dart';
import 'package:faulkner_county_museum_tour/theme.dart';
import 'package:faulkner_county_museum_tour/widgets/museumWidgets.dart';
import 'package:faulkner_county_museum_tour/pages/artifactScreen.dart';
import 'package:faulkner_county_museum_tour/widgets/adminDialogs.dart';

/// Home screen: a list of rooms.
/// Tapping a room opens its artifacts.
class RoomScreen extends StatelessWidget {
  const RoomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<ApplicationState>();
    /// Rooms come from Jack's Storage. "Unassigned" is a backend holding room for artifacts with no room, so visitors don't see it.
    final List<Room> rooms = Storage.data.rooms.values
        .where((room) => room.name != 'Unassigned')
        .toList();
    // Sort by the index field in Firestore.
    // Rooms without an index go to the end instead of crashing.
    rooms.sort((a, b) => (a.index ?? 999).compareTo(b.index ?? 999));
    final isAdmin = Storage.data.isAdmin;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Faulkner County Museum'),
        actions: const [ModeratorButton()],
      ),
      // moderators get an Add Room button
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              key: const Key('add_room'),
              backgroundColor: MuseumColors.green,
              foregroundColor: Colors.white,
              onPressed: () => showRoomAdder(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Room'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 20),
          Text('Rooms', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          for (int i = 0; i < rooms.length; i++) ...[
            _RoomCard(
              room: rooms[i],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ArtifactScreen(room: rooms[i])),
              ),
            ),
            // moderators can move rooms up / down in the tour and rename them
              if (isAdmin)
              Row(
                children: [
                  // delete sits on the far left, away from the other buttons
                  IconButton(
                    tooltip: 'Delete room',
                    icon: const Icon(Icons.delete_outline, color: MuseumColors.maroon),
                    onPressed: () => confirmDeleteRoom(context, rooms[i]),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Move up',
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: i == 0
                        ? null
                        : () => swapRooms(context, rooms[i], rooms[i - 1]),
                  ),
                  IconButton(
                    tooltip: 'Move down',
                    icon: const Icon(Icons.arrow_downward),
                    onPressed: i == rooms.length - 1
                        ? null
                        : () => swapRooms(context, rooms[i], rooms[i + 1]),
                  ),
                  IconButton(
                    tooltip: 'Rename room',
                    icon: const Icon(Icons.edit),
                    onPressed: () => showRoomRenamer(context, rooms[i]),
                  ),
                ],
              ),
            const SizedBox(height: 12),
          ],
          // room so the last card isn't hidden behind the Add Room button
          if (isAdmin) const SizedBox(height: 80),
        ],
      ),
    );
  }
}

/// A room shown like a Facebook post card: photo on top, name below.
class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room, required this.onTap});

  final Room room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            /// Placeholder until we have room photos.
            MuseumImage(height: 140, iconSize: 48, reference: room.name),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(room.name, style: text.titleMedium),
                  ),
                  const Icon(Icons.chevron_right, color: MuseumColors.green),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}