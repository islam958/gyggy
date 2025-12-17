import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:harry_potter/model/character/character.dart';
import 'package:meta/meta.dart';
import 'package:hive_flutter/hive_flutter.dart';

part 'characters_event.dart';
part 'characters_state.dart';

class CharactersBloc extends Bloc<CharactersEvent, CharactersState> {
  CharactersBloc() : super(CharactersInitial()) {
    on<LoadCharacters>(_onLoadCharacters);
  }

  Future<void> _onLoadCharacters(
    LoadCharacters event,
    Emitter<CharactersState> emit,
  ) async {
    emit(CharactersLoading());
    final box = Hive.box('characters');
    final cached = box.get('all');
    if (cached is List) {
      final characters = cached
          .map((e) => Character.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      emit(CharactersSuccess(characters));
    }
    try {
      final response = await Dio().get(
        "https://potterapi-fedeperin.vercel.app/en/characters",
      );
      final List<Character> characters = (response.data as List)
          .map((character) => Character.fromJson(character))
          .toList();
      emit(CharactersSuccess(characters));
      box.put('all', characters.map((c) => c.toJson()).toList());
    } catch (_) {}
  }
}
