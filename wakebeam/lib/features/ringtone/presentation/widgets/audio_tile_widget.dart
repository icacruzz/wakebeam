import 'package:flutter/material.dart';

class AudioTileWidget extends StatelessWidget {
  const AudioTileWidget({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.music_note, color: Colors.amber),
        title: Text(label),
        trailing: const Icon(Icons.play_arrow_rounded),
        onTap: () {},
      ),
    );
  }
}
