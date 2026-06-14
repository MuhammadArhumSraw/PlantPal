import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:window_size/window_size.dart';
import 'dart:math';

// Plant data model
class PlantMetric {
  final String name;
  final String value;
  final String alertLevel; // 'red', 'yellow', 'green'
  PlantMetric({required this.name, required this.value, required this.alertLevel});
}

class Plant {
  String name;
  String imageUrl;
  String waterStatus;
  String nutrientStatus;
  List<PlantMetric> metrics;
  Plant({
    required this.name,
    required this.imageUrl,
    required this.waterStatus,
    required this.nutrientStatus,
    required this.metrics,
  });
}

// PlantProvider for state management
class PlantProvider extends ChangeNotifier {
  final List<Plant> _plants = [
    Plant(
      name: 'Mustard Plant',
      imageUrl: 'assets/images/mustard.jpeg',
      waterStatus: '9hrs',
      nutrientStatus: 'Not Needed',
      metrics: [
        PlantMetric(name: 'Water Level', value: '9hrs', alertLevel: 'red'),
        PlantMetric(name: 'Nutrients', value: 'Not Needed', alertLevel: 'green'),
        PlantMetric(name: 'Mutation Level', value: 'Low', alertLevel: 'green'),
        PlantMetric(name: 'Weather Condition', value: 'Sunny, 25°C', alertLevel: 'green'),
        PlantMetric(name: 'Pest Detection', value: 'No pests', alertLevel: 'green'),
        PlantMetric(name: 'General Health', value: 'Healthy', alertLevel: 'green'),
      ],
    ),
    Plant(
      name: 'Rose',
      imageUrl: 'assets/images/rose.jpg',
      waterStatus: '5hrs',
      nutrientStatus: 'Needed',
      metrics: [
        PlantMetric(name: 'Water Level', value: '5hrs', alertLevel: 'yellow'),
        PlantMetric(name: 'Nutrients', value: 'Needed', alertLevel: 'yellow'),
        PlantMetric(name: 'Mutation Level', value: 'Medium', alertLevel: 'yellow'),
        PlantMetric(name: 'Weather Condition', value: 'Cloudy, 20°C', alertLevel: 'green'),
        PlantMetric(name: 'Pest Detection', value: 'Aphids detected', alertLevel: 'red'),
        PlantMetric(name: 'General Health', value: 'Needs attention', alertLevel: 'yellow'),
      ],
    ),
  ];

  List<Plant> get plants => _plants;

  void addPlant(Plant plant) {
    _plants.add(plant);
    notifyListeners();
  }

  void updateWaterStatus(int index, String status) {
    _plants[index].waterStatus = status;
    notifyListeners();
  }

  void updateNutrientStatus(int index, String status) {
    _plants[index].nutrientStatus = status;
    notifyListeners();
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    setWindowTitle('PlantPal');
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => PlantProvider(),
      child: const PlantPalApp(),
    ),
  );
}

class PlantPalApp extends StatelessWidget {
  const PlantPalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlantPal',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const MyPlantsScreen(),
    const PremiumScreen(),
    const AIScreen(),
    const CommunityScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.local_florist),
            label: 'My Plants',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Premium',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'AI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Community',
          ),
        ],
      ),
    );
  }
}

class MyPlantsScreen extends StatefulWidget {
  const MyPlantsScreen({super.key});

  @override
  State<MyPlantsScreen> createState() => _MyPlantsScreenState();
}

