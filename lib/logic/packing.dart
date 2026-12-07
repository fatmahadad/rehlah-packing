/// The rules for a packing list: what goes in the bag, which kind of thing it
/// is, and how much of the list is actually packed.
library;

enum Category { clothes, toiletries, documents, electronics, other }

class PackingItem {
  PackingItem({
    required this.id,
    required this.name,
    required this.category,
    this.packed = false,
  });

  final String id;
  final String name;
  final Category category;
  final bool packed;

  PackingItem toggle() => PackingItem(
        id: id,
        name: name,
        category: category,
        packed: !packed,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'category': category.name,
        'packed': packed,
      };

  static PackingItem fromJson(Map<String, dynamic> json) => PackingItem(
        id: json['id'] as String,
        name: json['name'] as String,
        category: Category.values.firstWhere(
          (Category c) => c.name == json['category'],
          orElse: () => Category.other,
        ),
        packed: json['packed'] as bool? ?? false,
      );
}

class PackingList {
  PackingList({List<PackingItem> items = const <PackingItem>[]})
      : items = List<PackingItem>.unmodifiable(items);

  final List<PackingItem> items;

  int get total => items.length;

  int get packedCount => items.where((PackingItem item) => item.packed).length;

  /// How much of the list is packed, from 0 to 1. An empty list is 0.
  double get progress => items.isEmpty ? 0 : packedCount / items.length;

  bool get isReady => items.isNotEmpty && packedCount == items.length;

  List<PackingItem> get unpacked =>
      items.where((PackingItem item) => !item.packed).toList();

  /// The list grouped by kind, in the order the kinds are declared, with the
  /// kinds that have nothing in them left out.
  Map<Category, List<PackingItem>> byCategory() {
    final Map<Category, List<PackingItem>> grouped =
        <Category, List<PackingItem>>{};
    for (final Category category in Category.values) {
      final List<PackingItem> group =
          items.where((PackingItem item) => item.category == category).toList();
      if (group.isNotEmpty) grouped[category] = group;
    }
    return grouped;
  }

  /// How much of one kind is packed, from 0 to 1. A kind with nothing in it is
  /// 0.
  double categoryProgress(Category category) {
    final List<PackingItem> group =
        items.where((PackingItem item) => item.category == category).toList();
    if (group.isEmpty) return 0;
    final int done = group.where((PackingItem item) => item.packed).length;
    return done / group.length;
  }

  PackingList add(PackingItem item) =>
      PackingList(items: <PackingItem>[...items, item]);

  PackingList remove(String id) =>
      PackingList(items: items.where((PackingItem item) => item.id != id).toList());

  PackingList toggle(String id) => PackingList(
        items: items
            .map((PackingItem item) => item.id == id ? item.toggle() : item)
            .toList(),
      );

  /// Everything back to not packed, for the trip home.
  PackingList unpackAll() => PackingList(
        items: items
            .map((PackingItem item) => PackingItem(
                  id: item.id,
                  name: item.name,
                  category: item.category,
                ))
            .toList(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'items': <Map<String, dynamic>>[
          for (final PackingItem item in items) item.toJson(),
        ],
      };

  static PackingList fromJson(Map<String, dynamic> json) {
    final List<dynamic> rows = (json['items'] as List<dynamic>?) ?? <dynamic>[];
    return PackingList(
      items: <PackingItem>[
        for (final dynamic row in rows)
          PackingItem.fromJson(row as Map<String, dynamic>),
      ],
    );
  }
}
