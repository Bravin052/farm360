import 'package:flutter/material.dart';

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
                'Agricultura de precisão,\ndo campo à decisão.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Planeje o talhão, gere o grid e realize a coleta mesmo sem internet.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              _HomeAction(
                icon: Icons.add_location_alt_outlined,
                title: 'Novo Talhão',
                subtitle: 'Cadastre o perímetro e prepare um novo grid.',
                onTap: () => _comingSoon(context, 'Novo Talhão'),
              ),
              _HomeAction(
                icon: Icons.map_outlined,
                title: 'Talhões',
                subtitle: 'Acesse áreas e grids já cadastrados.',
                onTap: () => _comingSoon(context, 'Talhões'),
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
                title: 'Histórico',
                subtitle: 'Consulte coletas e reutilize a mesma malha.',
                onTap: () => _comingSoon(context, 'Histórico'),
              ),
              const Spacer(),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off_outlined, size: 18),
                  SizedBox(width: 8),
                  Text('Preparado para operação offline'),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  static void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature será implementado na próxima etapa.'),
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
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}