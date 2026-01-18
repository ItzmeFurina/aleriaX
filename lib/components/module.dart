import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

class ModuleCard extends StatefulWidget {
  final String title;
  final String description;
  final String time;
  final List<String> topics;
  final VoidCallback onStart;   // CLICK HANDLER

  const ModuleCard({
    super.key,
    required this.title,
    required this.description,
    required this.time,
    required this.topics,
    required this.onStart,
  });

  @override
  State<ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<ModuleCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.bookOpen,
                    color: Color(0xFF2d7a4f), size: 28),
              ),

              const SizedBox(width: 12),

              /// Title + description + time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title,
                        style: const TextStyle(
                            color: Colors.black87, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(widget.description,
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 13)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(LucideIcons.clock,
                            color: Colors.grey, size: 14),
                        const SizedBox(width: 4),
                        Text(widget.time,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),

              /// Expand Button
              IconButton(
                onPressed: () {
                  setState(() => expanded = !expanded);
                },
                icon: Icon(
                  expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  size: 20,
                  color: Colors.grey,
                ),
              )
            ],
          ),

          /// Expanded section
          if (expanded) ...[
            const SizedBox(height: 16),
            const Divider(),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Topics Covered:",
                  style:
                      TextStyle(color: Color(0xFF2d7a4f), fontSize: 14)),
            ),

            const SizedBox(height: 8),

            /// Topics
            Column(
              children: widget.topics
                  .map(
                    (t) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("•  ",
                            style: TextStyle(color: Color(0xFF2d7a4f))),
                        Expanded(
                            child: Text(t,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 13))),
                      ],
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 16),

            /// CLICKABLE START BUTTON
            InkWell(
              onTap: widget.onStart,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF2d7a4f),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.play, color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text("Start Module",
                        style:
                            TextStyle(color: Colors.white, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
