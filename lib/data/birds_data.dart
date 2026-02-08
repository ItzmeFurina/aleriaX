// Centralized bird data for BirdGalleryScreen and BirdDetailScreen
const List<Map<String, dynamic>> kBirds = [
  {
    "name": "Philippine Eagle-Owl",
    "scientific": "Ketupa philippensis",
    "images": [
      "assets/birds/phOwl.jpg", 
      "assets/birds/phOwl.jpg", // Dagdag na image paths dito
    ],
    "sound": "sounds/eagle_owl.mp3",
    "about": "The Philippine eagle-owl (Ketupa philippensis) is the largest owl in the Philippines and is considered a vulnerable species. It is endemic to the country and is found in lowland forests across Luzon, Samar, Bohol, Leyte, and Mindanao.",
    "habitat": "The Philippine eagle-owl inhabits forest edges near streams. It usually rests in trees during the day and hunts small vertebrates at dusk. Although the largest owl in the Philippines, it is among the smallest in the genus Ketupa.",
    "description": "This owl has warm brown feathers with darker markings and a lighter belly. It has yellow eyes and tufted ears, closely resembling the buffy fish-owl. Females are slightly larger than males.",
    "behavior": "Little is known due to its secretive nature. Its strong feet suggest that it feeds on small mammals and birds. It lays one egg per clutch, with an incubation period of about 35 days.",
    "conservation": "The species is listed as Vulnerable with an estimated population of 2,500 to 10,000 mature individuals. Its population is declining due to illegal logging, habitat conversion, mining, and wildlife trade.",
    "status": "Vulnerable",
    "family": "Strigidae"
  },
  {
    "name": "Philippine Falconet",
    "scientific": "Microhierax erythrogenys",
    "images": [
      "assets/birds/falcon.jpg",
      "assets/birds/falcon_2.jpg",
    ],
    "sound": "sounds/falconet.mp3",
    "about": "The Philippine Falconet is one of the smallest birds of prey in the world. It is found only in the Philippines, usually near forest edges where it hunts flying insects. It nests in old woodpecker holes.",
    "habitat": "The Philippine Falconet lives in tropical lowland forests. It can be found in Luzon, Mindoro, Negros, Bohol, Catanduanes, Samar, Leyte, and Mindanao. It often perches on tall branches.",
    "description": "Black upper body and white face and neck area. The belly is pale buff. Females are larger and have all-black underwings.",
    "diet": "Mainly insects such as dragonflies, bees, butterflies, grasshoppers, and beetles. Hunts by chasing fast-moving prey in flight.",
    "status": "Least Concern",
    "family": "Falconidae"
  },
  {
    "name": "Philippine Fairy-Bluebird",
    "scientific": "Irena cyanogastra",
    "images": [
      "assets/birds/Fairy-bluebird.jpg",
      "assets/birds/Fairy-bluebird_2.jpg",
    ],
    "sound": "sounds/fairybluebird.mp3",
    "about": "Endemic bird known as the 'tigmamanukan' in Tagalog mythology. It is believed to be a messenger of Bathala, the supreme creator god.",
    "habitat": "Found in tropical moist lowland and montane forests, up to 1,500 meters above sea level. Prefers primary and secondary forests.",
    "description": "Medium to fairly large bird. Black face, chest, and wing edges, with blackish-blue body, pale blue crown stripe, wing patch, rump, and outer tail. Bright red eyes.",
    "cultural": "Legends say it guides humans, signaling whether to proceed or stop a journey based on its flight direction. It is considered sacred to the Tagalog people.",
    "status": "Near Threatened",
    "family": "Irenidae"
  },
  {
    "name": "Philippine Hawk-Cuckoo",
    "scientific": "Hierococcyx pectoralis",
    "images": [
      "assets/birds/hawk-cuckoo.webp",
      "assets/birds/hawk-cuckoo_2.webp",
    ],
    "sound": "sounds/hawk_cuckoo.mp3",
    "about": "A bird that closely mimics the appearance of a hawk to avoid predators. It is known for its high-pitched call.",
    "habitat": "Forests and edge habitats. Often heard but difficult to see due to its camouflage.",
    "description": "Greyish-brown upperparts with a streaked breast that resembles the pattern of small hawks.",
    "status": "Least Concern",
    "family": "Cuculidae"
  },
  {
    "name": "Philippine Trogon",
    "scientific": "Harpactes ardens",
    "images": [
      "assets/birds/Trogon.jpg",
      "assets/birds/Trogon_2.jpg",
    ],
    "sound": "sounds/trogon.mp3",
    "about": "One of the most colorful birds in the Philippines. It is often associated with the mythical Ibong Adarna.",
    "habitat": "Deep primary forests. They are shy birds that sit motionless for long periods.",
    "description": "Males have a brilliant rose-red breast and pink head. Females are mostly brown with a yellow-orange belly.",
    "status": "Least Concern",
    "family": "Trogonidae"
  },
  {
    "name": "Philippine Pygmy Woodpecker",
    "scientific": "Yungipicus maculatus",
    "images": [
      "assets/birds/woodpecker.jpg",
      "assets/birds/woodpecker_2.jpg",
    ],
    "sound": "sounds/woodpecker.mp3",
    "about": "A very small woodpecker endemic to the Philippines. It is frequently seen in mixed-species feeding flocks.",
    "habitat": "Found in forests, plantations, and even gardens with enough trees.",
    "description": "Small bird with black and white barred back. Males have a tiny red spot on the back of the head.",
    "status": "Least Concern",
    "family": "Picidae"
  },
];