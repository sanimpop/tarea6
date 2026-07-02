import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

/// Vista 6: Búsqueda de Pokémon usando https://pokeapi.co
class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final _controller = TextEditingController(text: 'pikachu');
  final _player = AudioPlayer();
  bool _loading = false;
  bool _playingSound = false;
  String? _error;
  Map<String, dynamic>? _pokemon;

  Future<void> _search() async {
    final name = _controller.text.trim().toLowerCase();
    if (name.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _pokemon = null;
    });
    try {
      final uri = Uri.parse('https://pokeapi.co/api/v2/pokemon/$name');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        setState(() => _pokemon = jsonDecode(res.body));
      } else {
        setState(() => _error = 'Pokémon no encontrado');
      }
    } catch (e) {
      setState(() => _error = 'No se pudo conectar: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _playSound(String url) async {
    setState(() => _playingSound = true);
    try {
      await _player.play(UrlSource(url));
    } catch (_) {
      // Ignorar error de reproducción
    } finally {
      if (mounted) setState(() => _playingSound = false);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sprites = _pokemon?['sprites'] as Map<String, dynamic>?;
    final other = sprites?['other'] as Map<String, dynamic>?;
    final officialArt = other?['official-artwork'] as Map<String, dynamic>?;
    final sprite = officialArt?['front_default'] ?? sprites?['front_default'];

    final abilities = (_pokemon?['abilities'] as List?)
            ?.map((a) => a['ability']['name'].toString())
            .toList() ??
        [];

    final cries = _pokemon?['cries'] as Map<String, dynamic>?;
    final cryUrl = cries?['latest'] ?? cries?['legacy'];

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar Pokémon')),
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
                      labelText: 'Nombre del Pokémon',
                      hintText: 'Ej: pikachu',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.catching_pokemon),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _loading ? null : _search,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                  child: const Icon(Icons.search),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading) const CircularProgressIndicator(),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (!_loading && _pokemon != null)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      if (sprite != null)
                        Image.network(
                          sprite,
                          height: 200,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported, size: 120),
                        ),
                      Text(
                        (_pokemon!['name'] as String).toUpperCase(),
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Experiencia base: ${_pokemon!['base_experience']}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Habilidades:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: abilities
                            .map((a) => Chip(
                                  label: Text(a),
                                  backgroundColor: Colors.red.shade50,
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 20),
                      if (cryUrl != null)
                        ElevatedButton.icon(
                          onPressed: _playingSound ? null : () => _playSound(cryUrl),
                          icon: _playingSound
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.volume_up),
                          label: Text(_playingSound ? 'Reproduciendo...' : 'Reproducir sonido'),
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
