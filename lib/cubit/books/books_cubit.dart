import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:harry_potter/model/book/book.dart';
import 'package:hive_flutter/hive_flutter.dart';

part 'books_state.dart';

class BooksCubit extends Cubit<BooksState> {
  BooksCubit() : super(BooksInitial());

  void getBooks() async {
    emit(BooksLoading());
    final box = Hive.box('books');
    final cached = box.get('all');
    if (cached is List) {
      final books = cached
          .map((e) => Book.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      emit(BooksSuccess(books));
    }
    try {
      final response = await Dio().get(
        'https://potterapi-fedeperin.vercel.app/en/books',
      );
      final List<Book> books = (response.data as List)
          .map((jsonBook) => Book.fromJson(jsonBook))
          .toList();
      emit(BooksSuccess(books));
      box.put('all', books.map((b) => b.toJson()).toList());
    } catch (_) {}
  }
}
