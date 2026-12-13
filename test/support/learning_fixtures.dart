import 'package:thiruppugazh/data/models/song_model.dart';

Song learningSong({
  int id = 1,
  List<String>? lyrics,
  int tuneLength = 2,
  List<String> english = const [],
  List<String> split = const [],
}) => Song(
  id: id,
  title: 'பாடல் $id',
  kaumaramId: '$id',
  lyrics: '',
  place: '',
  tune: '',
  lyricsList: lyrics ?? [for (var i = 0; i < 16; i++) 'வரி $i'],
  tuneList: List.filled(tuneLength, 'தன'),
  words: const [],
  meanings: const [],
  pathavurai: '',
  patham: const [],
  englishLyricsList: english,
  mayuragiriLyricsSeparatedList: split,
);
