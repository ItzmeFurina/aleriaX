import 'dart:ui';
import 'package:flutter/material.dart';

/// Dialog shown when the game is completed (won or lost)
class ResultDialog extends StatelessWidget {
  final bool failed;
  final int score;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  const ResultDialog({
    super.key,
    required this.failed,
    required this.score,
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final color = failed ? const Color(0xFFD32F2F) : const Color(0xFF388E3C);
    
    // Adaptive spacing base sa taas ng screen para iwas overflow
    final double spacing = size.height < 400 ? 8 : 15;
    final double iconSize = size.height < 400 ? 50 : 70;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Inalis ang default inset padding para mas kontrolado ang laki
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 400,
            // Nililimitahan ang taas para mag-fit sa screen
            maxHeight: size.height * 0.95,
          ),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 20, 
              vertical: size.height < 400 ? 10 : 20
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: color, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // Saktong sukat lang sa content
              children: [
                // Icon Section - Mas maliit kapag maliit ang screen
                Container(
                  padding: EdgeInsets.all(size.height < 400 ? 8 : 12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    failed ? Icons.dangerous_rounded : Icons.stars_rounded,
                    size: iconSize,
                    color: color,
                  ),
                ),
                SizedBox(height: spacing),

                // Mission Status Title
                Text(
                  failed ? "MISSION FAILED" : "MISSION COMPLETED",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: size.height < 400 ? 18 : 22,
                    fontWeight: FontWeight.w900,
                    color: color,
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: spacing / 2),
                const Divider(color: Colors.brown, thickness: 1, indent: 50, endIndent: 50),
                SizedBox(height: spacing / 2),

                // Score Section
                const Text(
                  "TOTAL SCORE",
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 2.0,
                    color: Color(0xFF5D4037),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "$score",
                  style: TextStyle(
                    fontSize: size.height < 400 ? 35 : 50,
                    height: 1.0,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF3E2723),
                  ),
                ),
                
                SizedBox(height: spacing),

                // Action Buttons - Naka-Row kapag landscape para tipid sa taas
                size.height < 450 
                ? Row(
                    children: [
                      if (failed) Expanded(child: _buildExitLink()),
                      Expanded(
                        flex: 2,
                        child: _buildDialogBtn(
                          failed ? Icons.refresh_rounded : Icons.check_circle,
                          failed ? "RETRY" : "CONTINUE",
                          color,
                          () {
                            if (!failed) {
                              Navigator.pop(context);
                              onExit();
                            } else {
                              onRetry();
                            }
                          },
                          isCompact: true,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: _buildDialogBtn(
                          failed ? Icons.refresh_rounded : Icons.check_circle,
                          failed ? "TRY AGAIN" : "CONTINUE TO MODULES",
                          color,
                          () {
                            if (!failed) {
                              Navigator.pop(context);
                              onExit();
                            } else {
                              onRetry();
                            }
                          },
                          isCompact: false,
                        ),
                      ),
                      if (failed) _buildExitLink(),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Ginawang hiwalay na widget ang Exit para madaling ilipat ng pwesto
  Widget _buildExitLink() {
    return TextButton(
      onPressed: onExit,
      style: TextButton.styleFrom(minimumSize: Size.zero, padding: const EdgeInsets.all(8)),
      child: const Text(
        "QUIT",
        style: TextStyle(
          color: Colors.blueGrey,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.underline,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildDialogBtn(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap, {
    required bool isCompact,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: isCompact ? 10 : 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
      ),
      onPressed: onTap,
      icon: Icon(icon, size: isCompact ? 18 : 22),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: isCompact ? 12 : 14,
        ),
      ),
    );
  }
}