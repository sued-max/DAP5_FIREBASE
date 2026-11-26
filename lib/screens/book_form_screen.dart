import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/book_model.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';

class BookFormScreen extends ConsumerStatefulWidget {
  final Book? bookToEdit;

  const BookFormScreen({super.key, this.bookToEdit});

  @override
  ConsumerState<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends ConsumerState<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _authorCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _coverCtrl;
  late final TextEditingController _genreCtrl;
  late final TextEditingController _pagesCtrl;
  late final TextEditingController _yearCtrl;

  bool get _isEditing => widget.bookToEdit != null;

  @override
  void initState() {
    super.initState();
    final b = widget.bookToEdit;
    _titleCtrl = TextEditingController(text: b?.title ?? '');
    _authorCtrl = TextEditingController(text: b?.author ?? '');
    _descCtrl = TextEditingController(text: b?.description ?? '');
    _coverCtrl = TextEditingController(text: b?.coverUrl ?? '');
    _genreCtrl = TextEditingController(text: b?.genre ?? '');
    _pagesCtrl = TextEditingController(
      text: b != null ? b.pages.toString() : '',
    );
    _yearCtrl = TextEditingController(
      text: b != null ? b.publishYear.toString() : '',
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _descCtrl.dispose();
    _coverCtrl.dispose();
    _genreCtrl.dispose();
    _pagesCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = ref.read(authRepositoryProvider).currentUser?.uid ?? '';
    final book = Book(
      id: widget.bookToEdit?.id ?? '',
      title: _titleCtrl.text.trim(),
      author: _authorCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      coverUrl: _coverCtrl.text.trim(),
      genre: _genreCtrl.text.trim(),
      pages: int.parse(_pagesCtrl.text.trim()),
      publishYear: int.parse(_yearCtrl.text.trim()),
      userId: widget.bookToEdit?.userId ?? userId,
    );

    final notifier = ref.read(bookControllerProvider.notifier);
    final success = _isEditing
        ? await notifier.updateBook(book)
        : await notifier.addBook(book);

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Libro actualizado correctamente'
                : 'Libro agregado correctamente',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(bookControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Libro' : 'Nuevo Libro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Título del libro *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _authorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Autor *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _genreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Género (ej. Novela, Ciencia Ficción, Historia) *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _pagesCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Páginas *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Obligatorio';
                        final p = int.tryParse(v.trim());
                        if (p == null || p <= 0) return 'Número inválido';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _yearCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Año *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Obligatorio';
                        final y = int.tryParse(v.trim());
                        if (y == null || y < 1000 || y > 2030) {
                          return 'Año inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _coverCtrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL de la portada *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Campo obligatorio';
                  final uri = Uri.tryParse(v.trim());
                  if (uri == null || !uri.hasScheme) {
                    return 'Ingresa una URL válida (http:// o https://)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Sinopsis / Descripción *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: actionState.isLoading ? null : _save,
                icon: const Icon(Icons.save),
                label: Text(_isEditing ? 'Guardar Cambios' : 'Crear Libro'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
