import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Vista 2: Predicción de género con https://api.genderize.io
/// ismael Polanco
/// 2021-0293
class GenderScreen extends StatefulWidget {
  const GenderScreen({super.key});

  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  String? _error;
  String? _name;
  String? _gender; // 'male' | 'female' | null
  double? _probability;

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _gender = null;
    });
    try {
      final uri = Uri.parse('https://api.genderize.io/?name=$name');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _name = data['name'];
          _gender = data['gender'];
          _probability = (data['probability'] as num?)?.toDouble();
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

  @override
  Widget build(BuildContext context) {
    final isMale = _gender == 'male';
    final hasResult = _gender != null;
    final resultColor = isMale ? Colors.blue : Colors.pink;

    return Scaffold(
      appBar: AppBar(title: const Text('Predicción de Género')),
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
                prefixIcon: Icon(Icons.person),
              ),
              onSubmitted: (_) => _predict(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _predict,
                icon: const Icon(Icons.search),
                label: const Text('Predecir Género'),
              ),
            ),
            const SizedBox(height: 24),
            if (_loading) const CircularProgressIndicator(),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (!_loading && hasResult)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: resultColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isMale ? Icons.male : Icons.female,
                        size: 110,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _name ?? '',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isMale ? 'Género: Masculino' : 'Género: Femenino',
                        style: const TextStyle(fontSize: 20, color: Colors.white),
                      ),
                      if (_probability != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Probabilidad: ${(_probability! * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(color: Colors.white70),
                          ),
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