class _MyPlantsScreenState extends State<MyPlantsScreen> {
  int _currentPage = 0;
  final PageController _pageController = PageController();
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _showAddPlantSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add Plant', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take/Select a Picture'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 16),
              ),
              onPressed: () async {
                Navigator.pop(context);
                final ImagePicker picker = ImagePicker();
                final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  // Get plant name from filename
                  String fileName = image.name;
                  String plantName = fileName.split('.').first;
                  // Generate random metrics
                  final rand = Random();
                  List<String> alertLevels = ['green', 'yellow', 'red'];
                  List<PlantMetric> metrics = [
                    PlantMetric(name: 'Water Level', value: '${rand.nextInt(12) + 1}hrs', alertLevel: alertLevels[rand.nextInt(3)]),
                    PlantMetric(name: 'Nutrients', value: rand.nextBool() ? 'Needed' : 'Not Needed', alertLevel: alertLevels[rand.nextInt(3)]),
                    PlantMetric(name: 'Mutation Level', value: ['Low', 'Medium', 'High'][rand.nextInt(3)], alertLevel: alertLevels[rand.nextInt(3)]),
                    PlantMetric(name: 'Weather Condition', value: ['Sunny', 'Cloudy', 'Rainy'][rand.nextInt(3)] + ', ${rand.nextInt(10) + 20}°C', alertLevel: alertLevels[rand.nextInt(3)]),
                    PlantMetric(name: 'Pest Detection', value: rand.nextBool() ? 'No pests' : 'Pests detected', alertLevel: alertLevels[rand.nextInt(3)]),
                    PlantMetric(name: 'General Health', value: ['Healthy', 'Needs attention', 'Critical'][rand.nextInt(3)], alertLevel: alertLevels[rand.nextInt(3)]),
                  ];
                  Provider.of<PlantProvider>(context, listen: false).addPlant(
                    Plant(
                      name: plantName,
                      imageUrl: image.path,
                      waterStatus: metrics[0].value,
                      nutrientStatus: metrics[1].value,
                      metrics: metrics,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text('Add Manually'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: Colors.green[100],
                foregroundColor: Colors.green[900],
                textStyle: const TextStyle(fontSize: 16),
              ),
              onPressed: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  builder: (context) => const AddPlantSheet(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openPlantDetails(BuildContext context, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlantDetailsScreen(plantIndex: index),
      ),
    );
  }

  void _showMetricDetails(BuildContext context, PlantMetric metric) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(metric.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('Value: ${metric.value}'),
            const SizedBox(height: 8),
            Text('Alert Level: ${metric.alertLevel.toUpperCase()}', style: TextStyle(color: _alertColor(metric.alertLevel))),
          ],
        ),
      ),
    );
  }

  static Color _alertColor(String alertLevel) {
    switch (alertLevel) {
      case 'red':
        return Colors.red;
      case 'yellow':
        return Colors.yellow[700]!;
      case 'green':
      default:
        return Colors.green;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.green[400]),
                child: const Text('Menu', style: TextStyle(color: Colors.white, fontSize: 24)),
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Settings'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About'),
                onTap: () {},
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu),
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    ),
                    Text(
                      'My Plants',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.account_circle, size: 30),
                      onSelected: (value) {
                        // Handle profile actions
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'profile', child: Text('Change Profile')),
                        const PopupMenuItem(value: 'logout', child: Text('Logout')),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Consumer<PlantProvider>(
                    builder: (context, plantProvider, child) {
                      return PageView.builder(
                        controller: _pageController,
                        itemCount: plantProvider.plants.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentPage = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          final plant = plantProvider.plants[index];
                          final filteredMetrics = _searchQuery.isEmpty
                              ? plant.metrics
                              : plant.metrics.where((m) => m.name.toLowerCase().contains(_searchQuery)).toList();
                          return GestureDetector(
                            onTap: () => _openPlantDetails(context, index),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 16),
                                  plant.imageUrl.startsWith('assets/')
                                      ? Image.asset(
                                          plant.imageUrl,
                                          height: 160,
                                          fit: BoxFit.contain,
                                        )
                                      : plant.imageUrl.startsWith('/')
                                          ? Image.file(
                                              File(plant.imageUrl),
                                              height: 160,
                                              fit: BoxFit.contain,
                                            )
                                          : Image.network(
                                              plant.imageUrl,
                                              height: 160,
                                              fit: BoxFit.contain,
                                            ),
                                  const SizedBox(height: 16),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    child: TextField(
                                      controller: _searchController,
                                      decoration: InputDecoration(
                                        hintText: 'Search metrics...',
                                        prefixIcon: const Icon(Icons.search),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                                      ),
                                      onChanged: (value) {
                                        setState(() {
                                          _searchQuery = value.trim().toLowerCase();
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  GridView.builder(
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    itemCount: filteredMetrics.length,
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemBuilder: (context, metricIdx) {
                                      final metric = filteredMetrics[metricIdx];
                                      return GestureDetector(
                                        onTap: () => _showMetricDetails(context, metric),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.85),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(color: Colors.grey[300]!, width: 1.2),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey.withOpacity(0.08),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                CircleAvatar(
                                                  backgroundColor: _alertColor(metric.alertLevel),
                                                  radius: 18,
                                                ),
                                                const SizedBox(height: 12),
                                                Text(
                                                  metric.name,
                                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                                  textAlign: TextAlign.center,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  metric.value,
                                                  style: const TextStyle(fontSize: 13),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Consumer<PlantProvider>(
                  builder: (context, plantProvider, child) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        plantProvider.plants.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentPage == index ? Colors.green : Colors.grey[300],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            Positioned(
              bottom: 24,
              right: 24,
              child: FloatingActionButton(
                onPressed: () => _showAddPlantSheet(context),
                backgroundColor: Colors.green,
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final Color color;
  final String title;
  final String subtitle;
  const _StatusCard({required this.color, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withOpacity(0.15),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            CircleAvatar(backgroundColor: color, radius: 12),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(subtitle, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class AddPlantSheet extends StatefulWidget {
  final Plant? prefill;
  const AddPlantSheet({super.key, this.prefill});

  @override
  State<AddPlantSheet> createState() => _AddPlantSheetState();
}

class _AddPlantSheetState extends State<AddPlantSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _imageUrlController;
  late TextEditingController _waterController;
  late TextEditingController _nutrientController;
  XFile? _pickedImage;
  List<PlantMetric> _metrics = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.prefill?.name ?? '');
    _imageUrlController = TextEditingController(text: widget.prefill?.imageUrl ?? '');
    _waterController = TextEditingController(text: widget.prefill?.waterStatus ?? '');
    _nutrientController = TextEditingController(text: widget.prefill?.nutrientStatus ?? '');
    _metrics = widget.prefill?.metrics ?? [];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageUrlController.dispose();
    _waterController.dispose();
    _nutrientController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _pickedImage = image;
        _imageUrlController.text = image.path;
      });
    }
  }

  void _addPlant(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<PlantProvider>(context, listen: false);
      provider.addPlant(
        Plant(
          name: _nameController.text,
          imageUrl: _pickedImage != null ? _pickedImage!.path : _imageUrlController.text,
          waterStatus: _waterController.text,
          nutrientStatus: _nutrientController.text,
          metrics: _metrics.isNotEmpty
              ? _metrics
              : [
                  PlantMetric(name: 'Water Level', value: _waterController.text, alertLevel: 'green'),
                  PlantMetric(name: 'Nutrients', value: _nutrientController.text, alertLevel: 'green'),
                  PlantMetric(name: 'Mutation Level', value: 'Unknown', alertLevel: 'green'),
                  PlantMetric(name: 'Weather Condition', value: 'Unknown', alertLevel: 'green'),
                  PlantMetric(name: 'Pest Detection', value: 'Unknown', alertLevel: 'green'),
                  PlantMetric(name: 'General Health', value: 'Unknown', alertLevel: 'green'),
                ],
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Add Plant', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _pickImage,
                child: _pickedImage != null
                    ? Image.file(
                        File(_pickedImage!.path),
                        height: 100,
                        fit: BoxFit.cover,
                      )
                    : (widget.prefill?.imageUrl != null && widget.prefill!.imageUrl.isNotEmpty)
                        ? (widget.prefill!.imageUrl.startsWith('/')
                            ? Image.file(
                                File(widget.prefill!.imageUrl),
                                height: 100,
                                fit: BoxFit.cover,
                              )
                            : widget.prefill!.imageUrl.startsWith('assets/')
                                ? Image.asset(
                                    widget.prefill!.imageUrl,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  )
                                : Image.network(
                                    widget.prefill!.imageUrl,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  ))
                        : Container(
                            height: 100,
                            width: 100,
                            color: Colors.grey[200],
                            child: const Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                          ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Plant Name'),
                validator: (value) => value == null || value.isEmpty ? 'Enter plant name' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: 'Image URL (optional)'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _waterController,
                decoration: const InputDecoration(labelText: 'Water Status (e.g. 9hrs)'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nutrientController,
                decoration: const InputDecoration(labelText: 'Nutrient Status (e.g. Needed)'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _addPlant(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text('Add Plant', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlantDetailsScreen extends StatefulWidget {
  final int plantIndex;
  const PlantDetailsScreen({super.key, required this.plantIndex});

  @override
  State<PlantDetailsScreen> createState() => _PlantDetailsScreenState();
}

class _PlantDetailsScreenState extends State<PlantDetailsScreen> {
  late TextEditingController _waterController;
  late TextEditingController _nutrientController;

  @override
  void initState() {
    super.initState();
    final plant = Provider.of<PlantProvider>(context, listen: false).plants[widget.plantIndex];
    _waterController = TextEditingController(text: plant.waterStatus);
    _nutrientController = TextEditingController(text: plant.nutrientStatus);
  }

  @override
  void dispose() {
    _waterController.dispose();
    _nutrientController.dispose();
    super.dispose();
  }

  void _saveStatus() {
    final provider = Provider.of<PlantProvider>(context, listen: false);
    provider.updateWaterStatus(widget.plantIndex, _waterController.text);
    provider.updateNutrientStatus(widget.plantIndex, _nutrientController.text);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final plant = Provider.of<PlantProvider>(context).plants[widget.plantIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text(plant.name),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: plant.imageUrl.startsWith('assets/')
                  ? Image.asset(
                      plant.imageUrl,
                      height: 160,
                      fit: BoxFit.contain,
                    )
                  : plant.imageUrl.startsWith('/')
                      ? Image.file(
                          File(plant.imageUrl),
                          height: 160,
                          fit: BoxFit.contain,
                        )
                      : Image.network(
                          plant.imageUrl,
                          height: 160,
                          fit: BoxFit.contain,
                        ),
            ),
            const SizedBox(height: 24),
            Text('Water Level', style: Theme.of(context).textTheme.titleMedium),
            TextField(
              controller: _waterController,
              decoration: const InputDecoration(hintText: 'e.g. 9hrs'),
            ),
            const SizedBox(height: 16),
            Text('Nutrient Status', style: Theme.of(context).textTheme.titleMedium),
            TextField(
              controller: _nutrientController,
              decoration: const InputDecoration(hintText: 'e.g. Needed'),
            ),
            const SizedBox(height: 24),
            Text('Weather (Mocked)', style: Theme.of(context).textTheme.titleMedium),
            const Text('Sunny, 25°C'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveStatus,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> metrics = [
      {'name': 'Micro-nutrient Deficiency', 'value': 'Iron (Low)', 'alert': 'red'},
      {'name': 'Custom Fertilizer Schedule', 'value': 'Next: 3 days', 'alert': 'yellow'},
      {'name': 'Soil pH', 'value': '6.2', 'alert': 'green'},
      {'name': 'Light Intensity', 'value': 'High', 'alert': 'green'},
      {'name': 'Growth Rate', 'value': 'Normal', 'alert': 'green'},
      {'name': 'Disease Risk', 'value': 'Moderate', 'alert': 'yellow'},
      {'name': 'Water Salinity', 'value': 'Optimal', 'alert': 'green'},
      {'name': 'Root Health', 'value': 'Healthy', 'alert': 'green'},
      {'name': 'Leaf Color Index', 'value': 'Good', 'alert': 'green'},
      {'name': 'Chlorophyll Content', 'value': 'Sufficient', 'alert': 'green'},
      {'name': 'Temperature Stress', 'value': 'None', 'alert': 'green'},
      {'name': 'Humidity Level', 'value': 'Ideal', 'alert': 'green'},
      {'name': 'Soil Moisture', 'value': 'Low', 'alert': 'red'},
      {'name': 'Nutrient Uptake', 'value': 'Efficient', 'alert': 'green'},
      {'name': 'Pest Pressure', 'value': 'Low', 'alert': 'green'},
    ];
    Color alertColor(String alert) {
      switch (alert) {
        case 'red':
          return Colors.red;
        case 'yellow':
          return Colors.yellow[700]!;
        case 'green':
        default:
          return Colors.green;
      }
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Premium Metrics'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: metrics.length,
        itemBuilder: (context, index) {
          final metric = metrics[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: alertColor(metric['alert']!),
                radius: 16,
              ),
              title: Text(metric['name']!),
              subtitle: Text(metric['value']!),
            ),
          );
        },
      ),
    );
  }
}

class AIScreen extends StatefulWidget {
  const AIScreen({super.key});
  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  final List<Map<String, String>> _messages = [];
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  String _getIntroMessage(BuildContext context) {
    final plants = Provider.of<PlantProvider>(context, listen: false).plants;
    int redAlerts = 0;
    int yellowAlerts = 0;
    for (final plant in plants) {
      for (final metric in plant.metrics) {
        if (metric.alertLevel == 'red') redAlerts++;
        if (metric.alertLevel == 'yellow') yellowAlerts++;
      }
    }
    if (redAlerts > 0) {
      return '⚠️ Alert: $redAlerts critical issue(s) detected in your plants!';
    } else if (yellowAlerts > 0) {
      return '⚠️ Notice: $yellowAlerts warning(s) found in your plants.';
    } else {
      return '🌱 All your plants are healthy! You have ${plants.length} plant(s) in your garden.';
    }
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _controller.clear();
      _isLoading = true;
    });
    // Mock AI response
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _messages.add({'role': 'ai', 'content': 'This is a mock AI response for: "$text"'});
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('AI Pal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26)),
        backgroundColor: Colors.white.withOpacity(0.7),
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB7F8DB), Color(0xFF50C878)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Glassmorphism background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB7F8DB), Color(0xFF50C878)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 90),
              // Animated avatar and intro
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.teal[200],
                          child: const Text('🌱', style: TextStyle(fontSize: 32)),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: Text(
                            _getIntroMessage(context),
                            style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Chat area
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isUser = msg['role'] == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.all(18),
                          constraints: const BoxConstraints(maxWidth: 320),
                          decoration: BoxDecoration(
                            gradient: isUser
                                ? const LinearGradient(
                                    colors: [Color(0xFF50C878), Color(0xFFB7F8DB)],
                                    begin: Alignment.topRight,
                                    end: Alignment.bottomLeft,
                                  )
                                : const LinearGradient(
                                    colors: [Color(0xFFB7F8DB), Color(0xFF50C878)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(24),
                              topRight: const Radius.circular(24),
                              bottomLeft: Radius.circular(isUser ? 24 : 0),
                              bottomRight: Radius.circular(isUser ? 0 : 24),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.10),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            msg['content'] ?? '',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.teal[900],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(),
                ),
              // Floating input bar
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(32),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.green[200]!, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            decoration: InputDecoration(
                              hintText: 'Ask me about your plant...',
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            ),
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send, color: Color(0xFF50C878), size: 28),
                          onPressed: _isLoading ? null : _sendMessage,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Floating action button for quick plant health check (optional)
          Positioned(
            bottom: 100,
            right: 32,
            child: FloatingActionButton(
              backgroundColor: const Color(0xFF50C878),
              child: const Icon(Icons.health_and_safety, color: Colors.white),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Quick plant health check coming soon!')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> gardeners = [
      {
        'name': 'Alice',
        'plant': 'Rose',
        'status': 'Watered 2hrs ago',
      },
      {
        'name': 'Bob',
        'plant': 'Mustard Plant',
        'status': 'Needs fertilizer',
      },
      {
        'name': 'Charlie',
        'plant': 'Sunflower',
        'status': 'Healthy',
      },
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FB),
      appBar: AppBar(
        title: const Text('Community', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26)),
        backgroundColor: Colors.white.withOpacity(0.7),
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB7F8DB), Color(0xFF50C878)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Gardeners Near You',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                ),
                IconButton(
                  icon: const Icon(Icons.group_add, color: Color(0xFF50C878)),
                  onPressed: () {},
                  tooltip: 'Invite Friends',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 18,
                crossAxisSpacing: 18,
                childAspectRatio: 0.95,
              ),
              itemCount: gardeners.length,
              itemBuilder: (context, index) {
                final gardener = gardeners[index];
                return Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB7F8DB), Color(0xFF50C878)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.10),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.teal[200],
                          child: Text(gardener['name']![0], style: const TextStyle(color: Colors.white, fontSize: 28)),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          gardener['name']!,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.teal),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          gardener['plant']!,
                          style: const TextStyle(fontSize: 15, color: Colors.teal),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              gardener['status']!.toLowerCase().contains('healthy')
                                  ? Icons.check_circle
                                  : gardener['status']!.toLowerCase().contains('fertilizer')
                                      ? Icons.warning_amber_rounded
                                      : Icons.water_drop,
                              color: gardener['status']!.toLowerCase().contains('healthy')
                                  ? Colors.green
                                  : gardener['status']!.toLowerCase().contains('fertilizer')
                                      ? Colors.orange
                                      : Colors.blue,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              gardener['status']!,
                              style: const TextStyle(fontSize: 13, color: Colors.black87),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
