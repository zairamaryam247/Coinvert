import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  static const String _apiUrl = 'https://open.er-api.com/v6/latest/USD';

  Future<Map<String, dynamic>> fetchRates() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['rates'];
      } else {
        throw Exception('Failed to load exchange rates');
      }
    } catch (e) {
      throw Exception('Error fetching rates: $e');
    }
  }

  Future<Map<String, double>> fetchHistoricalRates(String from, String to) async {
    // Frankfurter API for historical data
    // Note: Frankfurter only supports major currencies as BASE.
    // We fetch last 30 days.
    final endDate = DateTime.now();
    final startDate = endDate.subtract(const Duration(days: 30));
    
    // Format dates as YYYY-MM-DD
    final startStr = startDate.toIso8601String().split('T')[0];
    final endStr = endDate.toIso8601String().split('T')[0];

    // Helper to fetch from URL
    Future<Map<String, double>> fetch(String base, String target) async {
      final url = 'https://api.frankfurter.app/$startStr..$endStr?from=$base&to=$target';
      try {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final rates = data['rates'] as Map<String, dynamic>;
          final Map<String, double> history = {};
          rates.forEach((date, rateData) {
            if (rateData is Map && rateData.containsKey(target)) {
              history[date] = (rateData[target] as num).toDouble();
            }
          });
          return history;
        }
      } catch (e) {
        print('Error fetching $base->$target: $e');
      }
      return {};
    }

    // 1. Try Direct: FROM -> TO
    var history = await fetch(from, to);

    // 2. If empty, Try Inverse: TO -> FROM (and invert values)
    if (history.isEmpty) {
      print('Direct fetch failed/empty. Trying inverse: $to -> $from');
      final inverseHistory = await fetch(to, from);
      if (inverseHistory.isNotEmpty) {
        inverseHistory.forEach((date, rate) {
          if (rate != 0) {
            history[date] = 1.0 / rate;
          }
        });
      }
    }

    // Sort by date
    if (history.isNotEmpty) {
      final sortedKeys = history.keys.toList()..sort();
      return {
        for (var key in sortedKeys) key: history[key]!
      };
    }

    return {};
  }
  
  // Helper to get currency symbol
  String getCurrencySymbol(String currencyCode) {
    final Map<String, String> symbols = {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'INR': '₹',
      'PKR': 'Rs',
      'JPY': '¥',
      'CAD': 'C\$',
      'AUD': 'A\$',
      'CNY': '¥',
      'RUB': '₽',
      'KRW': '₩',
      'BRL': 'R\$',
      'TRY': '₺',
      'ZAR': 'R',
      'SAR': '﷼',
      'AED': 'د.إ',
    };
    return symbols[currencyCode] ?? currencyCode;
  }

  // Helper to get currency name
  String getCurrencyName(String currencyCode) {
    final Map<String, String> names = {
      'USD': 'United States Dollar',
      'EUR': 'Euro',
      'GBP': 'British Pound Sterling',
      'INR': 'Indian Rupee',
      'PKR': 'Pakistani Rupee',
      'JPY': 'Japanese Yen',
      'CAD': 'Canadian Dollar',
      'AUD': 'Australian Dollar',
      'CNY': 'Chinese Yuan',
      'RUB': 'Russian Ruble',
      'KRW': 'South Korean Won',
      'BRL': 'Brazilian Real',
      'TRY': 'Turkish Lira',
      'ZAR': 'South African Rand',
      'SAR': 'Saudi Riyal',
      'AED': 'United Arab Emirates Dirham',
      'AFN': 'Afghan Afghani',
      'ALL': 'Albanian Lek',
      'AMD': 'Armenian Dram',
      'ANG': 'Netherlands Antillean Guilder',
      'AOA': 'Angolan Kwanza',
      'ARS': 'Argentine Peso',
      'AWG': 'Aruban Florin',
      'AZN': 'Azerbaijani Manat',
      'BAM': 'Bosnia-Herzegovina Convertible Mark',
      'BBD': 'Barbadian Dollar',
      'BDT': 'Bangladeshi Taka',
      'BGN': 'Bulgarian Lev',
      'BHD': 'Bahraini Dinar',
      'BIF': 'Burundian Franc',
      'BMD': 'Bermudan Dollar',
      'BND': 'Brunei Dollar',
      'BOB': 'Bolivian Boliviano',
      'BSD': 'Bahamian Dollar',
      'BTC': 'Bitcoin',
      'BTN': 'Bhutanese Ngultrum',
      'BWP': 'Botswanan Pula',
      'BYN': 'New Belarusian Ruble',
      'BZD': 'Belize Dollar',
      'CDF': 'Congolese Franc',
      'CHF': 'Swiss Franc',
      'CLP': 'Chilean Peso',
      'COP': 'Colombian Peso',
      'CRC': 'Costa Rican Colón',
      'CUC': 'Cuban Convertible Peso',
      'CUP': 'Cuban Peso',
      'CVE': 'Cape Verdean Escudo',
      'CZK': 'Czech Republic Koruna',
      'DJF': 'Djiboutian Franc',
      'DKK': 'Danish Krone',
      'DOP': 'Dominican Peso',
      'DZD': 'Algerian Dinar',
      'EGP': 'Egyptian Pound',
      'ERN': 'Eritrean Nakfa',
      'ETB': 'Ethiopian Birr',
      'FJD': 'Fijian Dollar',
      'FKP': 'Falkland Islands Pound',
      'GEL': 'Georgian Lari',
      'GGP': 'Guernsey Pound',
      'GHS': 'Ghanaian Cedi',
      'GIP': 'Gibraltar Pound',
      'GMD': 'Gambian Dalasi',
      'GNF': 'Guinean Franc',
      'GTQ': 'Guatemalan Quetzal',
      'GYD': 'Guyanaese Dollar',
      'HKD': 'Hong Kong Dollar',
      'HNL': 'Honduran Lempira',
      'HRK': 'Croatian Kuna',
      'HTG': 'Haitian Gourde',
      'HUF': 'Hungarian Forint',
      'IDR': 'Indonesian Rupiah',
      'ILS': 'Israeli New Sheqel',
      'IMP': 'Manx pound',
      'IQD': 'Iraqi Dinar',
      'IRR': 'Iranian Rial',
      'ISK': 'Icelandic Króna',
      'JEP': 'Jersey Pound',
      'JMD': 'Jamaican Dollar',
      'JOD': 'Jordanian Dinar',
      'KES': 'Kenyan Shilling',
      'KGS': 'Kyrgystani Som',
      'KHR': 'Cambodian Riel',
      'KMF': 'Comorian Franc',
      'KPW': 'North Korean Won',
      'KWD': 'Kuwaiti Dinar',
      'KYD': 'Cayman Islands Dollar',
      'KZT': 'Kazakhstani Tenge',
      'LAK': 'Laotian Kip',
      'LBP': 'Lebanese Pound',
      'LKR': 'Sri Lankan Rupee',
      'LRD': 'Liberian Dollar',
      'LSL': 'Lesotho Loti',
      'LYD': 'Libyan Dinar',
      'MAD': 'Moroccan Dirham',
      'MDL': 'Moldovan Leu',
      'MGA': 'Malagasy Ariary',
      'MKD': 'Macedonian Denar',
      'MMK': 'Myanma Kyat',
      'MNT': 'Mongolian Tugrik',
      'MOP': 'Macanese Pataca',
      'MRU': 'Mauritanian Ouguiya',
      'MUR': 'Mauritian Rupee',
      'MVR': 'Maldivian Rufiyaa',
      'MWK': 'Malawian Kwacha',
      'MXN': 'Mexican Peso',
      'MYR': 'Malaysian Ringgit',
      'MZN': 'Mozambican Metical',
      'NAD': 'Namibian Dollar',
      'NGN': 'Nigerian Naira',
      'NIO': 'Nicaraguan Córdoba',
      'NOK': 'Norwegian Krone',
      'NPR': 'Nepalese Rupee',
      'NZD': 'New Zealand Dollar',
      'OMR': 'Omani Rial',
      'PAB': 'Panamanian Balboa',
      'PEN': 'Peruvian Nuevo Sol',
      'PGK': 'Papua New Guinean Kina',
      'PHP': 'Philippine Peso',
      'PLN': 'Polish Zloty',
      'PYG': 'Paraguayan Guarani',
      'QAR': 'Qatari Rial',
      'RON': 'Romanian Leu',
      'RSD': 'Serbian Dinar',
      'RWF': 'Rwandan Franc',
      'SBD': 'Solomon Islands Dollar',
      'SCR': 'Seychellois Rupee',
      'SDG': 'Sudanese Pound',
      'SEK': 'Swedish Krona',
      'SGD': 'Singapore Dollar',
      'SHP': 'Saint Helena Pound',
      'SLL': 'Sierra Leonean Leone',
      'SOS': 'Somali Shilling',
      'SRD': 'Surinamese Dollar',
      'SSP': 'South Sudanese Pound',
      'STD': 'São Tomé and Príncipe Dobra',
      'STN': 'São Tomé and Príncipe Dobra',
      'SVC': 'Salvadoran Colón',
      'SYP': 'Syrian Pound',
      'SZL': 'Swazi Lilangeni',
      'THB': 'Thai Baht',
      'TJS': 'Tajikistani Somoni',
      'TMT': 'Turkmenistani Manat',
      'TND': 'Tunisian Dinar',
      'TOP': 'Tongan Pa\'anga',
      'TTD': 'Trinidad and Tobago Dollar',
      'TWD': 'New Taiwan Dollar',
      'TZS': 'Tanzanian Shilling',
      'UAH': 'Ukrainian Hryvnia',
      'UGX': 'Ugandan Shilling',
      'UYU': 'Uruguayan Peso',
      'UZS': 'Uzbekistan Som',
      'VEF': 'Venezuelan Bolívar Fuerte',
      'VES': 'Sovereign Bolivar',
      'VND': 'Vietnamese Dong',
      'VUV': 'Vanuatu Vatu',
      'WST': 'Samoan Tala',
      'XAF': 'CFA Franc BEAC',
      'XAG': 'Silver (troy ounce)',
      'XAU': 'Gold (troy ounce)',
      'XCD': 'East Caribbean Dollar',
      'XDR': 'Special Drawing Rights',
      'XOF': 'CFA Franc BCEAO',
      'XPD': 'Palladium',
      'XPF': 'CFP Franc',
      'XPT': 'Platinum',
      'YER': 'Yemeni Rial',
      'ZMW': 'Zambian Kwacha',
      'ZWL': 'Zimbabwean Dollar',
    };
    return names[currencyCode] ?? currencyCode;
  }
}
