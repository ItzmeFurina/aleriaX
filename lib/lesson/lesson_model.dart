class LessonData {
  final int moduleId;
  final String title;
  final String description;
  final String videoPath;
  final List<String> ecoTips;

  LessonData({
    required this.moduleId,
    required this.title,
    required this.description,
    required this.videoPath,
    required this.ecoTips,
  });
}

// Aleria X - Mt. Palay-Palay DENR Lessons
final List<LessonData> denrLessons = [
  LessonData(
    moduleId: 1,
    title: "Mt. Palay-Palay Overview",
    description:
        "Mt. Palay-Palay is a protected forest area in the Philippines rich with biodiversity. "
        "Located in the Calabarzon region, this mountain sanctuary is home to unique flora and fauna. "
        "It serves as a critical habitat for endemic bird species and provides essential ecosystem services. "
        "Learning about this mountain helps us understand the importance of forest conservation.",
    videoPath: "assets/mp4/kokoro.mp4",
    ecoTips: [
      "Respect wildlife habitats",
      "Avoid littering in protected areas",
      "Stick to marked trails",
      "Do not pick endangered plants",
      "Report environmental violations"
    ],
  ),
  LessonData(
    moduleId: 2,
    title: "What is Biodiversity?",
    description:
        "Biodiversity refers to the variety of all living things on Earth. "
        "It includes plants, animals, fungi, microorganisms, and the ecosystems where they live. "
        "It also covers the differences within species, between species, and between ecosystems. "
        "The richer the biodiversity, the healthier and more stable the environment becomes. "
        "Mt. Palay-Palay is an example of high biodiversity in the Philippines.",
    videoPath: "assets/mp4/kokoro.mp4",
    ecoTips: [
      "Plant native trees",
      "Reduce plastic usage",
      "Support local conservation",
      "Learn about endemic species",
      "Share biodiversity knowledge"
    ],
  ),
  LessonData(
    moduleId: 3,
    title: "Avian Species Conservation",
    description:
        "Learn about the endemic birds of Mt. Palay-Palay and why their conservation is critical. "
        "The mountain is home to several bird species found nowhere else in the world. "
        "These avian species play important roles in seed dispersal and pest control. "
        "Understanding their behavior and habitat needs helps us protect them effectively. "
        "Bird watching is also an eco-friendly activity that supports local communities.",
    videoPath: "assets/mp4/kokoro.mp4",
    ecoTips: [
      "Do not feed wild birds",
      "Keep a safe distance when observing",
      "Report illegal poaching",
      "Support bird sanctuaries",
      "Practice responsible bird watching"
    ],
  ),
];
