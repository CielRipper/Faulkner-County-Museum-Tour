import 'dart:async';

import 'package:faulkner_county_museum_tour/objects/artifact.dart';
import 'package:faulkner_county_museum_tour/objects/room.dart';
import 'package:firebase_auth/firebase_auth.dart'
    hide EmailAuthProvider, PhoneAuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'storage.dart';
import 'museumContent.dart';


class ApplicationState extends ChangeNotifier{
  ApplicationState(){
    future = completedLoad.future;
    unawaited(init());
  }

  bool _loggedIn = false;
  bool get loggedIn => _loggedIn;

  bool isAdmin = false;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _artifactSubscription;

  bool _disposed = false;
  Completer<void> completedLoad = Completer();
  late Future<void> future;
  void Function()? callback;

  Future<void> init() async {
    try {

      //FirebaseUIAuth.configureProviders([EmailAuthProvider()]);
      _authSubscription = FirebaseAuth.instance.userChanges().listen(
        (user) async {
          _loggedIn = user != null;
          Storage.data.loggedIn = loggedIn;
          if(_loggedIn) {
            Storage.data.currentUserID = user!.uid;
            final account = await FirebaseFirestore.instance.collection('accounts').doc(user.email?.toLowerCase()).get();
            isAdmin = account.data()?['admin'] == true;
            Storage.data.isAdmin = isAdmin;
          } else {
            Storage.data.currentUserID = null;
            isAdmin = false;
            Storage.data.isAdmin = false;
          }
          notifyListeners();
        },
        onError: (Object error, StackTrace stackTrace) {
          _reportError('Authentication', error, stackTrace);
        },
      );

        _artifactSubscription = FirebaseFirestore.instance
          .collection('rooms')
          .snapshots()
          .listen(
            (snapshot) {
              try {
                final tempArtifacts = <String, Artifact>{};
                final tempArtifactsByRef = <int, Artifact>{};
                final tempRooms = <String, Room>{};
                for(final document in snapshot.docs){
                  final data = document.data();
                  final tempRoom = Room(name: document.id);
                  final artifactsData = data['artifacts'];
                  tempRoom.index = data['index'];
                  if(artifactsData is List){
                    for(final artifact in artifactsData){
                      if(artifact is Map){
                        final artifactName = artifact['name'];
                        final artifactDescription = artifact['description'];
                        if(artifactName is String && artifactDescription is String){
                          final tempArtifact = Artifact(
                            description: artifactDescription,
                            name: artifactName,
                            room: document.id,
                          );
                          tempArtifacts[tempArtifact.name] = tempArtifact;
                          final reference = artifact['reference'];
                          if(reference is int && reference >= 0){
                            tempArtifactsByRef[reference] = tempArtifact;
                            tempArtifact.ref = reference;
                            tempArtifact.important = artifact['important'] == true;
                          }
                          final index = artifact['index'];
                          final insertIndex = index is int && index >= 0
                              ? (index > tempRoom.artifacts.length
                                  ? tempRoom.artifacts.length
                                  : index)
                              : tempRoom.artifacts.length;
                          tempRoom.artifacts.insert(insertIndex, tempArtifact.name);
                        }
                      }
                    }
                  }
                  tempRooms[document.id] = tempRoom;
                }
                Storage.data.artifacts = tempArtifacts;
                Storage.data.artifactsByRef = tempArtifactsByRef;
                Storage.data.rooms = tempRooms;

                notifyListeners();

                if(callback != null) callback!();
              } catch (error, stackTrace) {
                _reportError('Storage writing failed', error, stackTrace);
              }
            },
            onError: (Object error, StackTrace stackTrace){
              _reportError('Storage writing failed', error, stackTrace);
            }
          );
    } catch (error, stackTrace) {
      _reportError('Firebase initialization', error, stackTrace);
    } finally {
      if (!completedLoad.isCompleted) {
        completedLoad.complete();
      }
    }

  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_authSubscription?.cancel() ?? Future<void>.value());
    unawaited(_artifactSubscription?.cancel() ?? Future<void>.value());
    super.dispose();
  }

  Future<void> _requireAdmin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseException(
        plugin: 'firebase_auth',
        code: 'unauthenticated',
        message: 'Sign in required',
      );
    }
    final accountStatus = await FirebaseFirestore.instance.collection('accounts').doc(user.email).get();
    if (accountStatus.data()?['admin'] != true) {
      throw FirebaseException(
        plugin: 'firebase_auth',
        code: 'permission-denied',
        message: 'Admin access required',
      );
    }
  }
  

  Future<void> addAdmin(String email) async{
    await FirebaseFirestore.instance.collection('accounts').doc(email).set({
      'admin' : true,
    }, SetOptions(merge: true));
  }

  /// Saves [artifact] into its room's document.
  /// [oldRoom]: the room it's moving out of, if it moved.
  /// [oldName]: its name before a rename, so the entry is replaced in place.
  Future<void> writeArtifact(Artifact artifact, {String? oldRoom, String? oldName}) async {
    await _requireAdmin();
    final roomsCollection = FirebaseFirestore.instance.collection('rooms');
    final roomDoc = roomsCollection.doc(artifact.room);
    final moving = oldRoom != null && oldRoom != artifact.room;
    final oldRoomDoc = moving ? roomsCollection.doc(oldRoom) : null;
    final lookupName = oldName ?? artifact.name;

    List<Map<String, dynamic>> artifactList(DocumentSnapshot<Map<String, dynamic>> snapshot) {
      final existing = snapshot.data()?['artifacts'];
      return existing is Iterable
          ? List<Map<String, dynamic>>.from(
              existing.map((item) => Map<String, dynamic>.from(item as Map)),
            )
          : <Map<String, dynamic>>[];
    }

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      // Firestore transactions need every read done before any write
      final snapshot = await transaction.get(roomDoc);
      final oldSnapshot = oldRoomDoc == null ? null : await transaction.get(oldRoomDoc);

      // take it out of the old room (delete the old room if it's now empty)
      if (oldRoomDoc != null && oldSnapshot != null) {
        final oldArtifacts = artifactList(oldSnapshot);
        oldArtifacts.removeWhere((item) => item['name'] == lookupName);
        if (oldArtifacts.isNotEmpty) {
          transaction.set(oldRoomDoc, {'artifacts': oldArtifacts}, SetOptions(merge: true));
        } else {
          transaction.delete(oldRoomDoc);
        }
      }

      final artifacts = artifactList(snapshot);
      final existingIndex = artifacts.indexWhere((item) => item['name'] == lookupName);
      final localIndex = Storage.data.roomOfArtifact(artifact.name)?.artifacts.indexOf(artifact.name);

      final updatedArtifact = <String, dynamic>{
        'description': artifact.description,
        'name': artifact.name,
        'reference': artifact.ref ?? -1,
        'important': artifact.important,
        'index': (localIndex != null && localIndex >= 0)
            ? localIndex
            : (existingIndex == -1 ? artifacts.length : existingIndex),
      };

      if (existingIndex == -1) {
        artifacts.add(updatedArtifact);
      } else {
        artifacts[existingIndex] = updatedArtifact;
      }

      // keep the room's tour position (local copy can be briefly out of date)
      final roomIndex = Storage.data.rooms[artifact.room]?.index ??
          snapshot.data()?['index'] ??
          0;

      transaction.set(
        roomDoc,
        {'artifacts': artifacts, 'index': roomIndex},
        SetOptions(merge: true),
      );
    });
  }

  /// Renames a room by copying its document to the new name and deleting the old one,
  /// all in one transaction so nothing gets lost halfway.
  Future<void> renameRoom(String oldName, String newName) async {
    await _requireAdmin();
    final roomsCollection = FirebaseFirestore.instance.collection('rooms');
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final oldSnapshot = await transaction.get(roomsCollection.doc(oldName));
      final data = oldSnapshot.data();
      if (data == null) {
        throw Exception('room $oldName was not found');
      }
      transaction.set(roomsCollection.doc(newName), data);
      transaction.delete(roomsCollection.doc(oldName));
    });
  }

  Future<void> removeArtifact(Artifact artifact) async{
    await _requireAdmin();
    final roomDoc = FirebaseFirestore.instance.collection('rooms').doc(artifact.room);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomDoc);
      final existing = snapshot.data()?['artifacts'];
      final artifacts = existing is Iterable
      ? List<Map<String, dynamic>>.from(
          existing.map((item) => Map<String, dynamic>.from(item as Map))
        )
        : <Map<String, dynamic>>[];
      artifacts.removeWhere((element) => element['name'] == artifact.name,);
      transaction.set(
        roomDoc,
        {
          'artifacts': artifacts,
          'index': Storage.data.rooms[artifact.room]?.index ??
              snapshot.data()?['index'] ??
              0
        }
      );
    });
  }
  Future<void> updateRoom(Room room) async{
    await _requireAdmin();
    final roomDoc = FirebaseFirestore.instance.collection('rooms').doc(room.name);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomDoc);
      final existing = snapshot.data()?['artifacts'];
      final artifacts = existing is Iterable
      ? List<Map<String, dynamic>>.from(
          existing.map((item) => Map<String, dynamic>.from(item as Map))
        )
        : <Map<String, dynamic>>[];
      transaction.set(
        roomDoc,
        {
          'artifacts': artifacts,
          // use the passed-in room's index: a Firestore update can replace
          // Storage.data.rooms mid-swap and undo the new index
          'index': room.index ?? 0
        }
      );
    });
  }

  /// Deletes a room and every artifact inside it (they're stored in the room's document).
  Future<void> deleteRoom(String roomName) async {
    await _requireAdmin();
    await FirebaseFirestore.instance.collection('rooms').doc(roomName).delete();
  }

  /// Replaces every room in Firestore with the museum's starting content
  /// (lib/museumContent.dart). One batch, so it all saves or nothing does.
  Future<void> loadMuseumContent() async {
    await _requireAdmin();
    final roomsCollection = FirebaseFirestore.instance.collection('rooms');
    final existing = await roomsCollection.get();
    final newNames = museumContent.map((room) => room.name).toSet();
    final batch = FirebaseFirestore.instance.batch();

    // remove old rooms that aren't part of the new content
    for (final doc in existing.docs) {
      if (!newNames.contains(doc.id)) batch.delete(doc.reference);
    }

    for (int r = 0; r < museumContent.length; r++) {
      final room = museumContent[r];
      batch.set(roomsCollection.doc(room.name), {
        'index': r,
        'artifacts': [
          for (int a = 0; a < room.artifacts.length; a++)
            {
              'name': room.artifacts[a].name,
              'description': room.artifacts[a].description,
              'reference': room.artifacts[a].ref,
              'index': a,
            },
        ],
      });
    }
    await batch.commit();
  }

  Future<void> clearCollection(String path) async {
    await _requireAdmin();
    final instance = FirebaseFirestore.instance;
    final batch = instance.batch();
    var snapshots = await instance.collection(path).get();
    
    for (var doc in snapshots.docs) {
      batch.delete(doc.reference);
    }
    
    await batch.commit();
  }

  // Future<void> writeAll(Data data) async{
  //   for(Artifact artifact in data.artifacts.values){
  //     await writeArtifact(artifact);
  //   }
  // }

  // Future<void> dumpLocalData(Data data) async{
  //   await clearCollection('rooms');
  //   await writeAll(data);
  // }



  void _reportError(String source, Object error, StackTrace stackTrace) {
    if (_disposed) return;

    final detail = error is FirebaseException
        ? error.message ?? error.code
        : error.toString();
    _errorMessage = '$source: $detail';
    debugPrint('$_errorMessage\n$stackTrace');
    notifyListeners();
  }
}