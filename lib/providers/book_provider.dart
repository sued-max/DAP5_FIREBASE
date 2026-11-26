import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/book_model.dart';
import '../repositories/book_repository.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository(ref.watch(firestoreProvider));
});

final booksStreamProvider = StreamProvider<List<Book>>((ref) {
  return ref.watch(bookRepositoryProvider).watchBooks();
});

final bookDetailProvider =
    StreamProvider.family<Book?, String>((ref, bookId) {
  return ref.watch(bookRepositoryProvider).watchBookById(bookId);
});

class BookController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> addBook(Book book) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(bookRepositoryProvider).addBook(book),
    );
    return !state.hasError;
  }

  Future<bool> updateBook(Book book) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(bookRepositoryProvider).updateBook(book),
    );
    return !state.hasError;
  }

  Future<bool> deleteBook(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(bookRepositoryProvider).deleteBook(id),
    );
    return !state.hasError;
  }
}

final bookControllerProvider =
    AutoDisposeAsyncNotifierProvider<BookController, void>(BookController.new);
