import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:xml/xml.dart';

void main() {
  runApp(const Farm360App());
}

class Farm360App extends StatelessWidget {
  const Farm360App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Farm360 by ALVO',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm360 by ALVO'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Text(
                'Agricultura de precisÃ£o,\ndo campo Ã  decisÃ£o.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Planeje o talhÃ£o, gere o grid e realize a coleta mesmo sem internet.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              _HomeAction(
                icon: Icons.add_location_alt_outlined,
                title: 'Novo TalhÃ£o',
                subtitle: 'Cadastre o perÃ­metro e prepare um novo grid.',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NewFieldPage(),
                    ),
                  );
                },
              ),

              _HomeAction(
                icon: Icons.map_outlined,
                title: 'TalhÃµes',
                subtitle: 'Acesse Ã¡reas e grids jÃ¡ cadastrados.',
                onTap: () => _comingSoon(context, 'TalhÃµes'),
              ),

              _HomeAction(
                icon: Icons.gps_fixed,
                title: 'Coleta em Campo',
                subtitle:
                    'Navegue pelos pontos e registre as amostras offline.',
                onTap: () => _comingSoon(context, 'Coleta em Campo'),
              ),

              _HomeAction(
                icon: Icons.history,
                title: 'HistÃ³rico',
                subtitle: 'Consulte coletas e reutilize a mesma malha.',
                onTap: () => _comingSoon(context, 'HistÃ³rico'),
              ),

              const Spacer(),

              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off_outlined, size: 18),
                  SizedBox(width: 8),
                  Text('Preparado para operaÃ§Ã£o offline'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature serÃ¡ implementado na prÃ³xima etapa.'),
      ),
    );
  }
}

class NewFieldPage extends StatefulWidget {
  const NewFieldPage({super.key});

  @override
  State<NewFieldPage> createState() => _NewFieldPageState();
}

class _NewFieldPageState extends State<NewFieldPage> {
  final _nameController = TextEditingController();
  final _propertyController = TextEditingController();
  final _gridController = TextEditingController(text: '1.5');
  final _notesController = TextEditingController();

  List<LatLng> _perimeter = [];
  String? _importedFileName;

  @override
  void dispose() {
    _nameController.dispose();
    _propertyController.dispose();
    _gridController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _importPerimeter() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['kml', 'kmz'],
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();
      final fileName = file.name.toLowerCase();

      String kmlText;

      if (fileName.endsWith('.kml')) {
        kmlText = utf8.decode(bytes, allowMalformed: true);
      } else if (fileName.endsWith('.kmz')) {
        kmlText = _extractKmlFromKmz(bytes);
      } else {
        _showMessage('Formato nÃ£o suportado.');
        return;
      }

      final points = _parsePolygonCoordinates(kmlText);

      if (points.length < 3) {
        _showMessage('Nenhum perÃ­metro vÃ¡lido foi encontrado no arquivo.');
        return;
      }

      setState(() {
        _perimeter = points;
        _importedFileName = file.name;
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PerimeterMapPage(
            perimeter: _perimeter,
            fileName: _importedFileName ?? 'PerÃ­metro',
          ),
        ),
      );
    } catch (e) {
      _showMessage('Erro ao importar o perÃ­metro: $e');
    }
  }

  String _extractKmlFromKmz(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);

    for (final entry in archive.files) {
      if (entry.isFile && entry.name.toLowerCase().endsWith('.kml')) {
        final data = entry.content as List<int>;
        return utf8.decode(data, allowMalformed: true);
      }
    }

    throw Exception('Nenhum arquivo KML encontrado dentro do KMZ.');
  }

  List<LatLng> _parsePolygonCoordinates(String kmlText) {
    final document = XmlDocument.parse(kmlText);
    final coordinateElements = document.findAllElements('coordinates').toList();

    for (final element in coordinateElements) {
      final text = element.innerText.trim();

      if (text.isEmpty) continue;

      final parsed = <LatLng>[];
      final chunks = text.split(RegExp(r'\s+'));

      for (final chunk in chunks) {
        final parts = chunk.split(',');

        if (parts.length < 2) continue;

        final lon = double.tryParse(parts[0]);
        final lat = double.tryParse(parts[1]);

        if (lat != null && lon != null) {
          parsed.add(LatLng(lat, lon));
        }
      }

      if (parsed.length >= 3) {
        return parsed;
      }
    }

    return [];
  }

  void _drawPerimeter() {
    _showMessage('O desenho manual serÃ¡ implementado na prÃ³xima etapa.');
  }

  void _continueToGrid() {
    if (_nameController.text.trim().isEmpty) {
      _showMessage('Informe o nome do talhÃ£o.');
      return;
    }

    if (_perimeter.length < 3) {
      _showMessage('Importe ou desenhe o perÃ­metro antes de gerar o grid.');
      return;
    }

    final grid = double.tryParse(
      _gridController.text.replaceAll(',', '.'),
    );

    if (grid == null || grid <= 0) {
      _showMessage('Informe um valor vÃ¡lido de hectares por ponto.');
      return;
    }

    _showMessage(
      'TalhÃ£o pronto para gerar grid de ${grid.toStringAsFixed(2)} ha/ponto.',
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo TalhÃ£o'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'IdentificaÃ§Ã£o da Ã¡rea',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: _propertyController,
                decoration: const InputDecoration(
                  labelText: 'Propriedade',
                  hintText: 'Ex.: Fazenda Santa Maria',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.agriculture_outlined),
                ),
              ),

              const SizedBox(height: 14),

              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome do talhÃ£o',
                  hintText: 'Ex.: TalhÃ£o 01',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.map_outlined),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'PerÃ­metro',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: _importPerimeter,
                icon: const Icon(Icons.upload_file_outlined),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Importar perÃ­metro KML/KMZ'),
                ),
              ),

              if (_importedFileName != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Arquivo: $_importedFileName',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text('${_perimeter.length} vÃ©rtices identificados'),
              ],

              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: _drawPerimeter,
                icon: const Icon(Icons.gesture),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Desenhar perÃ­metro no mapa'),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'ConfiguraÃ§Ã£o da amostragem',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: _gridController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Hectares por ponto',
                  hintText: 'Ex.: 1,5',
                  suffixText: 'ha/ponto',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.grid_on_outlined),
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'ObservaÃ§Ãµes',
                  hintText: 'InformaÃ§Ãµes adicionais sobre o talhÃ£o',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),

              const SizedBox(height: 28),

              FilledButton.icon(
                onPressed: _continueToGrid,
                icon: const Icon(Icons.arrow_forward),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  child: Text(
                    'Continuar para o Grid',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PerimeterMapPage extends StatelessWidget {
  const PerimeterMapPage({
    super.key,
    required this.perimeter,
    required this.fileName,
  });

  final List<LatLng> perimeter;
  final String fileName;

  LatLng get _center {
    double lat = 0;
    double lon = 0;

    for (final p in perimeter) {
      lat += p.latitude;
      lon += p.longitude;
    }

    return LatLng(
      lat / perimeter.length,
      lon / perimeter.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PerÃ­metro importado'),
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _center,
                initialZoom: 16,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.farm360',
                ),
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: perimeter,
                      borderStrokeWidth: 3,
                      color: Colors.green.withValues(alpha: 0.15),
                      borderColor: Colors.green,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  fileName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text('${perimeter.length} vÃ©rtices carregados'),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.check),
                  label: const Text('Usar este perÃ­metro'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeAction extends StatelessWidget {
  const _HomeAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 8,
        ),
        leading: Icon(icon, size: 30),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
