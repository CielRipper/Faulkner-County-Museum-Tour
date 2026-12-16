# Faulkner County Museum Tour

A self-guided tour app for the Faulkner County Museum in Conway, Arkansas, built with Flutter and Firebase. Visitors browse the museum room by room or type the number on an exhibit sign to jump straight to it. Museum staff can sign in and edit the tour from inside the app.

Built for CSCI 352 (Mobile Software Development) at Hendrix College, in partnership with Ree Walker, President of the Faulkner County Historical Society.

## Features

**For visitors**

- **Room-by-room tour.** Six rooms, in the order you walk through the museum, each with a photo.
- **Exhibit pages.** Every exhibit has a photo, its exhibit number and a short write-up taken from the museum's docent handbook.
- **Museum highlights.** Key exhibits are marked with a star so visitors don't miss them.
- **Keypad lookup.** Type the 4-digit number from an exhibit sign to open that exhibit.
- **Guided flow.** Next and back arrows step through the exhibits, and a "Now entering" card appears when you reach the next room.
- **Info page.** How the tour works, the museum's history and mission, and its address and contact details.
- No account needed to take the tour.

**For moderators (museum staff)**

- Sign in from the shield icon on any main screen.
- Add, rename, reorder and delete rooms.
- Add, edit and delete exhibits, including the name, description, exhibit number and highlight star.
- Exhibit numbers are checked so each one is 4 digits and unique.
- Deleting a room or exhibit asks for confirmation first.
- Give another staff member moderator access by email.
- Load the full museum tour content in one step.

Changes are saved to Firestore and show up for every visitor right away.

## Screenshots

### Visitor

<table>
<tr>
<td align="center"><img src="screenshots/infointroscreentop.png" width="180" alt="Info and welcome"><br><sub>Info and welcome</sub></td>
<td align="center"><img src="screenshots/userroomscreen.png" width="180" alt="Rooms in tour order"><br><sub>Rooms in tour order</sub></td>
<td align="center"><img src="screenshots/userartifactscreen.png" width="180" alt="Exhibits in a room"><br><sub>Exhibits in a room</sub></td>
<td align="center"><img src="screenshots/userartifactpopup.png" width="180" alt="Exhibit details"><br><sub>Exhibit details</sub></td>
</tr>
<tr>
<td align="center"><img src="screenshots/usernextroompopup.png" width="180" alt="Moving to the next room"><br><sub>Moving to the next room</sub></td>
<td align="center"><img src="screenshots/keypadenteredscreen.png" width="180" alt="Keypad lookup"><br><sub>Keypad lookup</sub></td>
<td align="center"><img src="screenshots/keypadnotfoundscreen.png" width="180" alt="Unknown exhibit number"><br><sub>Unknown exhibit number</sub></td>
</tr>
</table>

### Moderator

<table>
<tr>
<td align="center"><img src="screenshots/modsignedoutscreen.png" width="180" alt="Moderator sign-in"><br><sub>Moderator sign-in</sub></td>
<td align="center"><img src="screenshots/modroomscreen.png" width="180" alt="Room controls"><br><sub>Room controls</sub></td>
<td align="center"><img src="screenshots/modartifactpopup.png" width="180" alt="Exhibit edit and delete"><br><sub>Exhibit edit and delete</sub></td>
<td align="center"><img src="screenshots/modeditartifactpopup.png" width="180" alt="Editing an exhibit"><br><sub>Editing an exhibit</sub></td>
</tr>
<tr>
<td align="center"><img src="screenshots/moddeleteroompopup.png" width="180" alt="Delete confirmation"><br><sub>Delete confirmation</sub></td>
</tr>
</table>

More screenshots are in the [`screenshots`](screenshots/) folder.

## Tech stack

