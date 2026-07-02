import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Vista 5: Clima del día en Santo Domingo, República Dominicana
/// Usamos Open-Meteo (gratuita, sin API key) https://open-meteo.com
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _loading = true;
  String? _error;
  double? _temp;
  double? _wind;
  int? _code;

  // Coordenadas de Santo Domingo
  static const double _lat = 18.4861;
  static const double _lon = -69.9312;

  static const _dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo'
  ];
  static const _meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre'
  ];

  String _fechaHoy() {
    final now = DateTime.now();
    final dia = _dias[now.weekday - 1];
    final mes = _meses[now.month - 1];
    return '$dia, ${now.day} de $mes de ${now.year}';
  }

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$_lat&longitude=$_lon'
        '&current_weather=true&timezone=America%2FSanto_Domingo',
      );
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final current = data['current_weather'];
        setState(() {
          _temp = (current['temperature'] as num).toDouble();
          _wind = (current['windspeed'] as num).toDouble();
          _code = current['weathercode'] as int;
        });
      } else {
        setState(() => _error = 'Error al consultar el clima (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _error = 'No se pudo conectar: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Map<String, dynamic> _describe(int code) {
    if (code == 0) {
      return {'text': 'Cielo despejado', 'icon': Icons.wb_sunny, 'color': Colors.orange};
    }
    if (code <= 3) {
      return {'text': 'Parcialmente nublado', 'icon': Icons.wb_cloudy, 'color': Colors.blueGrey};
    }
    if (code <= 48) {
      return {'text': 'Neblina', 'icon': Icons.foggy, 'color': Colors.grey};
    }
    if (code <= 67) {
      return {'text': 'Lluvia', 'icon': Icons.beach_access, 'color': Colors.indigo};
    }
    if (code <= 77) {
      return {'text': 'Nieve', 'icon': Icons.ac_unit, 'color': Colors.lightBlue};
    }
    if (code <= 82) {
      return {'text': 'Chubascos', 'icon': Icons.grain, 'color': Colors.blue};
    }
    if (code <= 99) {
      return {'text': 'Tormenta eléctrica', 'icon': Icons.thunderstorm, 'color': Colors.deepPurple};
    }
    return {'text': 'Desconocido', 'icon': Icons.help_outline, 'color': Colors.grey};
  }

  @override
  Widget build(BuildContext context) {
    final desc = _code != null ? _describe(_code!) : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Clima en RD')),
      body: RefreshIndicator(
        onRefresh: _fetchWeather,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (!_loading && desc != null)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: (desc['color'] as Color).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    const Text('Santo Domingo, República Dominicana',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(_fechaHoy(), style: const TextStyle(color: Colors.black54)),
                    const SizedBox(height: 24),
                    Icon(desc['icon'] as IconData, size: 110, color: desc['color'] as Color),
                    const SizedBox(height: 12),
                    Text('${_temp?.toStringAsFixed(1)} °C',
                        style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
                    Text(desc['text'] as String, style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.air, size: 20, color: Colors.black54),
                        const SizedBox(width: 6),
                        Text('Viento: ${_wind?.toStringAsFixed(1)} km/h'),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
