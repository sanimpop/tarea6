import 'package:flutter/material.dart';
import 'gender_screen.dart';
import 'age_screen.dart';
import 'universities_screen.dart';
import 'weather_screen.dart';
import 'pokemon_screen.dart';
import 'news_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <_MenuItem>[
      _MenuItem('Predecir Género', 'https://api.genderize.io', Icons.wc, Colors.pink,
          const GenderScreen()),
      _MenuItem('Predecir Edad', 'https://api.agify.io', Icons.cake, Colors.orange,
          const AgeScreen()),
      _MenuItem('Universidades', 'https://api.university.ac.rw', Icons.school, Colors.blue,
          const UniversitiesScreen()),
      _MenuItem('Clima en RD', 'https://api.openweathermap.org/data/2.5/weather', Icons.wb_sunny,
          Colors.amber.shade700, const WeatherScreen()),
      _MenuItem('Buscar Pokémon', 'https://pokeapi.co/api/v2/pokemon', Icons.catching_pokemon,
          Colors.red, const PokemonScreen()),
      _MenuItem('Noticias WordPress', 'https://api.wordpress.org/news/v1/posts/', Icons.newspaper,
          Colors.teal, const NewsScreen()),
      _MenuItem('Acerca de mí', 'https://github.com/sanimpop', Icons.person,
          Colors.deepPurple, const AboutScreen()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('App Multiusos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Imagen de caja de herramientas
          Container(
            height: 170,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: [Colors.indigo.shade50, Colors.indigo.shade100],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Image.asset(
  'caja.png',
  fit: BoxFit.contain,
  errorBuilder: (context, error, stackTrace) => const Center(
    child: Icon(
      Icons.handyman,
      size: 100,
      color: Colors.indigo,
    ),
  ),
),
          ),
          const SizedBox(height: 12),
          const Text(
            'Tu caja de herramientas digital: un poco de todo, en una sola app',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black54),
          ),
          const SizedBox(height: 20),
          ...items.map(
            (item) => Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: item.color.withOpacity(0.15),
                  child: Icon(item.icon, color: item.color),
                ),
                title: Text(item.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(item.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => item.screen),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget screen;
  _MenuItem(this.title, this.subtitle, this.icon, this.color, this.screen);
}
