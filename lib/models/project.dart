import 'package:json_annotation/json_annotation.dart';
part 'project.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Project {
  const Project({
    this.id,
    required this.title,
    required this.description,
    required this.year,
    required this.technologies,
    required this.role,
    required this.focus,
    this.repositoryUrl,
  });
  @JsonKey(includeToJson: false)
  final String? id;
  final String title, description, technologies, role, focus;
  final int year;
  final String? repositoryUrl;
  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);
  Map<String, dynamic> toJson() => _$ProjectToJson(this);
}
