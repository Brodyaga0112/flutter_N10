import 'package:flutter/material.dart';
import '../../models/post.dart';
import '../../services/auth_service.dart';
import '../../services/posts_service.dart';

class PostFormScreen extends StatefulWidget {
  final Post? post;

  const PostFormScreen({super.key, this.post});

  @override
  State<PostFormScreen> createState() => _PostFormScreenState();
}

class _PostFormScreenState extends State<PostFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _textController;
  late final TextEditingController _imageUrlController;

  bool _isLoading = false;
  String? _error;

  bool get _isEditing => widget.post != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.post?.title ?? '');
    _textController = TextEditingController(text: widget.post?.text ?? '');
    _imageUrlController =
        TextEditingController(text: widget.post?.imageUrl ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final service = PostsService();
    final imageUrl = _imageUrlController.text.trim();

    try {
      if (_isEditing) {
        await service.updatePost(Post(
          id: widget.post!.id,
          title: _titleController.text.trim(),
          text: _textController.text.trim(),
          authorEmail: widget.post!.authorEmail,
          createdAt: widget.post!.createdAt,
          imageUrl: imageUrl.isEmpty ? null : imageUrl,
        ));
      } else {
        final email = AuthService().currentUser?.email ?? '';
        await service.addPost(Post(
          id: '',
          title: _titleController.text.trim(),
          text: _textController.text.trim(),
          authorEmail: email,
          createdAt: DateTime.now(),
          imageUrl: imageUrl.isEmpty ? null : imageUrl,
        ));
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = 'Ошибка сохранения: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Редактировать' : 'Новый пост',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Основная информация',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Заголовок',
                  hintText: 'О чем ваш пост?',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Введите заголовок' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _textController,
                decoration: const InputDecoration(
                  labelText: 'Текст поста',
                  hintText: 'Поделитесь своими мыслями...',
                  prefixIcon: Icon(Icons.notes_rounded),
                  alignLabelWithHint: true,
                ),
                maxLines: 8,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Введите текст' : null,
              ),
              const SizedBox(height: 24),
              Text(
                'Медиа',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL изображения',
                  hintText: 'https://example.com/image.jpg',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
                keyboardType: TextInputType.url,
              ),
              if (_error != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: 40),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : FilledButton.icon(
                      onPressed: _save,
                      icon: Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
                      label: Text(
                        _isEditing ? 'Сохранить изменения' : 'Опубликовать пост',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
