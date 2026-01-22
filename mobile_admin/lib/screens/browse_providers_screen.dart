import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class BrowseProvidersScreen extends StatefulWidget {
  const BrowseProvidersScreen({Key? key}) : super(key: key);

  @override
  State<BrowseProvidersScreen> createState() => _BrowseProvidersScreenState();
}

class _BrowseProvidersScreenState extends State<BrowseProvidersScreen> {
  // Real Guimaras Services & Businesses Data
  final List<Map<String, String>> _allProviders = [
    {
      'name': 'ALUBIHOD COVE RESORT',
      'category': 'HOTEL/BEACH',
      'location': 'NUEVA VALENCIA,GUIMARAS'
    },
    {
      'name': 'RAYMEN BEACH RESORT',
      'category': 'HOTEL/BEACH',
      'location': 'NUEVA VALENCIA,GUIMARAS'
    },
    {
      'name': 'TATLONG PULO ISLAND',
      'category': 'BEACH',
      'location': 'SINAPSAPAN, GUIMARAS'
    },
    {
      'name': 'REDDOORZ SOUTHERN SUITES',
      'category': 'HOTEL',
      'location': 'SAN MIGUEL, JORDAN, GUIMARAS'
    },
    {
      'name': 'JM BACKPACKERS HOME',
      'category': 'HOTEL',
      'location': 'MOSQUEDA VILLAGE,SAN MIGUEL, JORDAN,GUIMARAS'
    },
    {
      'name': 'GUISI LIGHTHOUSE AND BEACH',
      'category': 'BEACH',
      'location': 'BARANGAY DOLORES, NUEVA VALENCIA, GUIMARAS'
    },
    {
      'name': 'THE CLARA BEACH AND GUEST HOUSE',
      'category': 'HOTEL',
      'location': 'SAN LORENZO, GUIMARAS'
    },
    {
      'name': 'TAKLONG ISLAND NATIONAL MARINE RESERVE',
      'category': 'LANDSCAPE/SEASCAPE',
      'location': 'NUEVA VALENCIA,GUIMARAS'
    },
    {
      'name': 'VILLA IGANG BEACH',
      'category': 'BEACH',
      'location': 'NUEVA VALENCIA,GUIMARAS'
    },
    {
      'name': 'CALIFORNIA BEACH',
      'category': 'HOTEL/BEACH',
      'location': 'NUEVA VALENCIA,GUIMARAS'
    },
    {
      'name': 'NATAGO BEACH',
      'category': 'BEACH',
      'location': 'SINAPSAPAN,JORDAN, GUIMARAS'
    },
    {
      'name': 'NATURE\'S EYE RESORT',
      'category': 'BEACH',
      'location': 'NUEVA VALENCIA,GUIMARAS'
    },
    {
      'name': 'COSTA AGUADA ISLAND RESORT',
      'category': 'RESORT',
      'location': 'INAMPULUGAN ISLAND,SIBUNAG, GUIMARAS'
    },
    {
      'name': 'ANDANA RESORT',
      'category': 'RESORT/BEACH/HOTEL',
      'location': 'NUEVA VALENCIA,GUIMARAS'
    },
    {
      'name': 'ZEMKAMPS CHALET',
      'category': 'HOTEL',
      'location': 'NEWSITE, SAN MIGUEL,JORDAN,GUIMARAS'
    },
    {
      'name': 'MANGGADIWA RESORT AND SPA',
      'category': 'HOTEL/BEACH/RESORT',
      'location': 'TANDO, NUEVA VALENCIA, GUIMARAS'
    },
    {
      'name': 'SUN SEA RESORT',
      'category': 'RESORT/HOTEL',
      'location': 'GUIMARAS CIRCUMFERENTIAL RD, NUEVA VALENCIA, GUIMARAS'
    },
    {
      'name': 'TRAPPIST MONASTERY',
      'category': 'CHURCH',
      'location': 'GUIMARAS CIRCUMFERENTIAL ROAD, JORDAN GUIMARAS'
    },
    {
      'name': 'OLIVIA\'S KITCHEN AND ISLAND BREW',
      'category': 'RESTAURANT',
      'location': 'GUIMARAS CIRCUMFERENTIAL ROAD, JORDAN GUIMARAS'
    },
    {
      'name': 'THE PITSTOP RESTAURANT',
      'category': 'RESTAURANT',
      'location': 'OLD SITE, SAN MIGUEL,JORDAN,GUIMARAS'
    },
    {
      'name': 'PITSTOP HOTEL',
      'category': 'HOTEL',
      'location': 'ALAGUISOC, JORDAN, GUIMARAS'
    },
    {
      'name': 'CAFÉ CONCITA',
      'category': 'RESTAURANT',
      'location': 'SAN MIGUEL, JORDAN, GUIMARAS'
    },
    {
      'name': 'LA PUERTA AL PARAISO RESORT',
      'category': 'RESORT/BEACH',
      'location': 'NUEVA VALENCIA,GUIMARAS'
    },
    {
      'name': 'MAGIC ISLAND RESORT',
      'category': 'RESORT',
      'location': 'DUNGCAAN, NUEVA VALENCIA,GUIMARAS'
    },
    {
      'name': 'BALAAN BUKID',
      'category': 'PILGRIMAGE/CHURCH',
      'location': 'BRGY. BALCON MELLIZA,JORDAN,GUIMARAS'
    },
    {
      'name': 'SAN LORENZO WIND FARM',
      'category': 'TOURIST ATTRACTION/LANDMARK',
      'location': 'SAN LORENZO, GUIMARAS'
    },
    {
      'name': 'ROCA ENCANTADA',
      'category': 'BEACH',
      'location': 'BUENAVISTA, GUIMARAS'
    },
    {
      'name': 'TELY\'S BEACH HQ',
      'category': 'RESORT/BEACH',
      'location': 'MANTANGILIHAN BRIDGE, BUENAVISTA, GUIMARAS'
    },
    {
      'name': 'NAVALAS CHURCH',
      'category': 'CHURCH',
      'location': 'BUENAVISTA, GUIMARAS'
    },
    {
      'name': 'SMALLEST PLAZA',
      'category': 'CULTURAL LANDMARK',
      'location': 'HOSKYN ROAD, POBLACION,JORDAN,GUIMARAS'
    },
    {
      'name': 'ST.MICHAEL THE ARCHANGEL PARISH',
      'category': 'CHURCH',
      'location': 'GUIMARAS CIRCUMFERENTIAL ROAD, JORDAN GUIMARAS'
    },
    {
      'name': 'ST.JOHN THE BAPTIST CHURCH',
      'category': 'CHURCH',
      'location': 'GUIMARAS CIRCUMFERENTIAL ROAD, JORDAN GUIMARAS'
    },
    {
      'name': 'HOLY FAMILY HILLS',
      'category': 'PILGRIMAGE/CHURCH',
      'location': 'SAN LORENZO, GUIMARAS'
    },
    {
      'name': 'STO. NIÑO CATHOLIC CHURCH',
      'category': 'CHURCH',
      'location': 'BUENAVISTA, GUIMARAS'
    },
    {
      'name': 'ROMAN CATHOLIC CHURCH',
      'category': 'CHURCH',
      'location': 'NUEVA VALENCIA,GUIMARAS'
    },
  ];

