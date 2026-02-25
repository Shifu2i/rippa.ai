import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../player/domain/entities/player.dart';

class PlayerSwitcher extends StatelessWidget {
  final List<Player> players;
  final Player selectedPlayer;
  final Function(Player) onSelect;

  const PlayerSwitcher({
    super.key,
    required this.players,
    required this.selectedPlayer,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSecondaryDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Player>(
          value: selectedPlayer,
          dropdownColor: AppTheme.surfaceTertiaryDark,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppTheme.textSecondaryDark),
          items: players.map((player) {
            return DropdownMenuItem(
              value: player,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.white12,
                    child: Text(
                      player.name[0],
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    player.name,
                    style: const TextStyle(
                      color: AppTheme.textPrimaryDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (player) {
            if (player != null) onSelect(player);
          },
        ),
      ),
    );
  }
}