- **[Flutter](https://flutter.dev/) / Dart** for the app (tested on Android)
- **Firebase Authentication** for moderator sign-in
- **Cloud Firestore** for rooms and exhibits, synced live
- **[Provider](https://pub.dev/packages/provider)** for app state
- **[Google Fonts](https://pub.dev/packages/google_fonts)**: Arvo for headings and Lora for body text

## Works cited

### Content
- **Faulkner County Museum Docent Handbook.** Source of the exhibit write-ups, room order and exhibit photos.

### General references
- **Flutter documentation**: https://docs.flutter.dev/
- **Dart documentation**: https://dart.dev/guides
- **Firebase documentation**: https://firebase.google.com/docs
- **FlutterFire** (Firebase for Flutter): https://firebase.flutter.dev/
- **pub.dev**, the Dart and Flutter package repository: https://pub.dev/

### Specific resources
- **Firebase codelab, "Get to know Firebase for Flutter"**: https://firebase.google.com/codelabs/firebase-get-to-know-flutter. A reference for connecting Firebase and setting up sign-in.
- **Cloud Firestore, transactions and batched writes**: https://firebase.google.com/docs/firestore/manage-data/transactions. Used for renaming rooms and loading the museum content.
- **Packages:**
  - [firebase_core](https://pub.dev/packages/firebase_core) and [firebase_auth](https://pub.dev/packages/firebase_auth): Firebase setup and moderator sign-in
  - [cloud_firestore](https://pub.dev/packages/cloud_firestore): the room and exhibit database
  - [firebase_ui_auth](https://pub.dev/packages/firebase_ui_auth): sign-in screen widgets
  - [provider](https://pub.dev/packages/provider): app state
  - [google_fonts](https://pub.dev/packages/google_fonts): loading the app's fonts
- **Fonts:** [Arvo](https://fonts.google.com/specimen/Arvo) for headings and [Lora](https://fonts.google.com/specimen/Lora) for body text, from Google Fonts under the SIL Open Font License
- **Icons:** [Material Icons](https://fonts.google.com/icons), included with Flutter

## Limitations

- Photos can't be uploaded from the app yet. New photos are added to the project and the app is rebuilt.
- Deleting a room also deletes all of its exhibits, and this can't be undone.
- **Load museum content** replaces everything in the database with the content in `museumContent.dart`.
- Exhibits can't be moved to a different room yet.
- The phone's back button doesn't step back to the previous exhibit yet.

## Future work

- Uploading photos from the phone camera
- QR codes on exhibit signs
- Location-based room detection
- Moving and reordering exhibits between rooms
- A first-time tutorial popup
- Visitor accounts and badges for finishing the tour
- Making the back button step back through exhibits

## Team

| Name | Role |
|---|---|
| Jaxon Treadwell | Task manager and client contact; UI design, moderator tools and museum content |
| Jack Snell | Backend data structures, Firebase and Firestore, sign-in, unit tests |
| Collin Ussery | Integration testing, beta testing, screens and widgets |

## Acknowledgments

- **Ree Walker** and the **Faulkner County Historical Society**
- **Cindy Beckman**, for her time and help throughout the project, for working with us and sharing the museum's docent handbook
- **Dr. Mark Goadrich**, our professor for CSCI 352 at Hendrix College
- The exhibit write-ups and photos come from the Faulkner County Museum docent handbook, which the museum shared with us for this project.

## License

The code is released under the [MIT License](LICENSE). The museum's content and photos belong to the Faulkner County Museum.

---

## Team Contract

This contract is the governing document for our team. It establishes our structure, procedures, expectations of participation, accountability, and consequences for breach of contract. Any changes to this contract require the unanimous consent of all members.

### Communication

- Our main channel is our Teams group chat. Project-wide decisions and updates go there so everyone sees them.
- Members should respond to messages within **24 hours** on weekdays. If you will be unavailable (sick, traveling, exams), let the team know as early as you can.
- All communication with the client goes through the Client Interfacer, with the rest of the team and professor Dr. Goadrich CC'd on emails.

### Meetings

- We will meet at least **once a week**, in person. Tuesdays and Thursdays before 4 PM are our default times.
- If you can't make a meeting, tell the team beforehand and catch up on what was discussed afterward.
- Client meetings are scheduled around the client's availability first. We try to have everyone attend, but won't hold up a meeting if most of us can make it.

### Decision-Making

- Decisions affecting the project are made by **unanimous consent**. Every member works toward agreement and compromise rather than outvoting each other.
- If we can't reach consensus after discussing it, we will write down the steps we've taken and a proposal for moving forward, then ask the professor to moderate.

### Task Management & Workflow

- Work is tracked with GitHub Issues / Projects. Each task has an owner and a target date.
- No one tries to push directly to `main` for feature work. Use a branch, open a pull request, and have at least one other member review it before merging.
- Write clear commit messages so the history shows who did what.

### Expectations of Participation

Each member agrees to:
- Contribute a fair share of the work across code, testing, design, and documentation.
- Complete assigned tasks by their deadlines, or ask for help / a new deadline **before** the deadline passes.
- Come to meetings prepared and be respectful of everyone's ideas and time.
- Be professional and respectful with the client, who is volunteering their time to work with us.

### Accountability

- At each weekly meeting we review progress on open tasks.
- If someone is falling behind, the team checks in with them first to see what's going on and how we can help.
- Contributions are visible through GitHub commits, pull requests, and issues.

### Conflict Resolution

1. Bring the issue up directly and respectfully with the person involved.
2. If it isn't resolved, discuss it as a full team at the next meeting.
3. If the team still can't agree, contact the professor with what we've tried and a proposed solution.

### Consequences for Breach of Contract

1. **First issue:** a private conversation with the team to understand the problem and agree on a plan to fix it.
2. **Repeated issues:** a written note in the team chat documenting the problem and the agreed plan.
3. **Continued issues:** the team contacts the professor, and peer evaluations will reflect each member's actual contribution.

### Individual Roles & Responsibilities

#### Jaxon Treadwell

At the start of the project, my main roles are Task Manager and Client Interfacer. As Client Interfacer, I'll be our main point of contact with Ree Walker: setting up meetings, sending professional and timely emails, keeping the team and professor CC'd, and making sure we clearly understand what she wants from the app and that she's kept updated on our progress. As Task Manager, I'll keep our GitHub issues and project board organized, break the work into clear tasks with owners and deadlines, and check in at our weekly meetings so nothing falls through the cracks. I'll still help with coding and testing wherever I'm needed. To keep the team experience positive, I'll try to communicate clearly, give everyone a say in decisions, and make sure work is split fairly. If conflicts come up, I'll address them early and directly, listen to everyone's side, and work toward a compromise we all agree on, bringing in the professor only if we truly can't reach consensus.

#### Collin Ussery

I’ll be handling integration testing and organizing our beta test. For integration testing, I'll make sure the different parts of the app work together correctly once they’re connected, like the screens connecting to the backend and data being saved and loaded the way it should. Once the app is far enough along, I’ll manage beta testing keeping track of what breaks or feels off, and reporting it back to the team as GitHub issues. I will also help build the screens/widgets as well as wherever else my help is needed.

#### Jack Snell

I will be writing the backend data structures and the systems that push and pull them to Firebase. This will include a local storage interface that will keep data stored in a practical and convenient way for other team members. This database work will include incorporation of Fireauth and the relevant UI needed to allow users to sign up and login. I will also be writing several unit tests and ensuring that unit tests are written properly and as often as needed.

### Signatures

By committing our name and a date below, we agree to follow this contract.

- Jaxon Treadwell — Date: 10/21/2026
- Collin Ussery — Date: 10/21/2026
- Jack Snell — Date: 10/26/2026