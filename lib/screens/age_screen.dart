import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Vita 3: Predicción de edad con https://api.agify.io
class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  String? _error;
  String? _name;
  int? _age;

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _age = null;
    });
    try {
      final uri = Uri.parse('https://api.agify.io/?name=$name');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _name = data['name'];
          _age = data['age'];
        });
      } else {
        setState(() => _error = 'Error al consultar el servicio (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _error = 'No se pudo conectar: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Map<String, dynamic> _category(int age) {
    if (age < 18) {
      return {
        'label': 'Joven',
        'icon': Icons.emoji_people,
        'color': Colors.green,
      };
    } else if (age < 60) {
      return {
        'label': 'Adulto',
        'icon': Icons.person,
        'color': Colors.blue,
      };
    } else {
      return {
        'label': 'Anciano',
        'icon': Icons.elderly,
        'color': Colors.deepOrange,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final cat = _age != null ? _category(_age!) : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Predicción de Edad')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                labelText: 'Nombre de la persona',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
              ),
              onSubmitted: (_) => _predict(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _predict,
                icon: const Icon(Icons.search),
                label: const Text('Predecir Edad'),
              ),
            ),
            const SizedBox(height: 24),
            if (_loading) const CircularProgressIndicator(),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (!_loading && cat != null)
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: (cat['color'] as Color).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: cat['color'] as Color, width: 2),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(cat['icon'] as IconData,
                          size: 120, color: cat['color'] as Color),
                      const SizedBox(height: 16),
                      Text(_name ?? '',
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Edad estimada: $_age años',
                          style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 8),
                      Text(
                        cat['label'] as String,
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: cat['color'] as Color),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
/// ismael Polanco
/// 2021-0293