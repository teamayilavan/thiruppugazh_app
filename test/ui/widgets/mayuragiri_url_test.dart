import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/ui/widgets/song_web_links.dart';

String? _url(int id) => mayuragiriSongUrl(
  Song.fromMap({'id': id, 'title': 't', 'kaumaram_id': '$id'}),
)?.toString();

void main() {
  test('songs 1 to 9 need a zero, or the site opens another song', () {
    expect(_url(2), 'https://mayuragiri.com/thiruppugal02');
    expect(_url(9), 'https://mayuragiri.com/thiruppugal09');
    expect(_url(10), 'https://mayuragiri.com/thiruppugal10');
    expect(_url(1338), 'https://mayuragiri.com/thiruppugal1338');
  });

  test('songs the site does not have get no link', () {
    expect(_url(1339), isNull);
    expect(_url(1340), isNull);
  });
}
