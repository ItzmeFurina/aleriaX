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
      
      // add more questions...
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
  // Pwede ka pa rin maglagay ng quiz sa Module 2 kung gusto mo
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
  // Module 2 Sorting Game Data
  2: [
    {"name": "Philippine Eagle\n(Haring Ibon)", "type": "Endangered"},
    {"name": "Eurasian Tree Sparrow\n(Maya)", "type": "Safe"},
    {"name": "Rufous Hornbill\n(Kalaw)", "type": "Endangered"},
    {"name": "Yellow-vented Bulbul", "type": "Safe"},
    {"name": "Philippine Cockatoo\n(Katala)", "type": "Endangered"},
    {"name": "Zebra Dove\n(Bato-bato)", "type": "Safe"},
  ],
  
  // Halimbawa sa future kung may Sorting Game din sa Module 3
  // 3: [
  //   {"name": "Tamaraw", "type": "Endangered"},
  //   {"name": "Carabao", "type": "Safe"},
  // ],
};