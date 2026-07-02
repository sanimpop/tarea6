import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

/// Vista 4: Universidades por país usando https://api.university.ac.rw
/// se uso esta api por que la suya estaba caida
class UniversitiesScreen extends StatefulWidget {
  const UniversitiesScreen({super.key});

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen> {
  final _controller = TextEditingController(text: 'Dominican Republic');
  bool _loading = false;
  String? _error;
  List<dynamic> _universities = [];

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    final country = _controller.text.trim();
    if (country.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _universities = [];
    });
    try {
      final query = Uri.encodeQueryComponent(country);
      final uri = Uri.parse('http://universities.hipolabs.com/search?country=$query');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() => _universities = data is List ? data : []);
      } else {
        setState(() => _error = 'Error al consultar el servicio (${res.statusCode})');
      }
    } catch (e) {
      setState(() => _error = 'No se pudo conectar: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Universidades por País')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      labelText: 'País (en inglés)',
                      hintText: 'Ej: Dominican Republic',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.public),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _loading ? null : _search,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: const Icon(Icons.search),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading) const CircularProgressIndicator(),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (!_loading && _universities.isEmpty && _error == null)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Text('No se encontraron universidades para ese país.'),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: _universities.length,
                itemBuilder: (context, index) {
                  final uni = _universities[index] as Map<String, dynamic>;
                  final name = uni['name']?.toString() ?? 'Sin nombre';
                  final domains =
                      (uni['domains'] as List?)?.join(', ') ?? 'N/A';
                  final webPages = (uni['web_pages'] as List?) ?? [];
                  final webPage =
                      webPages.isNotEmpty ? webPages[0].toString() : null;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.blueAccent,
                        child: Icon(Icons.school, color: Colors.white),
                      ),
                      title: Text(name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Dominio: $domains'),
                      trailing: webPage != null
                          ? IconButton(
                              icon: const Icon(Icons.open_in_new),
                              tooltip: 'Visitar sitio web',
                              onPressed: () => _openLink(webPage),
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
