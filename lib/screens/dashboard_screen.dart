import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/document_controller.dart';
import '../controllers/reading_session_controller.dart';
import '../services/history_service.dart';
import '../widgets/stat_card.dart';
import 'favorites_screen.dart';
import 'history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int historyCount = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final history = await HistoryService.getHistory();

    if (mounted) {
      setState(() {
        historyCount = history.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<ReadingSessionController>();
    final document = context.watch<DocumentController>();

    final favorites = session.favoriteTexts.length;

    final currentText = document.documentText;

    final wordCount = currentText
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 36),
              _buildStatsGrid(
                wordCount,
                favorites,
                session,
              ),
              const SizedBox(height: 36),

              const Text(
                'Ações rápidas',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),

              const SizedBox(height: 20),

              _buildActionRow(context),

              const SizedBox(height: 36),

              _buildPerformanceCard(wordCount),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF6C63FF),
                Color(0xFF4A6FFF),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.auto_stories,
            color: Colors.white,
            size: 32,
          ),
        ),

        const SizedBox(width: 18),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Visão geral da sua leitura e produtividade.',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(
    int wordCount,
    int favorites,
    ReadingSessionController session,
  ) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: 1.5,
      children: [
        StatCard(
          title: 'Palavras',
          value: '$wordCount',
          subtitle: 'Texto carregado',
          icon: Icons.text_fields,
          color: const Color(0xFF6C63FF),
        ),
        StatCard(
          title: 'Favoritos',
          value: '$favorites',
          subtitle: 'Textos salvos',
          icon: Icons.bookmark,
          color: const Color(0xFFFFB020),
        ),
        StatCard(
          title: 'Histórico',
          value: '$historyCount',
          subtitle: 'Leituras feitas',
          icon: Icons.history,
          color: const Color(0xFF00B894),
        ),
        StatCard(
          title: 'Sessão',
          value: '${session.currentIndex + 1}',
          subtitle: 'Posição atual',
          icon: Icons.menu_book,
          color: const Color(0xFF4A6FFF),
        ),
      ],
    );
  }

  Widget _buildActionRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _actionCard(
            title: 'Favoritos',
            subtitle: 'Acesse salvos',
            icon: Icons.bookmark,
            color: const Color(0xFFFFB020),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
          ),
        ),

        const SizedBox(width: 20),

        Expanded(
          child: _actionCard(
            title: 'Histórico',
            subtitle: 'Leituras anteriores',
            icon: Icons.history,
            color: const Color(0xFF00B894),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceCard(int wordCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6C63FF),
            Color(0xFF4A6FFF),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Desempenho de leitura',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            '$wordCount palavras',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          LinearProgressIndicator(
            value: wordCount == 0
                ? 0
                : (wordCount / 3000).clamp(0.0, 1.0),
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation(
              Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius:
                    BorderRadius.circular(18),
              ),
              child: Icon(
                icon,
                color: color,
                size: 30,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF64748B),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}