import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book_model.dart';

class BookRepository {
  final FirebaseFirestore _firestore;

  BookRepository(this._firestore);

  CollectionReference get _booksRef => _firestore.collection('books');

  Stream<List<Book>> watchBooks() {
    return _booksRef.orderBy('title').snapshots().map(
          (snapshot) =>
              snapshot.docs.map((doc) => Book.fromFirestore(doc)).toList(),
        );
  }

  Stream<Book?> watchBookById(String id) {
    return _booksRef.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Book.fromFirestore(doc);
    });
  }

  Future<void> addBook(Book book) async {
    await _booksRef.add(book.toMap());
  }

  Future<void> updateBook(Book book) async {
    await _booksRef.doc(gameId(book.id)).update(book.toMap());
  }

  String gameId(String id) => id;

  Future<void> deleteBook(String id) async {
    await _booksRef.doc(id).delete();
  }
}
