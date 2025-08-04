import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../services/firestore_service.dart';
import '../models/weather_model.dart';
import '../widgets/current_weather.dart';
import '../widgets/loading_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final FirestoreService _firestoreService = FirestoreService();

  Weather? _weather;
  final TextEditingController _cityController = TextEditingController();
  bool _isLoading = false;
  bool _isSearching = false;
  String? _errorMessage;

  Future<void> _fetchWeather() async {
    if (_cityController.text.isEmpty) {
      setState(() => _errorMessage = 'Please enter a city name');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _weatherService.fetchWeather(_cityController.text);
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
      if (weather != null) {
        await _firestoreService.saveCity(weather.city);
      } else {
        setState(() => _errorMessage = 'City not found. Try again!');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Something went wrong. Please try again later.';
      });
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _cityController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      appBar: AppBar(
        title: _isSearching
            ? Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white70),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  child: TextField(
                    controller: _cityController,
                    autofocus: true,
                    onSubmitted: (_) => _fetchWeather(),
                    decoration: const InputDecoration(
                      hintText: 'Enter city name',
                      hintStyle: TextStyle(color: Colors.black54),
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(color: Colors.black87),
                    cursorColor: Colors.blue,
                  ),
                ),
              )
            : const Text(
                'Atmosfera',
                style: TextStyle(color: Colors.white),
              ),
        backgroundColor: Colors.blue, // Blue header
        elevation: 4,
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: Colors.white,
            ),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: _isLoading
                    ? const LoadingWidget()
                    : _errorMessage != null
                        ? Center(
                            child: Card(
                              color: Colors.red[50],
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(color: Colors.redAccent),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.error_outline,
                                        color: Colors.redAccent),
                                    const SizedBox(width: 12),
                                    Flexible(
                                      child: Text(
                                        _errorMessage!,
                                        style: const TextStyle(
                                          color: Colors.redAccent,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : _weather != null
                            ? CurrentWeather(weather: _weather!)
                            : Center(
                                child: Card(
                                  color: Colors.blue[50],
                                  elevation: 3,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: Colors.blue.shade300,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.cloud_outlined,
                                            size: 48, color: Colors.blue),
                                        const SizedBox(height: 16),
                                        const Text(
                                          'No weather data yet',
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blueAccent),
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          'Search for a city to view the forecast, or use your current location.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.black54),
                                        ),
                                        const SizedBox(height: 20),
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            // TODO: Add current location support
                                          },
                                          icon: const Icon(Icons.my_location),
                                          label: const Text(
                                              "Use Current Location"),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blue,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 20, vertical: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
