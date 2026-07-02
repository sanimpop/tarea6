import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Vista 8: Acerca de mí (foto y datos de contacto para trabajo)
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de mí')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Image.asset(
  'assets/foto.jpg',
  width: 140,
  height: 140,
  fit: BoxFit.contain,
),
          const SizedBox(height: 20),
          const Center(
            child: Text('Ismael Alexander Polanco Perez',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text('Estudiante de Desarrollo de Software de ITLA',
                style: TextStyle(color: Colors.black54)),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.email, color: Colors.indigo),
              title: const Text('Correo electrónico'),
              subtitle: const Text('ismaelpolanco.1102@gmail.com'),
              onTap: () => _open('mailto:ismaelpolanco.1102@gmail.com'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.phone, color: Colors.green),
              title: const Text('Teléfono'),
              subtitle: const Text('+1 (829) 528-3383'),
              onTap: () => _open('https://wa.me/18295283383'),
            ),
          ),
         
          Card(
            child: ListTile(
              leading: const Icon(Icons.code, color: Colors.black87),
              title: const Text('GitHub'),
              subtitle: const Text('github.com/sanimpop'),
              onTap: () => _open('https://github.com/sanimpop'),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '¡Gracias por usar mi app! Si quieres contactarme, puedes hacerlo a través de correo electrónico, teléfono o visitando mi perfil de GitHub.',
            textAlign: TextAlign.center,
            style: TextStyle(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
