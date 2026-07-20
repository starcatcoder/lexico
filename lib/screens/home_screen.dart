import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../controllers/reader_settings_controller.dart';
import '../controllers/document_controller.dart';
import '../controllers/reading_session_controller.dart';
import '../models/reader_settings.dart';
import '../models/document_type.dart';
import '../services/pdf_service.dart';
import '../services/ocr/ocr_service.dart';
import 'reader_screen.dart';

enum HomeLoadingState {
  idle,
  pdf,
  analyzing,
  ocr,
  saving,
  text,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final OCRService _ocrService = OCRService();
  final ImagePicker _picker = ImagePicker();
  
  HomeLoadingState _loadingState = HomeLoadingState.idle;

  String get _loadingMessage {
    switch (_loadingState) {
      case HomeLoadingState.pdf:
        return "Analisando documento PDF...";
      case HomeLoadingState.analyzing:
        return "Organizando documento...";
      case HomeLoadingState.ocr:
        return "Processando OCR e extraindo texto...";
      case HomeLoadingState.saving:
        return "Preparando leitura...";
      case HomeLoadingState.text:
        return "Preparando texto manual...";
      case HomeLoadingState.idle:
        return "";
    }
  }

  // Cores dinâmicas baseadas no Perfil de Leitura selecionado
  Color _getBackgroundColor(ReadingProfile profile) {
    switch (profile) {
      case ReadingProfile.standard:
        return const Color(0xFFF8F7F4);
      case ReadingProfile.adhd:
        return const Color(0xFFF2F5F9);
      case ReadingProfile.dyslexia:
        return const Color(0xFFFFFBE6);
      case ReadingProfile.lowVision:
        return const Color(0xFF121212); // Fundo escuro de alto contraste
    }
  }

  Color _getAccentColor(ReadingProfile profile) {
    switch (profile) {
      case ReadingProfile.standard:
        return const Color(0xFF6D5DFB);
      case ReadingProfile.adhd:
        return const Color(0xFF2563EB);
      case ReadingProfile.dyslexia:
        return const Color(0xFF0284C7);
      case ReadingProfile.lowVision:
        return const Color(0xFFFACC15); // Amarelo de alto contraste
    }
  }

  Future<void> _processAndOpenReader({
    required String text,
    required String id,
  }) async {
    if (text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nenhum texto encontrado")),
      );
      return;
    }

    final document = context.read<DocumentController>();
    final reading = context.read<ReadingSessionController>();

