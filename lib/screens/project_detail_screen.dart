import 'package:material_ui/material_ui.dart';

import '../models/project.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({required this.project, super.key});
  final Project project;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(project.title)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(project.description),
        ListTile(
          title: const Text('Teknologi'),
          subtitle: Text(project.technologies),
        ),
        ListTile(
          title: Text('${project.role} (${project.year})'),
          subtitle: Text(project.focus),
        ),
        if (project.repositoryUrl?.isNotEmpty == true)
          SelectableText(project.repositoryUrl!),
      ],
    ),
  );
}
