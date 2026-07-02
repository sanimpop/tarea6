import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final List<Map<String, String>> _sources = [
    {
      "name": "Acento",
      "url": "https://acento.com.do/wp-json/wp/v2/posts?per_page=3"
    },
    {
      "name": "Noticias SIN",
      "url": "https://noticiassin.com/wp-json/wp/v2/posts?per_page=3"
    },
    {
      "name": "Somos Pueblo",
      "url": "https://somospueblo.com/wp-json/wp/v2/posts?per_page=3"
    },
  ];

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _posts = [];

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  String _stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&#8217;', "'")
        .replaceAll('&#8220;', '"')
        .replaceAll('&#8221;', '"')
        .replaceAll('&hellip;', '...')
        .trim();
  }

  Future<void> _fetchNews() async {
    setState(() {
      _loading = true;
      _error = null;
      _posts.clear();
    });

    try {
      for (final source in _sources) {
        try {
          final response = await http.get(Uri.parse(source["url"]!));

          if (response.statusCode == 200) {
            final List data = jsonDecode(response.body);

            for (final post in data) {
              _posts.add({
                "source": source["name"],
                "title": _stripHtml(post["title"]["rendered"]),
                "excerpt": _stripHtml(post["excerpt"]["rendered"]),
                "link": post["link"],
              });
            }
          }
        } catch (_) {
          // Ignorar errores de una fuente individual
        }
      }

      _posts.sort((a, b) => a["source"].compareTo(b["source"]));
    } catch (e) {
      _error = "No se pudieron obtener las noticias.";
    }

    setState(() {
      _loading = false;
    });
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Noticias Dominicanas"),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchNews,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ListView(
                    children: [
                      const SizedBox(height: 30),
                      Center(child: Text(_error!)),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _posts.length,
                    itemBuilder: (context, index) {
                      final post = _posts[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post["source"],
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                post["title"],
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                post["excerpt"],
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  icon: const Icon(Icons.open_in_new),
                                  label: const Text("Leer noticia"),
                                  onPressed: () => _open(post["link"]),
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}