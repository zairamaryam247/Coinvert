import 'package:flutter/material.dart';
import 'currency_service.dart';

class CurrencySelector extends StatefulWidget {
  final List<String> currencies;
  final Function(String) onSelect;

  const CurrencySelector({
    super.key,
    required this.currencies,
    required this.onSelect,
  });

  @override
  State<CurrencySelector> createState() => _CurrencySelectorState();
}

class _CurrencySelectorState extends State<CurrencySelector> {
  String _searchQuery = '';
  String _selectedFilter = 'Popular'; // 'Popular' or 'All'
  final CurrencyService _currencyService = CurrencyService();

  final List<String> _popularCurrencies = [
    'USD', 'EUR', 'GBP', 'PKR', 'INR', 
    'AED', 'SAR', 'CAD', 'AUD', 'JPY', 
    'CNY', 'TRY', 'RUB', 'BRL'
  ];

  @override
  Widget build(BuildContext context) {
    // Filter currencies based on search and selected filter
    final filteredCurrencies = widget.currencies.where((currency) {
      final name = _currencyService.getCurrencyName(currency);
      
      // 1. Search Filter
      final query = _searchQuery.toLowerCase();
      final matchesSearch = currency.toLowerCase().contains(query) || 
                            name.toLowerCase().contains(query);
      
      if (!matchesSearch) return false;

      // 2. Category Filter
      if (_selectedFilter == 'Popular') {
        return _popularCurrencies.contains(currency);
      }
      return true; // 'All'
    }).toList();

    // Sort: Popular ones first if in 'All' mode, otherwise alphabetical
    if (_selectedFilter == 'All') {
      filteredCurrencies.sort((a, b) {
        final aPop = _popularCurrencies.contains(a);
        final bPop = _popularCurrencies.contains(b);
        if (aPop && !bPop) return -1;
        if (!aPop && bPop) return 1;
        return a.compareTo(b);
      });
    } else {
      filteredCurrencies.sort();
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 20),
          
          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Search (e.g. Dollar, PKR)',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 15),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 15),

          // Filter Chips
          Row(
            children: [
              _buildFilterChip('Popular'),
              const SizedBox(width: 10),
              _buildFilterChip('All'),
            ],
          ),
          const SizedBox(height: 15),

          // List
          Expanded(
            child: filteredCurrencies.isEmpty
                ? Center(
                    child: Text(
                      'No currencies found',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredCurrencies.length,
                    itemBuilder: (context, index) {
                      final currency = filteredCurrencies[index];
                      final symbol = _currencyService.getCurrencySymbol(currency);
                      final name = _currencyService.getCurrencyName(currency);
                      final isPopular = _popularCurrencies.contains(currency);

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isPopular 
                              ? Theme.of(context).colorScheme.primaryContainer 
                              : Colors.grey[100],
                          child: Text(
                            symbol,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isPopular 
                                  ? Colors.black
                                  : Colors.white,
                            ),
                          ),
                        ),
                        title: Text(
                          currency,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(name),
                        onTap: () {
                          widget.onSelect(currency);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = label;
          });
        }
      },
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected 
            ? Colors.black
            : Colors.white,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
