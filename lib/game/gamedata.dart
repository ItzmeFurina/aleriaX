// quizdb.dart

// ==========================================
// 1. DATA PARA SA QUIZ (Multiple Choice)
// ==========================================
Map<int, Map<String, List<Map<String, dynamic>>>> quizDB = {
  1: {
    "Easy": [
      {
        "question": "What is biodiversity?",
        "choices": ["Variety of life", "Water pollution", "Only plants", "Only animals"],
        "answer": 0
      },
      {
        "question": "Which helps protect species?",
        "choices": ["Deforestation", "Habitat conservation", "Pollution", "Hunting"],
        "answer": 1
      },
    ],
    "Medium": [
      {
        "question": "Why are rainforests biodiverse?",
        "choices": ["Many species live there", "Only rocks", "Few plants", "Frozen climate"],
        "answer": 0
      }
    ],
    "Hard": [
      {
        "question": "Genetic biodiversity is…",
        "choices": ["Gene variation in species", "Species color", "Plant height", "Water levels"],
        "answer": 0
      }
    ]
  },
  2: {
    "Easy": [
      {
        "question": "Which bird is known for its colorful feathers?",
        "choices": ["Parrot", "Crow", "Owl", "Pigeon"],
        "answer": 0
      }
    ]
  }
};

// ==========================================
// 2. DATA PARA SA SORTING GAME (Drag & Drop)
// ==========================================
const Map<int, List<Map<String, String>>> sortingDB = {
  2: [
    {"name": "Philippine Eagle\n(Haring Ibon)", "type": "Endangered"},
    {"name": "Eurasian Tree Sparrow\n(Maya)", "type": "Safe"},
    {"name": "Rufous Hornbill\n(Kalaw)", "type": "Endangered"},
    {"name": "Yellow-vented Bulbul", "type": "Safe"},
    {"name": "Philippine Cockatoo\n(Katala)", "type": "Endangered"},
    {"name": "Zebra Dove\n(Bato-bato)", "type": "Safe"},
  ],
};

// ==========================================
// 3. DATA PARA SA BIRD SPOTTING GAME
// ==========================================
const Map<int, Map<String, dynamic>> birdSpottingDB = {
  0: {
    'asset': 'assets/cockatoo.png', // Malaking image sa dialog
    'map_asset': 'assets/image/birdmasco1.png', // Small sprite sa mapa
    'accepted_answers': ['cockatoo', 'philippine cockatoo', 'katala'],
    'name': 'Philippine Cockatoo',
    'trivia': 'Nai-spot mo ang Philippine Cockatoo!\n\n💡 Fun Fact: Ang Katala ay critically endangered at madalas makita sa Palawan at ilang bahagi ng Mt. Palay-Palay.',
  },
  1: {
    'asset': 'assets/birds/eagle.png', // Malaking image sa dialog
    'map_asset': 'assets/image/birdmasco1.png', // Small sprite sa mapa
    'accepted_answers': ['eagle', 'philippine eagle'],
    'name': 'Philippine Eagle',
    'trivia': 'Great job! 🦅\n\n💡 Fun Fact: Ang Philippine Eagle ay isa sa pinakaendangered na ibon sa mundo at simbolo ng pag-aalaga sa kalikasan.',
  },
  // Magdagdag ka pa dito at awtomatiko itong idadagdag sa laro!
};

// ==========================================
// 4. DATA PARA SA LITTER TRIVIA
// ==========================================
const Map<int, Map<String, dynamic>> litterTriviaDB = {
  0: {
    'question': 'Gaano katagal bago matunaw ang isang plastic bottle sa kalikasan?',
    'choices': ['1 Taon', '400+ Taon'],
    'correct_answer': 1,
  },
  1: {
    'question': 'Ilan ang taon na tumatagal bago mabigyan ng form ang isang aluminum can?',
    'choices': ['50 Taon', '200+ Taon'],
    'correct_answer': 1,
  },
  2: {
    'question': 'Paano ko maiiwanan ang aking plastic bag para sa kalikasan?',
    'choices': ['Ibukas sa dagat', 'Iwanan sa basurahan'],
    'correct_answer': 1,
  },
  3: {
    'question': 'Gaano katagal bago nabubulot ang papel?',
    'choices': ['3-6 na buwan', '10 taon'],
    'correct_answer': 0,
  },
  4: {
    'question': 'Ilang percent ng ocean pollution ay nanggagaling sa plastic?',
    'choices': ['5-10%', '80%'],
    'correct_answer': 1,
  },
};

// ==========================================
// HELPER FUNCTIONS
// ==========================================
Map<String, dynamic>? getBirdData(int index) {
  return birdSpottingDB[index];
}

Map<String, dynamic>? getLitterData(int index) {
  return litterTriviaDB[index];
}

int getTotalBirds() => birdSpottingDB.length;
int getTotalLitterTrivia() => litterTriviaDB.length;