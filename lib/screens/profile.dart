import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'auth_screen.dart';
import 'shopScreen.dart'; 
import 'inventoryScreen.dart'; // 🔥 Siguraduhin na gagawin mo itong file na ito
import '../components/language_selector.dart';
import '../data/modules_data.dart';
import '../data/achievementsdata.dart'; 
import '../components/achievementsBadge.dart'; 
import '../services/rewardservice.dart'; 
import '../logic/ranksystem.dart';     

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color denrDarkGreen = Color(0xFF1B5E20);
  static const Color denrPrimaryGreen = Color(0xFF2E7D32);
  static const Color denrAccentGold = Color(0xFFF9A825);
  static const Color denrSoftWhite = Color(0xFFF8FAF8);

  List<dynamic> claimedAchievements = [];

  // 🔥 PERSISTENT RANK UP CHECKER 🔥
  // I-save ang rank sa DB para hindi na mag-popup ulit hangga't 'di nag-le-level up
  Future<void> _checkAndShowRankUp(String calculatedRank, String? savedRank, String uid) async {
    if (savedRank != null && savedRank != calculatedRank) {
      // 1. Update Database agad para hindi mag-loop ang popup
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'currentRank': calculatedRank,
      });

      // 2. Ipakita ang Dialog
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          RankSystem.showRankUpDialog(context, calculatedRank);
        });
      }
    } else if (savedRank == null) {
      // First time user initialization sa DB
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'currentRank': calculatedRank,
      });
    }
  }

  int _parseProgressId(dynamic id) {
    if (id is int) return id;
    if (id is double) return id.toInt();
    if (id is String) return int.tryParse(id) ?? 0;
    return 0;
  }

  int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is num) return value.toInt();
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return _buildGuestView();

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final name = data['username'] ?? 'Eco Guardian';
        final points = _parseInt(data['points']);
        final List<dynamic> progress = data['progress'] ?? [];
        final String? savedRank = data['currentRank']; // Galing sa Firestore
        claimedAchievements = List.from(data['claimedAchievements'] ?? []);

        final int modulesDone = progress.length; 
        bool isModulesAllDone = modulesDone >= kModules.length;

        // Rank calculation base sa modules
        String calculatedRank = RankSystem.calculateRank(modulesDone);

        // 🔥 Trigger Rank Up Dialog kung kailangan
        _checkAndShowRankUp(calculatedRank, savedRank, user.uid);

        return Scaffold(
          backgroundColor: denrSoftWhite,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildDynamicHeader(name),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildShopCard(points, isModulesAllDone, progress), 
                      const SizedBox(height: 12),
                      
                      // 🔥 NEW: INVENTORY / MY REWARDS BUTTON 🔥
                      _buildInventoryButton(context),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          _buildModernStatCard(tr('modules_done'), "$modulesDone/${kModules.length}", Icons.auto_stories, Colors.blue),
                          const SizedBox(width: 15),
                          _buildModernStatCard(tr('rank'), calculatedRank, Icons.workspace_premium, denrAccentGold),
                        ],
                      ),
                      const SizedBox(height: 30),
                      _buildSectionHeader(
                        context,
                        title: tr('achievements'),
                        buttonLabel: tr('view_all'),
                        onPressed: () => _showAchievementsModal(context, modulesDone, progress),
                      ),
                      const SizedBox(height: 12),
                      _buildAchievementHorizontalList(modulesDone, progress),
                      const SizedBox(height: 30),
                      _buildSectionHeader(context, title: tr('learning_progress')),
                      const SizedBox(height: 12),
                      _buildModuleList(progress),
                      const SizedBox(height: 12),
                      _buildAboutUsCard(context),
                      const SizedBox(height: 40),
                      _buildLogoutButton(context),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildInventoryButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()));
        },
        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
        label: Text(tr('my_rewards_qr_codes'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: denrAccentGold,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }


  void _showAchievementsModal(BuildContext context, int modulesDone, List progress) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              const Text("ACHIEVEMENT GALLERY", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: kAchievements.length,
                  itemBuilder: (context, index) {
                    final ach = kAchievements[index];
                    final unlocked = ach.checkUnlock(modulesDone, progress);
                    final claimed = claimedAchievements.contains(ach.id);

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: unlocked ? denrAccentGold.withOpacity(0.1) : Colors.grey[100],
                        child: Icon(ach.icon, color: unlocked ? denrAccentGold : Colors.grey),
                      ),
                      title: Text(ach.title, style: TextStyle(fontWeight: FontWeight.bold, color: unlocked ? Colors.black : Colors.grey)),
                      subtitle: Text("${ach.desc} (+${ach.reward} XP)"),
                      trailing: claimed
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : (unlocked
                              ? ElevatedButton(
                                  onPressed: () => RewardService.claimAchievement(
                                    context: context,
                                    id: ach.id,
                                    reward: ach.reward,
                                    onSuccess: () => setModalState(() {}),
                                  ),
                                  style: ElevatedButton.styleFrom(backgroundColor: denrPrimaryGreen),
                                  child: const Text("CLAIM", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                )
                              : const Icon(Icons.lock_outline, color: Colors.grey)),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementHorizontalList(int modulesDone, List prog) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: kAchievements.take(5).map((ach) {
          return AchievementBadge(
            icon: ach.icon,
            label: ach.title,
            isUnlocked: ach.checkUnlock(modulesDone, prog),
            isClaimed: claimedAchievements.contains(ach.id),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDynamicHeader(String name) {
    return SliverAppBar(
      expandedHeight: 220, pinned: true, backgroundColor: denrDarkGreen,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [denrDarkGreen, denrPrimaryGreen], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Stack(
            children: [
              const Positioned(right: -30, top: -20, child: Icon(Icons.eco, size: 200, color: Colors.white10)),
              Positioned(
                right: 20,
                top: 18,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: LanguageSelector(key: ValueKey(context.locale.languageCode)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 24, bottom: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(radius: 35, backgroundColor: Colors.white, child: Icon(Icons.person, size: 40, color: denrDarkGreen)),
                    const SizedBox(height: 12),
                    Text(name.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                    const Text("DENR BIODIVERSITY GUARDIAN", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShopCard(int points, bool isAllDone, List<dynamic> progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('available_xp_wallet'), style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w800)),
            Text("⚡ $points", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          ]),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => ShopScreen(userXP: points, allModulesCompleted: isAllDone, progress: progress)));
            }, 
            style: ElevatedButton.styleFrom(backgroundColor: denrDarkGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), 
            child: Text(tr('rewards'), style: const TextStyle(color: Colors.white))
          ),
        ],
      ),
    );
  }

  Widget _buildModernStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          Icon(icon, color: color),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
          Text(label, style: TextStyle(fontSize: 10, color: color)),
        ]),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, {required String title, String? buttonLabel, VoidCallback? onPressed}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        if (buttonLabel != null)
          TextButton(onPressed: onPressed, child: Text(buttonLabel, style: const TextStyle(color: denrPrimaryGreen, fontSize: 12, fontWeight: FontWeight.bold))),
      ],
    );
  }

  Widget _buildModuleList(List progress) {
    final completedIds = progress
        .map<int>((m) => _parseProgressId(m is Map ? m['id'] : null))
        .where((id) => id > 0)
        .toList();
    return Column(
      children: kModules.map((m) {
        final id = _parseProgressId(m['id']);
        final isDone = completedIds.contains(id);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDone ? denrPrimaryGreen : Colors.black12)),
          child: Row(children: [
            Icon(isDone ? Icons.check_circle : Icons.lock_outline, color: isDone ? Colors.green : Colors.grey),
            const SizedBox(width: 12),
            Expanded(child: Text(
              m['titleKey'] != null ? tr(m['titleKey'] as String) : (m['title'] as String),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            )),
            if (isDone) const Icon(Icons.check, color: Colors.green),
          ]),
        );
      }).toList(),
    );
  }

  Widget _buildAboutUsCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: denrPrimaryGreen.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        onTap: () => _showAboutUsModal(context),
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: denrPrimaryGreen.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.info_outline, color: denrPrimaryGreen),
          ),
          title: const Text('About Us', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('Learn more about AleriaX'),
          trailing: const Icon(Icons.chevron_right, color: denrPrimaryGreen),
        ),
      ),
    );
  }

  void _showAboutUsModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Image.asset(
                    'assets/cockatoo.png',
                    width: 56,
                    height: 56,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'AleriaX',
                    style: TextStyle(
                      color: denrDarkGreen,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE8F1E8)),
              const SizedBox(height: 18),
              Text(
                tr('about_the_app'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: denrDarkGreen,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr('about_the_app_desc'),
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  color: Colors.black87,
                  height: 1.6,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE8F1E8)),
              const SizedBox(height: 18),
              Text(
                tr('purpose_of_aleriax'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: denrDarkGreen,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr('purpose_of_aleriax_desc'),
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  color: Colors.black87,
                  height: 1.6,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE8F1E8)),
              const SizedBox(height: 18),
              Text(
                tr('target_users'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: denrDarkGreen,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr('target_users_desc'),
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  color: Colors.black87,
                  height: 1.6,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE8F1E8)),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Project Team',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: denrDarkGreen,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTeamMemberCard('Abhidave T. Tan', 'assets/image/abhidave.jpg'),
                  _buildTeamMemberCard('Jelsey Alison T. Pera', 'assets/image/jelsey.jpg'),
                  _buildTeamMemberCard('Adrian Lee G. Bustamante', 'assets/image/adrian.jpg'),
                ],
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE8F1E8)),
              const SizedBox(height: 18),
              const Center(
                child: Text(
                  'Thesis Adviser',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: denrDarkGreen,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: _buildRoleCard('Dr. Ricky Jay Riel', 'assets/image/ricky_jay.jpg'),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE8F1E8)),
              const SizedBox(height: 18),
              const Center(
                child: Text(
                  'Technical Critic',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: denrDarkGreen,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: _buildRoleCard('Dr. Michelle C. Tanega', 'assets/image/michelle.jpg'),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE8F1E8)),
              const SizedBox(height: 18),
              const Text(
                'Beneficiary',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: denrDarkGreen,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Department of Environment and Natural Resources (DENR)',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(
                    'assets/image/Beneficiary.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'AleriaX project stakeholders and beneficiaries',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE8F1E8)),
              const SizedBox(height: 18),
              const Text(
                'Institution',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: denrDarkGreen,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 42,
                    height: 42,
                    child: Image.asset(
                      'assets/image/cvsu-logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Cavite State University Naic – BS Information Technology',
                      softWrap: true,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Center(
                child: Text(
                  'Version 1.0.0\n© 2026 AleriaX. All Rights Reserved.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: denrPrimaryGreen.withValues(alpha: 0.8),
                    fontSize: 11,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamMemberCard(String name, String imagePath) {
    return SizedBox(
      width: 100,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                imagePath,
                width: 76,
                height: 76,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            softWrap: true,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(String name, String imagePath) {
    return SizedBox(
      width: 150,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                imagePath,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            softWrap: true,
            maxLines: 2,
            overflow: TextOverflow.visible,
            style: const TextStyle(
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: () async {
          await FirebaseAuth.instance.signOut();
          await GoogleSignIn().signOut();
          if (context.mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
        },
        icon: const Icon(Icons.logout, color: Colors.red),
        label: Text(tr('sign_out'), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildGuestView() {
    return Scaffold(
      backgroundColor: denrSoftWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [denrDarkGreen, denrPrimaryGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.person_outline, color: Colors.white, size: 28),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'GUEST',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Eco Explorer',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'DENR BIODIVERSITY GUARDIAN',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('profile_status'),
                      style: TextStyle(
                        color: denrDarkGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr('not_signed_in'),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr('sign_in_unlock_message'),
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const AuthScreen()),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: denrDarkGreen,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          tr('login'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: denrPrimaryGreen.withValues(alpha: 0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: InkWell(
                  onTap: () => _showAboutUsModal(context),
                  borderRadius: BorderRadius.circular(16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: SizedBox(
                      width: 32,
                      height: 32,
                      child: Image.asset(
                        'assets/image/cvsu-logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    title: const Text('About Us', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Learn more about AleriaX'),
                    trailing: const Icon(Icons.chevron_right, color: denrPrimaryGreen),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}