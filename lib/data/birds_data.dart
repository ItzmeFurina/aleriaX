// Centralized bird data for BirdGalleryScreen and BirdDetailScreen
const List<Map<String, dynamic>> kBirds = [
  {
    "name": "Philippine Drongo-cuckoo",
    "scientific": "Surniculus	veluntinus chalybaeus",
    "images": [
      "assets/birds/Philippine_Drongo-Cuckoo2.jpg",
      "assets/birds/Philippine_Drongo-Cuckoo.jpg",
      "assets/birds/Philippine_Drongo-Cuckoo-1.jpg", // Dagdag na image paths dito
    ],
    "imageSource": [
      {
        "author": "Francesco Veronesi",
        "platform": "Wikimedia Commons",
        "license": "CC BY-SA 2.0",
      },
      {
        "author": "Forest Botial-Jarvis",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
       
      },
      {
        "author": "Forest Botial-Jarvis",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
        
      }
    ],
    "sound": "sounds/eagle_owl.mp3",
    "about": "bird_0_about",
    "habitat": "bird_0_habitat",
    "description": "bird_0_description",
    "behavior": "bird_0_behavior",
    "conservation": "bird_0_conservation",
    "status": "Least Concern",
    "recencyStatus": "Endemic",
    "family": "Cuculidae",
    "links": [
      {
        "label": "More Info",
        "url": "https://ebird.org/species/pheowl2"
      }
    ],
  },
  {
    "name": "Philippine Falconet",
    "scientific": "Microhierax erythrogenys",
    "images": ["assets/birds/falcon.jpg", "assets/birds/phfalconet1.jpg", "assets/birds/phfalconet2.jpg"],
    "imageSource": [
      {
        "author": "C. Mercado",
        "platform": "iNaturalist",
        "license": "CC BY",
        
      },
      {
        "author": "Forest Botial-Jarvis",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
        
      },
      {
        "author": "Pauline Carmel Joy Eje",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
       
      }
    ],
    "sound": "sounds/falconet.mp3",
    "about": "bird_1_about",
    "habitat": "bird_1_habitat",
    "description": "bird_1_description",
    "behavior": "bird_1_behavior",
    "diet": "bird_1_diet",
    "status": "Least Concern",
    "recencyStatus": "Resident",
    "family": "Falconidae",
    "links": [
      {
        "label": "More Info",
        "url": "https://www.inaturalist.org/taxa/72956-Irena-cyanogastra/browse_photos"
      }
    ],
  },
  {
    "name": "Philippine Fairy-Bluebird",
    "scientific": "Irena cyanogastra",
    "images": [
      "assets/birds/Fairy-bluebird.jpg",
      "assets/birds/phfairybird1.jpg",
      "assets/birds/phfairybird2.jpg"
    ],
    "imageSource": [
      {
        "author": "E. Tuazon",
        "platform": "iNaturalist",
        "license": "CC BY",
       
      },
      {
        "author": "Forest Botial-Jarvis",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
        
      },
      {
        "author": "Forest Botial-Jarvis",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
        
      }
    ],
    "sound": "sounds/fairybluebird.mp3",
    "about": "bird_2_about",
    "habitat": "bird_2_habitat",
    "description": "bird_2_description",
    "behavior": "bird_2_behavior",
    "cultural": "bird_2_cultural",
    "status": "Near Threatened",
    "recencyStatus": "Resident",
    "family": "Irenidae",
    "links": [
      {
        "label": "More Info",
        "url": "https://www.denr.gov.ph/philippine-fairy-bluebird"
      }
    ],
  },
  {
    "name": "Philippine Hawk-Cuckoo",
    "scientific": "Hierococcyx pectoralis",
    "images": [
      "assets/birds/hawk-cuckoo.webp",
      "assets/birds/phgawkcuckoo1.jpeg",
      "assets/birds/phgawkcuckoo2.jpeg"
    ],
    "imageSource": [
      {
        "author": "D. Abad",
        "platform": "iNaturalist",
        "license": "CC BY-NC",
        
      },
      {
        "author": "R. Tan",
        "platform": "iNaturalist",
        "license": "CC BY",
        
      },
      {
        "author": "J. Bacdayan",
        "platform": "iNaturalist",
        "license": "CC BY",
      
      }
    ],
    "sound": "sounds/hawk_cuckoo.mp3",
    "about": "bird_3_about",
    "habitat": "bird_3_habitat",
    "description": "bird_3_description",
    "behavior": "bird_3_behavior",
    "status": "Least Concern",
    "recencyStatus": "Resident",
    "family": "Cuculidae",
    "links": [
      {
        "label": "More Info",
        "url": "https://www.denr.gov.ph/philippine-hawk-cuckoo"
      }
    ],
  },
  {
    "name": "Philippine Trogon",
    "scientific": "Harpactes ardens",
    "images": ["assets/birds/Philippine_Trogon_1.jpg", "assets/birds/phtrogon1.jpeg", "assets/birds/phtrogon2.jpeg"],
    "imageSource": [
      {
        "author": "Ben Costamagna",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
      
      },
      {
        "author": "Forest Botial-Jarvis",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
       
      },
      {
        "author": "Forest Botial-Jarvis",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
       
      }
    ],
    "sound": "sounds/trogon.mp3",
    "about": "bird_4_about",
    "habitat": "bird_4_habitat",
    "description": "bird_4_description",
    "behavior": "bird_4_behavior",
    "status": "Least Concern",
    "recencyStatus": "Endemic",
    "family": "Trogonidae",
    "links": [
      {
        "label": "More Info",
        "url": "https://www.denr.gov.ph/philippine-trogon"
      }
    ],
  },
  {
    "name": "Philippine Pygmy Woodpecker",
    "scientific": "Dendrocopos maculatus",
    "images": ["assets/birds/Philippine_Pygmy_Woodpecker1.jpeg", "assets/birds/phwoodpecker1.jpg", "assets/birds/phwoodpecker2.jpg"],
    "imageSource": [
      {
        "author": "Pauline Carmel Joy Eje",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
      
      },
      {
        "author": "Forest Botial-Jarvis",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
       
      },
      {
        "author": "Forest Botial-Jarvis",
        "platform": "iNaturalist",
        "license": "CC BY 4.0",
       
      }
    ],
    "sound": "sounds/woodpecker.mp3",
    "about": "bird_5_about",
    "habitat": "bird_5_habitat",
    "description": "bird_5_description",
    "behavior": "bird_5_behavior",
    "status": "Least Concern",
    "recencyStatus": "Endemic",
    "family": "Picidae",
    "links": [
      {
        "label": "More Info",
        "url": "https://www.denr.gov.ph/philippine-pygmy-woodpecker"
      }
    ],
  },
];
