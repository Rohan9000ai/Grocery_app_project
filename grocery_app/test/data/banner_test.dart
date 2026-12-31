import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_app/core/utils/extensions.dart';
import 'package:grocery_app/data/models/banner_model.dart';

void main() {
  test('BannerModel survives toMap and fromMap', () {
    const banner = BannerModel(
      id: 'b1',
      title: 'Fresh & lovely.',
      subtitle: 'Picked for your everyday.',
      imageUrl: 'https://example.com/banner.jpg',
      linkType: 'category',
      linkId: 'c1',
      displayOrder: 2,
      isActive: false,
    );

    final map = banner.toMap();
    map['id'] = 'b1'; // FirestoreService adds the id when reading
    final copy = BannerModel.fromMap(map);

    expect(copy.title, 'Fresh & lovely.');
    expect(copy.linkType, 'category');
    expect(copy.linkId, 'c1');
    expect(copy.displayOrder, 2);
    expect(copy.isActive, false);
    expect(copy.startAt, isNull);
  });

  test('isLive follows the on/off switch and the schedule', () {
    final now = DateTime.now();
    const day = Duration(days: 1);

    BannerModel make({bool active = true, DateTime? start, DateTime? end}) {
      return BannerModel(
        id: 'b',
        imageUrl: 'x',
        isActive: active,
        startAt: start,
        endAt: end,
      );
    }

    expect(make().isLive, true);
    expect(make(active: false).isLive, false);
    expect(make(start: now.add(day)).isLive, false); // not started yet
    expect(make(end: now.subtract(day)).isLive, false); // already ended
    expect(make(start: now.subtract(day), end: now.add(day)).isLive, true);
  });

  test('moved changes the place of one item', () {
    final list = ['a', 'b', 'c'];

    expect(list.moved(0, 3), ['b', 'c', 'a']); // first item dragged to the end
    expect(list.moved(2, 0), ['c', 'a', 'b']); // last item dragged to the top
    expect(list.moved(0, 1), ['a', 'b', 'c']); // dropped back in place
    expect(list, ['a', 'b', 'c']); // the original list is not changed
  });
}