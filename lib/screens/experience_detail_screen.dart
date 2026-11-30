import 'package:material_ui/material_ui.dart';

import '../models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});
  final Experience experience;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(experience.title)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(title: const Text('ID'), subtitle: Text(experience.id ?? '-')),
        ListTile(title: const Text('Nama'), subtitle: Text(experience.title)),
        ListTile(
          title: const Text('Deskripsi'),
          subtitle: Text(experience.description),
        ),
        ListTile(
          title: const Text('Kode kategori'),
          subtitle: Text(experience.category),
        ),
        ListTile(
          title: const Text('Kategori'),
          subtitle: Text(experience.categoryDisplay),
        ),
        ListTile(
          title: const Text('Thumbnail'),
          subtitle: Text(experience.thumbnail ?? '-'),
        ),
        ListTile(
          title: const Text('Mulai'),
          subtitle: Text(experience.startedAt?.toLocal().toString() ?? '-'),
        ),
        ListTile(
          title: const Text('Selesai'),
          subtitle: Text(experience.endedAt?.toLocal().toString() ?? '-'),
        ),
        ListTile(
          title: const Text('Masih berlangsung'),
          subtitle: Text(experience.isOngoing ? 'Ya' : 'Tidak'),
        ),
        ListTile(
          title: const Text('Jumlah bintang'),
          subtitle: Text(experience.starCount.toString()),
        ),
        ListTile(
          title: const Text('Ditandai bintang'),
          subtitle: Text(experience.isStarred ? 'Ya' : 'Tidak'),
        ),
        ListTile(
          title: const Text('Pemberi bintang'),
          subtitle: Text(experience.starredByNames),
        ),
      ],
    ),
  );
}