    await document.loadText(text);
    if (!mounted) return;
    reading.loadDocument(text, id: id);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReaderScreen()),
    );
  }

  Future<void> _importPdf() async {
    if (_loadingState != HomeLoadingState.idle) return;

    setState(() => _loadingState = HomeLoadingState.pdf);

    try {
      final pdf = PdfService();
      final result = await pdf.pickAndExtractText();

      if (!mounted) return;
      if (result == null) {
        setState(() => _loadingState = HomeLoadingState.idle);
        return;
      }
      
      if (result.text.trim().isEmpty) {
        setState(() => _loadingState = HomeLoadingState.idle);
        
        if (!mounted) return;
        final useOcr = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("PDF sem texto detectado"),
            content: const Text(
              "Este PDF parece ser escaneado ou não possui texto selecionável. Deseja usar o OCR para extrair o texto?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Usar OCR"),
              ),
            ],
          ),
        );

        if (!mounted) return;
        if (useOcr == true) {
          await _pickAndProcessOcr();
        }
        return;
      }

      setState(() => _loadingState = HomeLoadingState.analyzing);
      await Future.delayed(const Duration(milliseconds: 100));

      if (!mounted) return;
      final document = context.read<DocumentController>();
      final reading = context.read<ReadingSessionController>();

      await document.loadPdf(result);
      if (!mounted) return;

      final cleanTitle = (result.fileName ?? "documento_pdf").replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '');
      final docId = "${cleanTitle}_${DateTime.now().millisecondsSinceEpoch}";

      setState(() => _loadingState = HomeLoadingState.saving);

      reading.loadDocument(result.text, id: docId);

      if (!mounted) return;
      setState(() => _loadingState = HomeLoadingState.idle);

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ReaderScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Erro ao abrir documento"),
          content: Text("Não conseguimos abrir este documento.\n\nDetalhes: $e"),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Entendi"),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loadingState = HomeLoadingState.idle);
      }
    }
  }

  Future<void> _pickAndProcessOcr() async {
    if (_loadingState != HomeLoadingState.idle) return;

    final tipsAccepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Dicas para melhor OCR"),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("✓ Boa iluminação do ambiente"),
            SizedBox(height: 6),
            Text("✓ Página inteira visível na tela"),
            SizedBox(height: 6),
            Text("✓ Câmera reta e estável em relação ao papel"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Continuar"),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (tipsAccepted != true) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF6D5DFB)),
                title: const Text("Tirar foto"),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF6D5DFB)),
              title: const Text("Galeria"),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;
    if (source == null) return;

    final image = await _picker.pickImage(
      source: source,
      maxWidth: 1800,
      maxHeight: 1800,
      imageQuality: 85,
    );
    
    if (image == null) return;
    if (!mounted) return;

    setState(() => _loadingState = HomeLoadingState.ocr);

    try {
      final bytes = await image.readAsBytes();
      if (!mounted) return;

      final result = await _ocrService.processImage(
        bytes: bytes,
        documentId: image.name,
      );

      if (!mounted) return;
      if (!result.success || result.text.length < 10) {
        throw Exception(
          "Pouco texto encontrado. Tente uma foto mais próxima e iluminada.",
        );
      }

      setState(() => _loadingState = HomeLoadingState.saving);

      final cleanTitle = image.name.replaceAll(RegExp(r'\.[^\/\\.]+[\r\n]*$'), '');
      final docId = "ocr_${cleanTitle}_${DateTime.now().millisecondsSinceEpoch}";

      if (!mounted) return;
      setState(() => _loadingState = HomeLoadingState.idle);

      await _processAndOpenReader(text: result.text, id: docId);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingState = HomeLoadingState.idle);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll("Exception: ", "")),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loadingState = HomeLoadingState.idle);
      }
    }
  }

  void _openTextEditor() {
    final TextEditingController controller = TextEditingController();
    bool disposed = false;

    void safeDispose() {
      if (!disposed) {
        disposed = true;
        controller.dispose();
      }
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            if (controller.text.trim().isEmpty) {
              safeDispose();
              Navigator.pop(context);
              return;
            }

            if (!context.mounted) return;
            final confirm = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text("Deseja sair?"),
                content: const Text("Seu texto inserido será perdido."),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text("Continuar editando"),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text("Sair"),
                  ),
                ],
              ),
            );

            if (!context.mounted) return;
            if (confirm == true) {
              safeDispose();
              Navigator.pop(context);
            }
          },
          child: AlertDialog(
            title: const Text("Adicionar texto"),
            content: TextField(
              controller: controller,
              maxLines: 12,
              style: const TextStyle(
                fontSize: 18,
                height: 1.6,
              ),
              decoration: const InputDecoration(
                hintText: "Cole seu texto aqui",
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  if (controller.text.trim().isNotEmpty) {
                    if (!context.mounted) return;
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Deseja sair?"),
                        content: const Text("Seu texto inserido será perdido."),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text("Continuar editando"),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text("Sair"),
                          ),
                        ],
                      ),
                    );
                    if (!context.mounted) return;
                    if (confirm != true) return;
                  }
                  safeDispose();
                  Navigator.pop(context);
                },
                child: const Text("Cancelar"),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.auto_stories, size: 18),
                onPressed: () async {
                  final text = controller.text;
                  if (text.trim().isEmpty) return;
                  safeDispose();
                  Navigator.pop(context);

                  if (!mounted) return;
                  setState(() => _loadingState = HomeLoadingState.text);
                  await Future.delayed(const Duration(milliseconds: 50));

                  if (!mounted) return;
                  setState(() => _loadingState = HomeLoadingState.saving);

                  final docId = "manual_${DateTime.now().millisecondsSinceEpoch}";

                  if (!mounted) return;
                  setState(() => _loadingState = HomeLoadingState.idle);

                  await _processAndOpenReader(
                    text: text,
                    id: docId,
                  );
                },
                label: const Text("Começar leitura"),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ReaderSettingsController>();
    final currentProfile = settings.settings.profile;
    
    final Color currentBg = _getBackgroundColor(currentProfile);
    final Color currentAccent = _getAccentColor(currentProfile);

    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 850;
    final bool isLoading = _loadingState != HomeLoadingState.idle;

    return Scaffold(
      backgroundColor: currentBg,
      appBar: !isDesktop
          ? AppBar(
              backgroundColor: currentProfile == ReadingProfile.lowVision ? const Color(0xFF1E1E1E) : Colors.white,
              elevation: 0,
              iconTheme: IconThemeData(
                color: currentAccent,
              ),
              title: Text(
                "FocusReady",
                style: TextStyle(
                  color: currentProfile == ReadingProfile.lowVision ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      drawer: !isDesktop
          ? Drawer(
              child: _buildSidebarContent(currentAccent, currentProfile),
            )
          : null,
      body: Row(
        children: [
          if (isDesktop) _buildSidebar(currentAccent, currentProfile),
          Expanded(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bem-vinda 👋",
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: currentProfile == ReadingProfile.lowVision ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _documentTypeIndicator(currentAccent, currentProfile),
                      const SizedBox(height: 16),
                      _continueReadingCard(currentAccent, currentProfile),
                      const SizedBox(height: 40),
                      Text(
                        "Perfis de Leitura",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: currentProfile == ReadingProfile.lowVision ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 600) {
                            return Column(
                              children: [
                                _profileCard(
                                  title: "Padrão",
                                  icon: Icons.menu_book,
                                  selected: currentProfile == ReadingProfile.standard,
                                  accentColor: currentAccent,
                                  currentProfile: currentProfile,
                                  onTap: settings.applyStandardProfile,
                                ),
                                const SizedBox(height: 12),
                                _profileCard(
                                  title: "TDAH",
                                  icon: Icons.center_focus_strong,
                                  selected: currentProfile == ReadingProfile.adhd,
                                  accentColor: currentAccent,
                                  currentProfile: currentProfile,
                                  onTap: settings.applyAdhdProfile,
                                ),
                                const SizedBox(height: 12),
                                _profileCard(
                                  title: "Dislexia",
                                  icon: Icons.visibility,
                                  selected: currentProfile == ReadingProfile.dyslexia,
                                  accentColor: currentAccent,
                                  currentProfile: currentProfile,
                                  onTap: settings.applyDyslexiaProfile,
                                ),
                                const SizedBox(height: 12),
                                _profileCard(
                                  title: "Baixa Visão",
                                  icon: Icons.remove_red_eye,
                                  selected: currentProfile == ReadingProfile.lowVision,
                                  accentColor: currentAccent,
                                  currentProfile: currentProfile,
                                  onTap: settings.applyLowVisionProfile,
                                ),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _profileCard(
                                      title: "Padrão",
                                      icon: Icons.menu_book,
                                      selected: currentProfile == ReadingProfile.standard,
                                      accentColor: currentAccent,
                                      currentProfile: currentProfile,
                                      onTap: settings.applyStandardProfile,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _profileCard(
                                      title: "TDAH",
                                      icon: Icons.center_focus_strong,
                                      selected: currentProfile == ReadingProfile.adhd,
                                      accentColor: currentAccent,
                                      currentProfile: currentProfile,
                                      onTap: settings.applyAdhdProfile,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _profileCard(
                                      title: "Dislexia",
                                      icon: Icons.visibility,
                                      selected: currentProfile == ReadingProfile.dyslexia,
                                      accentColor: currentAccent,
                                      currentProfile: currentProfile,
                                      onTap: settings.applyDyslexiaProfile,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _profileCard(
                                      title: "Baixa Visão",
                                      icon: Icons.remove_red_eye,
                                      selected: currentProfile == ReadingProfile.lowVision,
                                      accentColor: currentAccent,
                                      currentProfile: currentProfile,
                                      onTap: settings.applyLowVisionProfile,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 40),
                      Text(
                        "Importar Conteúdo",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: currentProfile == ReadingProfile.lowVision ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 600) {
                            return Column(
                              children: [
                                Semantics(
                                  label: "Importar arquivo PDF",
                                  child: _actionCard(
                                    icon: Icons.picture_as_pdf,
                                    title: "PDF",
                                    subtitle: "Abrir documento",
                                    accentColor: currentAccent,
                                    currentProfile: currentProfile,
                                    onTap: _importPdf,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Semantics(
                                  label: "Extrair texto por OCR",
                                  child: _actionCard(
                                    icon: Icons.camera_alt,
                                    title: "OCR",
                                    subtitle: "Extrair texto",
                                    accentColor: currentAccent,
                                    currentProfile: currentProfile,
                                    onTap: _pickAndProcessOcr,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Semantics(
                                  label: "Adicionar texto manual",
                                  child: _actionCard(
                                    icon: Icons.edit_note,
                                    title: "Texto",
                                    subtitle: "Colar texto",
                                    accentColor: currentAccent,
                                    currentProfile: currentProfile,
                                    onTap: _openTextEditor,
                                  ),
                                ),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(
                                child: Semantics(
                                  label: "Importar arquivo PDF",
                                  child: _actionCard(
                                    icon: Icons.picture_as_pdf,
                                    title: "PDF",
                                    subtitle: "Abrir documento",
                                    accentColor: currentAccent,
                                    currentProfile: currentProfile,
                                    onTap: _importPdf,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Semantics(
                                  label: "Extrair texto por OCR",
                                  child: _actionCard(
                                    icon: Icons.camera_alt,
                                    title: "OCR",
                                    subtitle: "Extrair texto",
                                    accentColor: currentAccent,
                                    currentProfile: currentProfile,
                                    onTap: _pickAndProcessOcr,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Semantics(
                                  label: "Adicionar texto manual",
                                  child: _actionCard(
                                    icon: Icons.edit_note,
                                    title: "Texto",
                                    subtitle: "Colar texto",
                                    accentColor: currentAccent,
                                    currentProfile: currentProfile,
                                    onTap: _openTextEditor,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                if (isLoading)
                  Container(
                    color: Colors.black.withValues(alpha: 0.4),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: currentProfile == ReadingProfile.lowVision ? const Color(0xFF1E1E1E) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: currentAccent,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _loadingMessage,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: currentProfile == ReadingProfile.lowVision ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _documentTypeIndicator(Color accentColor, ReadingProfile currentProfile) {
    final document = context.watch<DocumentController>();

    if (document.metadata == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: currentProfile == ReadingProfile.lowVision ? const Color(0xFF2A2A2A) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          "Nenhum documento carregado",
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: currentProfile == ReadingProfile.lowVision ? Colors.white70 : Colors.black87,
          ),
        ),
      );
    }

    final type = document.metadata!.type;
    IconData icon;
    String label;

    switch (type) {
      case DocumentType.book:
        icon = Icons.menu_book;
        label = "Livro";
        break;
      case DocumentType.document:
        icon = Icons.description;
        label = "Documento";
        break;
      case DocumentType.academic:
        icon = Icons.school;
        label = "Artigo Acadêmico";
        break;
      case DocumentType.table:
        icon = Icons.table_chart;
        label = "Tabela";
        break;
      case DocumentType.unknown:
        icon = Icons.help_outline;
        label = "Desconhecido";
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: accentColor),
          const SizedBox(width: 8),
          Text(
            "Detectado: $label",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _continueReadingCard(Color accentColor, ReadingProfile currentProfile) {
    final document = context.watch<DocumentController>();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Continuar leitura",
            style: TextStyle(
              color: currentProfile == ReadingProfile.lowVision ? Colors.black : Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Continue de onde parou",
            style: TextStyle(
              color: currentProfile == ReadingProfile.lowVision ? Colors.black87 : Colors.white70,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: document.readingProgress,
              minHeight: 8,
              backgroundColor: currentProfile == ReadingProfile.lowVision ? Colors.black26 : Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(currentProfile == ReadingProfile.lowVision ? Colors.black : Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "${(document.readingProgress * 100).toStringAsFixed(0)}%",
            style: TextStyle(
              color: currentProfile == ReadingProfile.lowVision ? Colors.black : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: currentProfile == ReadingProfile.lowVision ? Colors.black : Colors.white,
              foregroundColor: currentProfile == ReadingProfile.lowVision ? Colors.white : accentColor,
            ),
            onPressed: () {
              if (!document.hasDocument) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Nenhum documento carregado")),
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReaderScreen()),
              );
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text("Continuar"),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(Color accentColor, ReadingProfile currentProfile) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: currentProfile == ReadingProfile.lowVision ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          right: BorderSide(color: currentProfile == ReadingProfile.lowVision ? const Color(0xFF333333) : const Color(0xFFE8E8E8)),
        ),
      ),
      child: _buildSidebarContent(accentColor, currentProfile),
    );
  }

  Widget _buildSidebarContent(Color accentColor, ReadingProfile currentProfile) {
    final bool isDark = currentProfile == ReadingProfile.lowVision;

    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.auto_stories,
            color: accentColor,
            size: 40,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "FocusReady",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 40),
        _menuItem(
          icon: Icons.home,
          title: "Início",
          selected: true,
          accentColor: accentColor,
          currentProfile: currentProfile,
          onTap: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
          },
        ),
        _menuItem(
          icon: Icons.library_books,
          title: "Biblioteca",
          accentColor: accentColor,
          currentProfile: currentProfile,
          onTap: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LibraryScreen()),
            );
          },
        ),
        _menuItem(
          icon: Icons.favorite,
          title: "Favoritos",
          accentColor: accentColor,
          currentProfile: currentProfile,
          onTap: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
            Navigator.pushNamed(context, '/favorites');
          },
        ),
        _menuItem(
          icon: Icons.history,
          title: "Histórico",
          accentColor: accentColor,
          currentProfile: currentProfile,
          onTap: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
            Navigator.pushNamed(context, '/history');
          },
        ),
        const Spacer(),
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Icon(
                Icons.psychology,
                color: accentColor,
                size: 36,
              ),
              const SizedBox(height: 8),
              Text(
                "Leitura acessível para TDAH e Dislexia",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    bool selected = false,
    required Color accentColor,
    required ReadingProfile currentProfile,
    VoidCallback? onTap,
  }) {
    final bool isDark = currentProfile == ReadingProfile.lowVision;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: selected ? accentColor.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          color: selected ? accentColor : (isDark ? Colors.white70 : Colors.grey.shade600),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: selected ? accentColor : (isDark ? Colors.white : Colors.black87),
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _profileCard({
    required String title,
    required IconData icon,
    required bool selected,
    required Color accentColor,
    required ReadingProfile currentProfile,
    required VoidCallback onTap,
  }) {
    final bool isDark = currentProfile == ReadingProfile.lowVision;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? accentColor : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? accentColor : (isDark ? const Color(0xFF333333) : const Color(0xFFE8E8E8)),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? (currentProfile == ReadingProfile.lowVision ? Colors.black : Colors.white) : accentColor,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: selected ? (currentProfile == ReadingProfile.lowVision ? Colors.black : Colors.white) : (isDark ? Colors.white : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accentColor,
    required ReadingProfile currentProfile,
    required VoidCallback onTap,
  }) {
    final bool isDark = currentProfile == ReadingProfile.lowVision;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? const Color(0xFF333333) : const Color(0xFFE8E8E8)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final document = context.watch<DocumentController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        title: const Text("Biblioteca"),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF6D5DFB),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Seus Documentos",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: !document.hasDocument
                  ? const Center(
                      child: Text(
                        "Nenhum documento na biblioteca.",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView(
                      children: [
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.description,
                              color: Color(0xFF6D5DFB),
                            ),
                            title: Text(
                              document.metadata?.fileName ?? "Documento Atual",
                            ),
                            subtitle: Text(
                              "Progresso: ${(document.readingProgress * 100).toStringAsFixed(0)}%",
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ReaderScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}