import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah_packing/logic/packing.dart';

PackingItem item({
  String id = 'i1',
  String name = 'تيشيرت',
  Category category = Category.clothes,
  bool packed = false,
}) =>
    PackingItem(id: id, name: name, category: category, packed: packed);

void main() {
  test('toggling an item flips it and leaves the original alone', () {
    final PackingItem shirt = item();
    expect(shirt.packed, isFalse);
    expect(shirt.toggle().packed, isTrue);
    expect(shirt.toggle().toggle().packed, isFalse);
  });

  test('progress is the share of the list that is packed', () {
    final PackingList list = PackingList(items: <PackingItem>[
      item(id: 'a', packed: true),
      item(id: 'b'),
      item(id: 'c'),
      item(id: 'd', packed: true),
    ]);
    expect(list.total, 4);
    expect(list.packedCount, 2);
    expect(list.progress, closeTo(0.5, 0.0001));
  });

  test('an empty list has no progress and is not ready', () {
    final PackingList list = PackingList();
    expect(list.progress, 0);
    expect(list.isReady, isFalse);
  });

  test('ready only when everything is packed', () {
    final PackingList list = PackingList(items: <PackingItem>[
      item(id: 'a', packed: true),
      item(id: 'b', packed: true),
    ]);
    expect(list.isReady, isTrue);
    expect(list.unpacked, isEmpty);
  });

  test('what is left out is the unpacked part', () {
    final PackingList list = PackingList(items: <PackingItem>[
      item(id: 'a', packed: true),
      item(id: 'b'),
    ]);
    expect(list.unpacked.map((PackingItem i) => i.id).toList(), <String>['b']);
  });

  test('the list groups by kind in the declared order, empty kinds left out', () {
    final PackingList list = PackingList(items: <PackingItem>[
      item(id: 'a', category: Category.other, name: 'مظلة'),
      item(id: 'b', category: Category.clothes, name: 'بنطلون'),
      item(id: 'c', category: Category.documents, name: 'باسبور'),
    ]);
    expect(list.byCategory().keys.toList(), <Category>[
      Category.clothes,
      Category.documents,
      Category.other,
    ]);
    expect(list.byCategory()[Category.clothes]!.single.name, 'بنطلون');
  });

  test('each kind has its own progress', () {
    final PackingList list = PackingList(items: <PackingItem>[
      item(id: 'a', category: Category.clothes, packed: true),
      item(id: 'b', category: Category.clothes),
      item(id: 'c', category: Category.documents, packed: true),
    ]);
    expect(list.categoryProgress(Category.clothes), closeTo(0.5, 0.0001));
    expect(list.categoryProgress(Category.documents), closeTo(1, 0.0001));
    expect(list.categoryProgress(Category.other), 0);
  });

  test('toggling by id only touches that item', () {
    final PackingList list = PackingList(items: <PackingItem>[
      item(id: 'a'),
      item(id: 'b'),
    ]);
    final PackingList next = list.toggle('a');
    expect(next.items.first.packed, isTrue);
    expect(next.items.last.packed, isFalse);
    expect(list.items.first.packed, isFalse);
  });

  test('adding and removing leaves the old list alone', () {
    final PackingList empty = PackingList();
    final PackingList one = empty.add(item());
    expect(empty.total, 0);
    expect(one.total, 1);
    expect(one.remove('i1').total, 0);
  });

  test('unpacking everything keeps the items and clears the ticks', () {
    final PackingList list = PackingList(items: <PackingItem>[
      item(id: 'a', packed: true),
      item(id: 'b', packed: true),
    ]);
    final PackingList fresh = list.unpackAll();
    expect(fresh.total, 2);
    expect(fresh.packedCount, 0);
    expect(fresh.progress, 0);
  });

  test('a list survives a round trip through json', () {
    final PackingList list = PackingList(items: <PackingItem>[
      item(id: 'a', name: 'باسبور', category: Category.documents, packed: true),
      item(id: 'b', name: 'شاحن', category: Category.electronics),
    ]);
    final PackingList back = PackingList.fromJson(list.toJson());
    expect(back.total, 2);
    expect(back.items.first.category, Category.documents);
    expect(back.items.first.packed, isTrue);
    expect(back.items.last.packed, isFalse);
  });
}
