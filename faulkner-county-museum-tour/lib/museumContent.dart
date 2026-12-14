/// Starting tour content, written from the Faulkner County Museum Docent Handbook
/// (Feb 2024). Exhibits are listed front to back, the same order as the handbook.
/// The room groupings are ours, so museum staff can rename or reorder them in the app.
///
/// Loaded into Firestore with the "Load museum content" button on the
/// moderator screen (ApplicationState.loadMuseumContent).
/// Photos: assets/images/<exhibit number>.jpg and assets/images/<room name>.jpg

class ContentArtifact {
  const ContentArtifact(this.ref, this.name, this.description);
  final int ref;
  final String name;
  final String description;
}

class ContentRoom {
  const ContentRoom(this.name, this.artifacts);
  final String name;
  final List<ContentArtifact> artifacts;
}

const List<ContentRoom> museumContent = [
  ContentRoom('Early Conway', [
    ContentArtifact(1001, 'Cadron Settlement',
        'Where Cadron Creek meets the Arkansas River, about 35 families once lived in an early settlement. '
        'Settler and trader John McElmurry helped plat the town and built a blockhouse that served as a fort, along with a tavern and a fur-trading business. '
        'Cadron was considered for territorial capital and county seat but lost those bids. A replica blockhouse now stands in Cadron Settlement Park, created in 1976.'),
    ContentArtifact(1002, 'A Train Town',
        'Conway Station was the first major community on the Little Rock-Fort Smith Railroad after Argenta (North Little Rock). '
        'Col. Asa P. Robinson, who worked for the railroad, laid out the first plan for Conway. '
        'A new depot was built in 1913, and passenger service continued until 1960. This exhibit also holds part of the museum\'s hand tool collection.'),
    ContentArtifact(1003, 'The Beginning of Dairy Farming',
        'After World War II, as cotton farming declined, many Faulkner County farmers began raising cattle for meat and milk. '
        'The Faulkner Cream Station became the Faulkner County Dairy Company, which processed local milk and later added ice cream. '
        'It was bought by Swift and Company in 1936 and by Dean Foods in 1952.'),
    ContentArtifact(1004, '"Carpenter from Conway": Gov. George Donaghey',
        'George Donaghey, governor of Arkansas from 1909 to 1913, was a carpenter in Conway before he became governor. '
        'He built the Bank of Conway, the second Faulkner County Courthouse, and oversaw buildings at all three of Conway\'s colleges. '
        'He helped bring Arkansas State Normal School (now UCA) to Conway in 1907.'),
    ContentArtifact(1005, 'A Tale of Three Courthouses',
        'The first Faulkner County Courthouse was built in 1878 and destroyed by fire in 1890. '
        'In 1893, a young George Donaghey built the second, a Romanesque Revival courthouse that served for nearly 45 years. '
        'Its marble porch pillar now sits by the Robinson entrance.'),
  ]),
  ContentRoom('Courthouse Square', [
    ContentArtifact(2001, 'Faulkner County Courthouse',
        'The current courthouse was built in 1936 and designed by Wittenberg and Deloney of Little Rock. '
        'The four-story Colonial Revival building mixes in Art Deco details popular for 1930s public buildings. '
        'Its third floor once held the jail, and it was listed on the National Register of Historic Places in 1995.'),
    ContentArtifact(2002, 'From Jail to Library to Museum',
        'This building was the county jail from 1896 to 1935, with prisoners upstairs and the jailer\'s family on the ground floor. '
        'In 1938 the WPA renovated it into the Faulkner-Van Buren Library, and in 1997 it became the Faulkner County Museum. '
        'It was placed on the National Register of Historic Places in 1978.'),
    ContentArtifact(2003, 'Log Cabin Democrat Front Pages',
        'The Log Cabin Democrat has recorded Faulkner County\'s history for over 120 years. '
        'These framed front pages once circled the newspaper\'s lobby, and the museum has 23 of these big-headline stories on display around the building.'),
    ContentArtifact(2004, 'Quilt Collection',
        'These are a sampling of the roughly 300 quilts in the museum\'s collection. '
        'A different quilt is rotated onto the wall every month or so, and the exhibit shares more about the craft of quilting.'),
    ContentArtifact(2005, 'Construction and Manufacturing',
        'These four cases highlight businesses that grew in Faulkner County from the 1950s to the 1970s: '
        'Ward Blacksmith Shop (which led to Ward Bus and Acxiom), Faulkner Dairy, Nabholz Construction, International Shoe Company, and Virco Manufacturing.'),
    ContentArtifact(2006, 'The Fiddler\'s Tree',
        'When Asa Robinson deeded the land for the courthouse, he asked that the trees not be cut. '
        'This piece comes from one of those old Courthouse Square trees, called the "Fiddler\'s Tree" because local musicians often sat under it to play.'),
    ContentArtifact(2007, 'Springfield Bridge',
        'This iron bowstring arch truss bridge once carried the Springfield-Des Arc Road over North Cadron Creek. '
        'It is the oldest bridge of its kind. In 2016 it was moved to Beaverfork Lake and restored in 2017, with help from the Faulkner County Historical Society.'),
  ]),
  ContentRoom('Community Life', [
    ContentArtifact(3001, 'The Dickerson Clinic',
        'Early Faulkner County doctors made house calls, carrying tools in one bag and medicines in the other. '
        'This office is similar to that of Dr. George D. Dickerson, with shelves of medicines, medical books, an examination table, a wheelchair, and a dental chair. '
        'Conway Memorial Hospital was established in 1925.'),
    ContentArtifact(3002, 'Sports History',
        'Faulkner County has been home to many accomplished athletes. '
        'This case holds memorabilia from Scottie Pippen of the Chicago Bulls, Super Bowl champion Monte Coleman, Peyton Hillis, and many UCA, Hendrix, and local high school players and coaches.'),
    ContentArtifact(3003, 'Victorian Bedroom',
        'A typical 19th-century bedroom had no electricity, heating, or running water. '
        'Quilts and a bedwarmer filled with hot coals kept the bed warm, and a washstand with a bowl and pitcher was used for washing. '
        'The baby bed here was built by George Donaghey.'),
    ContentArtifact(3004, 'Hotel Bachelor Fire and Titan II Missiles',
        'On New Year\'s Eve 1962, the Hotel Bachelor burned. Workers building the nearby Titan II missile sites had stayed there during the week. '
        'In the early 1960s a circle of Titan II missiles was installed around central Arkansas; after an explosion at Damascus, the silos were filled with concrete.'),
    ContentArtifact(3005, 'Toad Suck Ferry',
        'A ferry has crossed the Arkansas River between Faulkner and Perry counties at Toad Suck since the early 19th century. '
        'Local blacksmith Dave Ward built the ferry used in the mid-20th century. After years on Bull Shoals Lake, it returned home and is now on display at Old Ferry Landing Park.'),
  ]),
  ContentRoom('Faith and Learning', [
    ContentArtifact(4001, 'Growing Churches in Faulkner County',
        'This three-case exhibit covers the founding of the Greenbrier Baptist Association, creek baptisms, camp meetings, and church camps. '
        'It also traces area churches such as First Baptist, First Methodist, Cumberland Presbyterian, and St. Joseph Catholic Parish.'),
    ContentArtifact(4002, 'Conway: City of Colleges',
        'Conway is home to three colleges: Central Baptist College, the University of Central Arkansas, and Hendrix College. '
        'Each case shares the history of one college along with memorabilia and photos.'),
    ContentArtifact(4003, 'The Log Cabin Democrat',
        'The Log Cabin Democrat came from two papers, the Conway Log Cabin (1879) and the Conway Democrat (1881), which joined after a fire in 1900. '
        'The exhibit includes Frank Robins III\'s desk, an old typewriter, a rotary phone, and a newspaper box.'),
    ContentArtifact(4004, 'Soda Fountains, Diners, and Drive-Ins',
        'Greeson\'s Drug in the Halter Building was one of Conway\'s most memorable soda fountains. '
        'As cars took to the highways, drive-ins like Mugs, Stormy\'s, Dan-Dee-Dog, and Dog-N-Suds popped up, and diners like Bob\'s Grill and the Co-ed Cafe became gathering places.'),
    ContentArtifact(4005, '1920s Kitchen',
        'A typical 1920s kitchen had a wood-burning stove, an ice box, a Hoosier cabinet, and a large sink for washing dishes. '
        'This sink came from the Bahner house on Robinson Avenue, and the kitchen table was the center of much family activity.'),
    ContentArtifact(4006, 'Going to the Movies',
        'The Grand Theater on Oak Street held live productions before movies. '
        'The Conway Theater opened on Front Street in 1922 with red plush seats.'),
  ]),
  ContentRoom('Everyday Life', [
    ContentArtifact(5001, 'Fred Wilson Native American Artifact Collection',
        'These cabinets hold arrowheads and other objects collected by Fred Wilson, a local mail carrier. '
        'Farmers often found them while hoeing their fields and left them in their mailboxes for him. '
        'The portraits are of James Sevier Conway, Arkansas\'s first governor and the city\'s namesake.'),
    ContentArtifact(5002, 'Library',
        'This tribute to the Faulkner-Van Buren Library, which was housed in this building for decades, holds the yearbook collection and reference materials.'),
    ContentArtifact(5003, 'The General Store',
        'General stores carried a little of everything, from food and fabric to kerosene, tools, and basic medicines. '
        'A wood-burning stove kept customers warm in winter, and anything not in stock could be ordered from the Sears catalog and shipped by train.'),
    ContentArtifact(5004, 'Cameras Through the Ages',
        'This glass case shows examples of the cameras and flashes used as photography developed over the years.'),
    ContentArtifact(5005, 'The Parlor',
        'This pump organ was a wedding gift to Joe and Maude Riffle around 1895. Organs were usually kept in the parlor, where guests were seated. '
        'The portrait of "Aunt Mandy" Harlan was painted by UCA artist Gene Hatfield.'),
    ContentArtifact(5006, 'The Schoolhouse',
        'One-room schoolhouses were built so children would not have to walk much more than a mile to school. '
        'Students learned to read with McGuffey Readers and wrote on small chalkboards. The exhibit includes a desk from the Acklin Gap School.'),
    ContentArtifact(5007, 'Wash Day',
        'Wash day was a long day for the women of the family. Clothes were scrubbed on a washboard in a big pot of hot water, hung on the line to dry, and then ironed with heavy cast irons.'),
    ContentArtifact(5008, 'Freight Train Treasures and Local Manufacturing',
        'Settlers shipped household goods and farm tools by rail and picked them up at the depot. '
        'This exhibit shows plows, seeders, and an apple press, along with machines from M.E. Dow & Sons Machine Shop, which moved to Conway in 1926.'),
  ]),
  ContentRoom('Greathouse Cabin', [
    ContentArtifact(6001, 'Greathouse Cabin',
        'This cabin was built of hand-hewn cypress logs east of Conway and was once a stop on the Butterfield Trail. '
        'Its two rooms are separated by a "dog trot." It was given to the Faulkner County Historical Society in 1962 and reassembled on the Courthouse grounds in 1966.'),
    ContentArtifact(6002, 'The North Pen',
        'The north room was the more formal area, where guests gathered for a meal. '
        'It has a pantry by the fireplace, a spinning wheel and loom, a baby cradle, and a portrait of Elizabeth Magness Greathouse Hardin.'),
    ContentArtifact(6003, 'The South Pen',
        'The south room has a fireplace with a pump organ beside it. '
        'The bed has a straw tick mattress with a trundle bed underneath, and quilts were layered on the beds or stored in the wardrobe.'),
  ]),
];