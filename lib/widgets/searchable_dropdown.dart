import 'package:flutter/material.dart';

class SearchableDropdown extends StatefulWidget {
  final String value;
  final Map<String, String> items;
  final List<String> popularItems;
  final ValueChanged<String?> onChanged;
  final String labelText;

  const SearchableDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.popularItems,
    required this.onChanged,
    required this.labelText,
  });

  @override
  SearchableDropdownState createState() => SearchableDropdownState();
}

class SearchableDropdownState extends State<SearchableDropdown> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredItems = [];
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _initializeItems();
  }

  void _initializeItems() {
    _filteredItems = [
      ...widget.popularItems,
      ...widget.items.keys.where((key) => !widget.popularItems.contains(key)),
    ];
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _initializeItems();
      } else {
        _filteredItems = widget.items.keys.where((key) {
          final currencyName = widget.items[key] ?? '';
          return key.toLowerCase().contains(query.toLowerCase()) ||
                 currencyName.toLowerCase().contains(query.toLowerCase());
        }).toList();

        _filteredItems.sort((a, b) {
          final aIsPopular = widget.popularItems.contains(a);
          final bIsPopular = widget.popularItems.contains(b);
          if (aIsPopular && !bIsPopular) return -1;
          if (!aIsPopular && bIsPopular) return 1;
          return a.compareTo(b);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _isDropdownOpen = !_isDropdownOpen;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
            ),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: widget.labelText,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                suffixIcon: Icon(
                  _isDropdownOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                ),
              ),
              child: Text(
                '${widget.value} - ${widget.items[widget.value.toLowerCase()] ?? widget.value}',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ),
        if (_isDropdownOpen)
          Container(
            margin: EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search currency...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                    onChanged: _filterItems,
                  ),
                ),
                Container(
                  constraints: BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final currencyCode = _filteredItems[index];
                      final currencyName = widget.items[currencyCode] ?? currencyCode;
                      final isPopular = widget.popularItems.contains(currencyCode);

                      return ListTile(
                        dense: true,
                        title: Text(
                          '${currencyCode.toUpperCase()} - $currencyName',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isPopular ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        onTap: () {
                          widget.onChanged(currencyCode.toUpperCase());
                          _searchController.clear();
                          setState(() {
                            _isDropdownOpen = false;
                          });
                          _initializeItems();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}