  late List<dynamic> _providers;
  bool _isLoading = false;
  String _searchQuery = '';
  String? _selectedMunicipality;

  final List<String> _municipalities = [
    'All',
    'Buenavista',
    'Jordan',
    'Nueva Valencia',
    'San Lorenzo',
    'Sibunag',
  ];

  @override
  void initState() {
    super.initState();
    _providers = _allProviders;
    _loadProviders();
  }

  Future<void> _loadProviders() async {
    // Simulate API call - in production, this would call AuthService.getProviders()
    await Future.delayed(const Duration(milliseconds: 500));
    _filterProviders();
  }

  void _filterProviders() {
    setState(() {
      _providers = _allProviders.where((provider) {
        final nameMatch = provider['name']!
            .toLowerCase()
            .contains(_searchQuery.toLowerCase());
        final municipalityMatch = _selectedMunicipality == null ||
            _selectedMunicipality == 'All' ||
            provider['location']!.contains(_selectedMunicipality!);
        return nameMatch && municipalityMatch;
      }).toList();
    });
  }

  List<dynamic> get _filteredProviders {
    return _providers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Providers'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search providers...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),

                // Municipality filter
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _municipalities.map((municipality) {
                        final isSelected =
                            _selectedMunicipality == municipality ||
                                (_selectedMunicipality == null &&
                                    municipality == 'All');
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            label: Text(municipality),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedMunicipality =
                                    municipality == 'All' ? null : municipality;
                              });
                              _loadProviders();
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Providers list
                Expanded(
                  child: _filteredProviders.isEmpty
                      ? Center(
                          child: Text(
                            _providers.isEmpty
                                ? 'No providers found'
                                : 'No results found',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemCount: _filteredProviders.length,
                          itemBuilder: (context, index) {
                            final provider = _filteredProviders[index];
                            return _buildProviderCard(provider);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildProviderCard(Map<String, dynamic> provider) {
    final category = provider['category'] as String? ?? 'Service';
    final location = provider['location'] as String? ?? 'Guimaras';

    final categoryChips = category.split('/').map((cat) {
      return Chip(
        label: Text(
          cat.trim(),
          style: const TextStyle(fontSize: 11),
        ),
        visualDensity: VisualDensity.compact,
        backgroundColor: Colors.grey[100],
      );
    }).toList() as List<Widget>;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Provider name and category badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    provider['name'] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    border: Border.all(color: Colors.blue[300]!, width: 1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    category.split('/')[0].trim(),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Location with icon
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  size: 16,
                  color: Colors.red[400],
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    location,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Category chips
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: categoryChips,
            ),
            const SizedBox(height: 10),

            // Action button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.blue[400]!),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${provider['name']} details coming soon!'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: Text(
                  'View Details',
                  style: TextStyle(color: Colors.blue[600]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
