import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

class ModuleCard extends StatefulWidget {
  final String title;
  final String description;
  final String time;
  final List<String> topics;
  final VoidCallback onStart;
  final bool isUnlocked;
  final String? imagePath; // Property para sa custom image mo

  const ModuleCard({
    super.key,
    required this.title,
    required this.description,
    required this.time,
    required this.topics,
    required this.onStart,
    this.isUnlocked = true,
    this.imagePath,
  });

  @override
  State<ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<ModuleCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withValues(alpha: expanded ? 0.12 : 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: expanded ? const Color(0xFF10B981).withValues(alpha: 0.3) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Column(
          children: [
            InkWell(
              onTap: widget.isUnlocked ? () => setState(() => expanded = !expanded) : null,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // --- IMAGE / ICON BOX ---
                    _buildModuleLeading(),
                    
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(LucideIcons.clock, size: 12, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                widget.time, 
                                style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.title,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: widget.isUnlocked ? const Color(0xFF064E3B) : Colors.grey.shade600,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                      color: const Color(0xFF064E3B).withValues(alpha: 0.3),
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
            if (expanded) _buildExpandedContent(),
          ],
        ),
      ),
    );
  }

  // LOGIC PARA SA IMAGE VS LOCK ICON
  Widget _buildModuleLeading() {
    return Container(
      width: 65,
      height: 65,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          // 1. Module Image (Unlocked or Grayscale if Locked)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: widget.imagePath != null
                ? ColorFiltered(
                    // Ginagawang Black & White yung picture pag naka-lock
                    colorFilter: widget.isUnlocked
                        ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                        : const ColorFilter.matrix(<double>[
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0, 0, 0, 1, 0,
                          ]),
                    child: Image.asset(
                      widget.imagePath!,
                      fit: BoxFit.cover,
                      width: 65,
                      height: 65,
                      errorBuilder: (context, error, stackTrace) => 
                          const Center(child: Icon(LucideIcons.image, color: Colors.grey)),
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: widget.isUnlocked 
                          ? [const Color(0xFF059669), const Color(0xFF10B981)]
                          : [Colors.grey.shade300, Colors.grey.shade400],
                      ),
                    ),
                    child: const Center(child: Icon(LucideIcons.leaf, color: Colors.white)),
                  ),
          ),
          
          // 2. Lock Overlay (Lalabas lang pag locked para super clear sa user)
          if (!widget.isUnlocked)
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Icon(LucideIcons.lock, color: Colors.white, size: 20),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.description, 
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5)
          ),
          const SizedBox(height: 20),
          const Text(
            "LEARNING TOPICS:", 
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.topics.map((t) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFDCFCE7)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.circleCheck, size: 14, color: Color(0xFF10B981)),
                  const SizedBox(width: 6),
                  // TINANGGAL ANG 'const' DITO PARA IWAS ERROR SA VARIABLE 't'
                  Text(
                    t, 
                    style: const TextStyle(fontSize: 12, color: Color(0xFF065F46), fontWeight: FontWeight.w600)
                  ),
                ],
              ),
            )).toList(),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: widget.onStart,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF064E3B),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 0,
            ),
            child: const Text("Start Lesson", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}