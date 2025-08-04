import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather_model.dart';

class CurrentWeather extends StatelessWidget {
  final Weather weather;

  const CurrentWeather({super.key, required this.weather});

  Map<String, dynamic> _getWeatherIconAndColor(String description) {
    final lowerDesc = description.toLowerCase();

    if (lowerDesc.contains('sun') || lowerDesc.contains('clear')) {
      return {
        'icon': Icons.wb_sunny_rounded,
        'color': Colors.orangeAccent,
        'background': 'assets/house_sunny.png',
      };
    } else if (lowerDesc.contains('cloud')) {
      return {
        'icon': Icons.cloud_rounded,
        'color': Colors.grey,
        'background': 'assets/house_cloudy.png',
      };
    } else if (lowerDesc.contains('rain')) {
      return {
        'icon': Icons.beach_access_rounded,
        'color': Colors.blue,
        'background': 'assets/house_rainy.png',
      };
    } else if (lowerDesc.contains('storm') || lowerDesc.contains('thunder')) {
      return {
        'icon': Icons.thunderstorm_rounded,
        'color': Colors.deepPurple,
        'background': 'assets/house_stormy.png',
      };
    } else if (lowerDesc.contains('snow')) {
      return {
        'icon': Icons.ac_unit_rounded,
        'color': Colors.lightBlueAccent,
        'background': 'assets/house_snowy.png',
      };
    } else if (lowerDesc.contains('fog') || lowerDesc.contains('mist')) {
      return {
        'icon': Icons.blur_on_rounded,
        'color': Colors.grey.shade400,
        'background': 'assets/house_foggy.png',
      };
    } else {
      return {
        'icon': Icons.wb_cloudy_rounded,
        'color': Colors.blueGrey,
        'background': 'assets/house_cloudy.png',
      };
    }
  }

  String _formatTemperature(double temp) {
    return "$temp°C";
  }

  Map<String, String> _parseWind(String? wind) {
    if (wind == null || wind.isEmpty) {
      return {'direction': 'N', 'speed': '0 km/h'};
    }
    final parts = wind.split(' ');
    String direction = parts.isNotEmpty ? parts[0] : 'N';
    String speed = parts.length > 1 ? parts.sublist(1).join(' ') : '0 km/h';
    return {'direction': direction, 'speed': speed};
  }

  @override
  Widget build(BuildContext context) {
    final weatherIconData = _getWeatherIconAndColor(weather.description);
    final IconData icon = weatherIconData['icon'];
    final Color color = weatherIconData['color'];
    final String backgroundImage = weatherIconData['background'];
    final now = DateTime.now()
        .toUtc()
        .add(const Duration(hours: 5, minutes: 45)); // 07:52 PM +0545
    final formattedDateTime = DateFormat('EEEE, dd MMM yyyy, hh:mm a')
        .format(now); // e.g., "Sunday, 03 Aug 2025, 07:52 PM"
    final windData = _parseWind('SW 14 km/h');

    return Card(
      margin: const EdgeInsets.all(16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      elevation: 10,
      clipBehavior: Clip.hardEdge,
      child: Container(
        height: 560,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          image: DecorationImage(
            image: AssetImage(backgroundImage),
            fit: BoxFit.cover,
            opacity: 0.15,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        weather.city, // Display dynamic city name
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                      ),
                      Text(
                        formattedDateTime,
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _formatTemperature(weather.temperature),
                style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 4),
              Text(
                'Feels like ${_formatTemperature(weather.temperature - 2)}',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey.shade700),
              ),
              Center(child: Icon(icon, size: 156, color: color)),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.air, size: 20, color: Colors.blueGrey),
                  const SizedBox(width: 6),
                  Text(
                    '${windData['direction']} wind, ${windData['speed']}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Spacer(),
                  Column(
                    children: [
                      Image.network(
                          'http://openweathermap.org/img/wn/${weather.icon}@2x.png',
                          width: 50,
                          height: 50),
                      Image.network(
                          'http://openweathermap.org/img/wn/01d@2x.png',
                          width: 50,
                          height: 50),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
