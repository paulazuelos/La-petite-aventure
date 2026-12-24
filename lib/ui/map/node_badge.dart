import 'package:material_ui/material_ui.dart';

import '../../domain/map/map_rules.dart';
import '../theme/app_colors.dart';

/// Rond d'un nœud. Chaque état a son icône et sa forme, en plus de sa couleur.
class NodeBadge extends StatelessWidget {
  const NodeBadge({
    super.key,
    required this.status,
    required this.color,
    this.size = 60,
  });

  final NodeStatus status;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, fill, front, border) = switch (status) {
      NodeStatus.done => (Icons.star_rounded, color, AppColors.star, color),
      NodeStatus.review => (Icons.refresh_rounded, Colors.white, color, color),
      NodeStatus.open => (Icons.play_arrow_rounded, Colors.white, color, color),
      NodeStatus.locked => (
        Icons.lock_rounded,
        const Color(0xFFDDE6F0),
        const Color(0xFF5B6B84),
        const Color(0xFF8193AD),
      ),
      NodeStatus.misty => (
        Icons.cloud_rounded,
        const Color(0xFFF3F7FB),
        const Color(0xFF9FB0C6),
        const Color(0xFFC3CFDF),
      ),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(
          color: border,
          width: status == NodeStatus.review ? 6 : 4,
        ),
      ),
      child: Icon(icon, size: size * .58, color: front),
    );
  }
}
