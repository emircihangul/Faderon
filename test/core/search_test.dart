import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/utils/search.dart';

void main() {
  test('Türkçe karakterler ve büyük harfler katlanır', () {
    expect(foldForSearch('ŞINAV'), 'sinav');
    expect(foldForSearch('İç Bacak'), 'ic bacak');
    expect(foldForSearch('Push-Up'), 'push up');
    expect(foldForSearch("Farmer's Walk"), 'farmers walk');
  });

  test('matchesAllWords tüm kelimeleri arar', () {
    final text = foldForSearch('Bench Press (Dambıl) düz bench');
    expect(matchesAllWords(text, 'dambil bench'), isTrue);
    expect(matchesAllWords(text, 'bench halter'), isFalse);
    expect(matchesAllWords(text, ''), isTrue);
  });
}
