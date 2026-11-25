import '../services/auth_guard.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../models/project.dart';

import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key});

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _projectName = '';
  String _description = '';
  String _category = 'Web Development';
  String _technologies = '';
  String _projectLink = '';

  bool _saving = false;
  String _role = '';
  int _year = 0;
  static const _categories = [
    'Web Development',
    'Mobile Development',
    'Machine Learning',
    'Data Science',
    'Other',
  ];

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    FocusScope.of(context).unfocus();
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      final auth = context.read<AuthState>();
      await context.read<ApiClient>().createProject(
        Project(
          title: _projectName,
          description: _description,
          technologies: _technologies,
          year: _year,
          role: _role,
          focus: _category,
          repositoryUrl: _projectLink.isEmpty ? null : _projectLink,
        ),
        token: auth.token!,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) context.read<AuthState>().clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.statusCode == 401
                ? 'Sesi berakhir. Silakan login kembali.'
                : 'Gagal menyimpan (${e.statusCode}): ${e.message}',
          ),
        ),
      );
      return;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server tidak dapat dihubungi.')),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Proyek berhasil ditambahkan!'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nama Proyek: $_projectName'),
              Text('Deskripsi: $_description'),
              Text('Kategori: $_category'),
              Text('Teknologi: $_technologies'),
              Text('Tautan: $_projectLink'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    _formKey.currentState!.reset();
    setState(() {
      _projectName = '';
      _description = '';
      _category = _categories.first;
      _technologies = '';
      _projectLink = '';
    });
  }

  Widget _textField(
    String label,
    FormFieldSetter<String> onSaved, {
    String? hint,
    String? requiredMessage,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) => Padding(
    padding: const EdgeInsets.all(8),
    child: TextFormField(
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        errorMaxLines: 3,
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
      onSaved: onSaved,
      validator: (value) =>
          requiredMessage != null && (value == null || value.trim().isEmpty)
          ? requiredMessage
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Add Project Form'),
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
    ),
    drawer: const LeftDrawer(),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _textField(
                    'Nama Proyek',
                    (v) => _projectName = v!.trim(),
                    requiredMessage: 'Nama proyek tidak boleh kosong!',
                  ),
                  _textField(
                    'Deskripsi Proyek',
                    (v) => _description = v!.trim(),
                    maxLines: 5,
                    requiredMessage: 'Deskripsi proyek tidak boleh kosong!',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: DropdownButtonFormField<String>(
                      initialValue: _categories.first,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Kategori Proyek',
                        border: OutlineInputBorder(),
                      ),
                      items: _categories
                          .map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(
                                category,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() {
                        _category = value ?? _categories.first;
                      }),
                      onSaved: (value) =>
                          _category = value ?? _categories.first,
                    ),
                  ),
                  _textField(
                    'Teknologi yang Digunakan',
                    (v) => _technologies = v?.trim() ?? '',
                    requiredMessage: 'Masukkan teknologi proyek.',
                    hint: 'Contoh: Flutter, Django, Figma',
                  ),
                  _textField(
                    'Tautan Proyek',
                    (v) => _projectLink = v?.trim() ?? '',
                    hint: 'URL Proyek (opsional)',
                    keyboardType: TextInputType.url,
                  ),
                  _textField(
                    'Peran',
                    (v) => _role = v!.trim(),
                    requiredMessage: 'Masukkan peran Anda.',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Tahun',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0
                          ? 'Masukkan tahun yang valid.'
                          : null,
                      onSaved: (v) => _year = int.parse(v!),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary,
                          foregroundColor: Theme.of(context)
                              .colorScheme
                              .onPrimary,
                        ),
                        onPressed: _saving ? null : _submit,
                        child: const Text('Save'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
