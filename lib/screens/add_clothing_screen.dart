import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/ai_service.dart';
import '../services/image_service.dart';
import '../services/clothing_service.dart';

class AddClothingScreen extends StatefulWidget {
  const AddClothingScreen({super.key});

  @override
  State<AddClothingScreen> createState() => _AddClothingScreenState();
}

class _AddClothingScreenState extends State<AddClothingScreen> {
  static const _green = Color(0xFF183C32);
  static const _ivory = Color(0xFFF5F3EE);
  static const _gold = Color(0xFF8A7860);
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _brand = TextEditingController();
  final _size = TextEditingController();
  final _price = TextEditingController();
  final _images = ImageService();
  final _ai = AiService();
  final _clothes = ClothingService();
  Uint8List? _bytes;
  AiClassificationResult? _result;
  String? _error;
  bool _analyzing = false;
  bool _saving = false;
  bool get _busy => _analyzing || _saving;

  Future<void> _pick() async {
    if (_busy) return;
    setState(() {
      _analyzing = true;
      _error = null;
    });
    try {
      final file = await _images.pickImage();
      if (!mounted || file == null) return;
      setState(() {
        _bytes = null;
        _result = null;
      });
      final bytes = await _images.compressImage(file);
      if (!mounted) return;
      setState(() => _bytes = bytes);
      final result = await _ai.classifyImage(
        imageBytes: bytes,
        fileName: 'clothing.jpg',
      );
      if (!mounted) return;
      setState(() => _result = result);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = 'Impossible de traiter l’image. Vérifiez le serveur IA et réessayez.',
        );
      }
      debugPrint('Image / IA : $e');
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  Future<void> _save() async {
    if (_busy || _bytes == null || _result == null) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _clothes.addClothing(
        title: _title.text,
        category: _result!.category,
        brand: _brand.text,
        size: _size.text,
        price: double.parse(_price.text),
        imageUrl: _images.toBase64(_bytes!),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vêtement ajouté avec succès.'),
          backgroundColor: _green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Enregistrement : $e');
      if (mounted) {
        setState(
          () => _error = 'Enregistrement impossible. Vérifiez la connexion et les permissions Firestore.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _brand.dispose();
    _size.dispose();
    _price.dispose();
    super.dispose();
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool numeric = false,
    int maxLength = 100,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        enabled: !_saving,
        maxLength: maxLength,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        inputFormatters: numeric
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: InputDecoration(
          labelText: label,
          counterText: '',
          filled: true,
          fillColor: _ivory,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) return 'Champ obligatoire';
          if (numeric) {
            final price = double.tryParse(value);
            if (price == null || !price.isFinite || price <= 0) {
              return 'Saisissez un prix positif';
            }
          }
          return null;
        },
      ),
    );
  }

  Widget _imagePanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 300,
            child: _bytes == null
                ? const ColoredBox(
                    color: _ivory,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 64,
                            color: _gold,
                          ),
                          SizedBox(height: 12),
                          Text('Votre nouvelle pièce'),
                        ],
                      ),
                    ),
                  )
                : Image.memory(_bytes!, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pick,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(
            _bytes == null
                ? 'Sélectionner une image'
                : 'Changer ou réanalyser l’image',
          ),
        ),
        if (_analyzing) ...[
          const SizedBox(height: 16),
          const LinearProgressIndicator(color: _green),
          const SizedBox(height: 8),
          const Text(
            'Analyse intelligente en cours…',
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFE1EBE3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome, color: _green),
                  SizedBox(width: 10),
                  Expanded(child: Text('CATÉGORIE DÉTECTÉE PAR IA')),
                  Icon(Icons.lock_outline, color: _green),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _result?.category ?? 'En attente d’analyse',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 25,
                  color: _green,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (_result != null)
                Text(
                  'Score CLIP : ${_result!.confidence.toStringAsFixed(2)} %',
                  style: GoogleFonts.manrope(color: _green),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Les informations.',
          style: GoogleFonts.playfairDisplay(fontSize: 28, color: _green),
        ),
        const SizedBox(height: 24),
        _field('Titre du vêtement', _title),
        _field('Taille (ex. M, 42)', _size, maxLength: 20),
        _field('Marque', _brand),
        _field('Prix (DH)', _price, numeric: true, maxLength: 9),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        SizedBox(
          height: 58,
          child: ElevatedButton.icon(
            onPressed: _busy || _result == null ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(_saving ? 'Enregistrement…' : 'Valider'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ivory,
      appBar: AppBar(
        backgroundColor: _ivory,
        foregroundColor: _green,
        centerTitle: true,
        title: Text(
          'MARKET.',
          style: GoogleFonts.playfairDisplay(
            letterSpacing: 4,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final desktop = constraints.maxWidth >= 850;
            return SingleChildScrollView(
              padding: EdgeInsets.all(desktop ? 40 : 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MARKET STUDIO / NEW COLLECTION',
                          style: GoogleFonts.manrope(
                            color: _gold,
                            letterSpacing: 2,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Une nouvelle pièce.',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: desktop ? 46 : 36,
                            color: _green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Enrichissez la collection avec notre assistant intelligent.',
                          style: GoogleFonts.manrope(color: _gold),
                        ),
                        const SizedBox(height: 28),
                        Container(
                          padding: EdgeInsets.all(desktop ? 32 : 18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                          ),
                          child: desktop
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: _imagePanel()),
                                    const SizedBox(width: 36),
                                    Expanded(child: _detailsPanel()),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _imagePanel(),
                                    const SizedBox(height: 30),
                                    _detailsPanel(),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 30),
                        Center(
                          child: Text(
                            'MARKET STUDIO',
                            style: GoogleFonts.manrope(
                              color: _green,
                              letterSpacing: 4,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
