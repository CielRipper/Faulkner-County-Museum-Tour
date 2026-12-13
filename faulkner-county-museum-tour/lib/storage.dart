import 'package:faulkner_county_museum_tour/app_state.dart';
import 'package:faulkner_county_museum_tour/objects/account.dart';
import 'package:faulkner_county_museum_tour/objects/artifact.dart';
import 'package:faulkner_county_museum_tour/objects/room.dart';

class Storage{
  static Data data = Data();
  static ApplicationState? appState;

  Storage(){}
}

class Data{
  Data() : artifacts={}, rooms={}, artifactsByRef={}, accounts={}, loggedIn = false, isAdmin = false;

  Map<String, Artifact> artifacts;
  Map<int, Artifact> artifactsByRef;
  Map<String, Room> rooms;
  Map<String, Account> accounts;
  bool loggedIn;
  String? currentUserID;
  bool isAdmin;

  Room? createRoom(String name){
    if(rooms.containsKey(name)){
      return null;
    }
    rooms[name] = Room(name: name);
    return rooms[name];
  }

  Artifact? createArtifact(String name, String description, String? room){
    if(artifacts.containsKey(name)){
      return null;
    }
    artifacts[name] = Artifact(name: name, description: description, room: room??"Unassigned");
    if(room != null){
      if(!rooms.containsKey(room)){
        createRoom(room);
      }
    } else if(!rooms.containsKey("Unassigned")){
      createRoom("Unassigned");
    }
    rooms[room ?? "Unassigned"]!.addArtifact(name);
    Storage.appState!.writeArtifact(artifacts[name]!);
    return artifacts[name];
  }

  List<Artifact> artifactsOfRoom(String roomName){
    if(rooms.containsKey(roomName)){
      return [for (String n in rooms[roomName]!.artifacts) artifacts[n]!];
    }
    return [];
  }

  Room? roomOfArtifact(String artifactName){
    if(artifacts.containsKey(artifactName)){
      return rooms[artifacts[artifactName]!.room]!;
    }
    else{
      return null;
    }
  }
  
  bool destroyRoom(String roomName){
    if(rooms.containsKey(roomName)){
      List<Artifact> artifactsToMove = [];
      for (String artifactName in rooms[roomName]!.artifacts){
        artifactsToMove.add(artifacts[artifactName]!);
      }
      for(Artifact movingArtifact in artifactsToMove){
        movingArtifact.moveTo("Unassigned");
      }
      rooms.remove(roomName);
      return true;
    }
    else{
      return false;
    }
  }

  Artifact? getArtifactByRef(int ref){
    if(artifactsByRef.containsKey(ref)){
      return artifactsByRef[ref];
    }
    else{
      return null;
    }
  }

  Future<void> assignReference(Artifact artifact, int ref) async{
    if(artifactsByRef.containsKey(ref)){
      removeReference(ref: ref);
    }
    artifactsByRef[ref] = artifact;
    artifact.ref = ref;
    if (Storage.appState != null) {
      await Storage.appState!.writeArtifact(artifact);
    }
  }
  Future<void> removeReference({Artifact? artifact, int? ref}) async{
    Artifact? changedArtifact;
    if(artifact != null && artifactsByRef.containsKey(artifact.ref)){
      artifactsByRef.remove(artifact.ref);
      artifact.ref = null;
      changedArtifact = artifact;
    }
    else if(ref != null && artifactsByRef.containsKey(ref)){
      changedArtifact = artifactsByRef[ref];
      changedArtifact!.ref = null;
      artifactsByRef.remove(ref);
    }
    if (changedArtifact != null && Storage.appState != null) {
      await Storage.appState!.writeArtifact(changedArtifact);
    }
  }

  Future<void> editTitle(Artifact artifact, String title) async{
    if(artifacts[title] != null){
      return;
    }
    await Storage.appState!.removeArtifact(artifact);
    roomOfArtifact(artifact.name)?.artifacts.remove(artifact.name);
    roomOfArtifact(artifact.name)?.artifacts.add(title);
    artifacts.remove(artifact.name);
    artifact.name = title;
    artifacts[title] = artifact;
    await Storage.appState!.writeArtifact(artifact);
  }

  Future<void> editDescription(Artifact artifact, String desc) async{
    artifact.description = desc;
    await Storage.appState!.writeArtifact(artifact);
  }

  Future<void> editRoomTitle(Room room, String title) async{ //replaces old room entirely
    if(room.name == title){
      return;
    }
    List<Artifact> artifactsToChange = artifactsOfRoom(room.name);
    Room? newRoom;
    if(!rooms.keys.contains(title)){
      newRoom = createRoom(title);
    }
    else{
      newRoom = rooms[title];
    }
    newRoom!.index = room.index;

    for (Artifact a in artifactsToChange){
      await Storage.appState!.removeArtifact(a);
      a.room = title;
      newRoom!.artifacts.add(a.name);
      await Storage.appState!.writeArtifact(a, oldRoom: room.name);
    }
    rooms.remove(room.name);
  }

  Future<void> swapRoomIndex(Room roomA, Room roomB) async{
    int temp = roomA.index ?? 0;
    roomA.index = roomB.index ?? 0;
    roomB.index = temp;
    await Storage.appState!.updateRoom(roomA);
    await Storage.appState!.updateRoom(roomB);
  }

  Future<void> deleteArtifact(Artifact artifact) async{
    artifacts.remove(artifact.name);
    artifact.removeFrom(artifact.room);
    await removeReference(artifact: artifact);
    await Storage.appState!.removeArtifact(artifact);
  }

  // void dumpLocal(){
  //   Storage.appState!.dumpLocalData(this);
  // }

  void addAdmin(String email){
    Storage.appState!.addAdmin(email);
  }

  void dumpTestData(){
    rooms = {};
    artifacts = {};
    print("dumped data!");
    createArtifact("Painting", "Painted with oil and acrylic", "Foyer");
    createArtifact("Painting 2", "Painted with tempera", "Foyer");
    createArtifact("Model Train", "Diorama of figures and landscape", "Train Room");
    createArtifact("Student Desk", "Used for classwork", "Classroom");
    createArtifact("Student Chair", "Mass-produced historic chair", "Classroom");
    createArtifact("Chalkboard", "Home to many cool S depictions", "Classroom");
  }
}