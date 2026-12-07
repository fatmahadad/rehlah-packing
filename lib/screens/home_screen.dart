import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/packing.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String storageKey = 'rehlah.list.v1';

  PackingList _list = PackingList();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(storageKey);
    PackingList loaded = PackingList();
    if (raw != null && raw.isNotEmpty) {
      try {
        loaded = PackingList.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        loaded = PackingList();
      }
    }
    if (!mounted) return;
    setState(() {
      _list = loaded;
      _loading = false;
    });
  }

  Future<void> _save(PackingList list) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(list.toJson()));
    if (!mounted) return;
    setState(() => _list = list);
  }

  String _categoryLabel(Category category) {
    switch (category) {
      case Category.clothes:
        return 'هدوم';
      case Category.toiletries:
        return 'حاجات شخصية';
      case Category.documents:
        return 'مستندات';
      case Category.electronics:
        return 'إلكترونيات';
      case Category.other:
        return 'حاجات تانية';
    }
  }

  Future<void> _addItem() async {
    final TextEditingController name = TextEditingController();
    Category category = Category.clothes;

    final PackingItem? created = await showDialog<PackingItem>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, void Function(void Function()) setLocal) {
            return AlertDialog(
              title: const Text('حاجة في الحقيبة'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextField(
                    controller: name,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'الاسم',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Category>(
                    initialValue: category,
                    decoration: const InputDecoration(
                      labelText: 'النوع',
                      border: OutlineInputBorder(),
                    ),
                    items: <DropdownMenuItem<Category>>[
                      for (final Category value in Category.values)
                        DropdownMenuItem<Category>(
                          value: value,
                          child: Text(_categoryLabel(value)),
                        ),
                    ],
                    onChanged: (Category? value) {
                      if (value != null) setLocal(() => category = value);
                    },
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: () {
                    final String trimmed = name.text.trim();
                    if (trimmed.isEmpty) return;
                    Navigator.of(context).pop(PackingItem(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      name: trimmed,
                      category: category,
                    ));
                  },
                  child: const Text('ضيف'),
                ),
              ],
            );
          },
        );
      },
    );
    if (created == null) return;
    await _save(_list.add(created));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Map<Category, List<PackingItem>> grouped = _list.byCategory();

    return Scaffold(
      appBar: AppBar(
        title: const Text('رحلة'),
        actions: <Widget>[
          if (_list.packedCount > 0)
            IconButton(
              tooltip: 'ابدأي من جديد',
              onPressed: () => _save(_list.unpackAll()),
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: const Text('حاجة جديدة'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: <Widget>[
                Card(
                  elevation: 0,
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          _list.total == 0
                              ? 'الحقيبة فاضية'
                              : 'جهزتي ${_list.packedCount} من ${_list.total}',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(value: _list.progress, minHeight: 8),
                        const SizedBox(height: 10),
                        Text(
                          _list.isReady
                              ? 'كل حاجة اتجهزت، رحلة سعيدة.'
                              : _list.total == 0
                                  ? 'ضيفي اللي محتاجاه في الحقيبة، ورحلة هتقسمهولك بالنوع وتفضل ماسكة حساب اللي ناقص.'
                                  : 'فاضل ${_list.total - _list.packedCount} حاجة.',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final MapEntry<Category, List<PackingItem>> group in grouped.entries)
                  ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(_categoryLabel(group.key),
                              style: theme.textTheme.titleSmall),
                          Text(
                            '${group.value.where((PackingItem i) => i.packed).length}/${group.value.length}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...group.value.map(
                      (PackingItem item) => Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 8),
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.35),
                        child: CheckboxListTile(
                          value: item.packed,
                          onChanged: (_) => _save(_list.toggle(item.id)),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            item.name,
                            style: item.packed
                                ? theme.textTheme.bodyMedium?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  )
                                : theme.textTheme.bodyMedium,
                          ),
                          secondary: IconButton(
                            tooltip: 'حذف',
                            onPressed: () => _save(_list.remove(item.id)),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ),
                      ),
                    ),
                  ],
              ],
            ),
    );
  }
}
