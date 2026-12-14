import 'package:faulkner_county_museum_tour/objects/room.dart';
import 'package:faulkner_county_museum_tour/storage.dart';

class Artifact{
  Artifact({required this.name, required this.description, required this.room}): ref = null;

  String name;
  String description;
  String room;
  int? ref;
  bool important = false;

  void moveTo(String newRoomID){
    final oldRoomID = room;
    removeFrom(oldRoomID);
    addTo(newRoomID);
    room = newRoomID;
    if (Storage.appState != null) {
      Storage.appState!.writeArtifact(this, oldRoom: oldRoomID);
    }
  }

  removeFrom(String oldRoomID){
    Storage.data.rooms[oldRoomID]?.artifacts.remove(name);
  }

  void addTo(String newRoomID){
    Room? newRoom = Storage.data.rooms[newRoomID];
    newRoom ??= Storage.data.createRoom(newRoomID);
    newRoom!.artifacts.add(name);
    room = newRoomID;
  }

}