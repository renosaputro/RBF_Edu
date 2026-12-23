import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../ai_tutor/presentation/ai_tutor_provider.dart';

class ScanSoalScreen extends ConsumerStatefulWidget {
  const ScanSoalScreen({super.key});

  @override
  ConsumerState<ScanSoalScreen> createState() => _ScanSoalScreenState();
}

class _ScanSoalScreenState extends ConsumerState<ScanSoalScreen> {
  final _picker = ImagePicker();
  final _ocrTextCtrl = TextEditingController();

  File? _imageFile;
  bool _isProcessing = false;
  String? _errorMsg;

  @override
  void dispose() {
    _ocrTextCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndScan(ImageSource source) async {
    setState(() {
      _errorMsg = null;
      _isProcessing = true;
    });

    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
      );
      if (picked == null) {
        setState(() => _isProcessing = false);
        return;
      }

      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Potong Area Soal',
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
          ),
        ],
      );

      final finalPath = cropped?.path ?? picked.path;
      final file = File(finalPath);

      final inputImage = InputImage.fromFilePath(finalPath);
      final textRecognizer =
          TextRecognizer(script: TextRecognitionScript.latin);
      final recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      if (!mounted) return;
      setState(() {
        _imageFile = file;
        _ocrTextCtrl.text = recognizedText.text.trim();
        _isProcessing = false;
        if (_ocrTextCtrl.text.isEmpty) {
          _errorMsg = 'Teks tidak terbaca. Foto ulang atau ketik manual.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMsg = 'Gagal memproses gambar: $e';
      });
    }
  }

  Future<void> _sendToAiTutor() async {
    final text = _ocrTextCtrl.text.trim();
    if (text.isEmpty && _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Gambar atau teks soal masih kosong.')),
      );
      return;
    }

    final isOnline = ref.read(connectivityProvider).isOnline;
    if (!isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Butuh internet untuk tanya AI.'),
        ),
      );
      return;
    }

    final promptText = text.isNotEmpty
        ? 'Bantu jelaskan langkah penyelesaian soal pada gambar berikut:\n\n$text'
        : 'Tolong baca dan jelaskan langkah penyelesaian soal pada gambar ini.';

    final ok = await ref.read(aiTutorProvider.notifier).sendQuestion(
          promptText,
          imagePath: _imageFile?.path,
        );
    if (ok && mounted) {
      context.go('/ai-tutor');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(connectivityProvider).isOnline;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan OCR')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing
                          ? null
                          : () => _pickAndScan(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_rounded),
                      label: Text(_imageFile == null ? 'Ambil Foto' : 'Foto Ulang'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isProcessing
                          ? null
                          : () => _pickAndScan(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Pilih Gambar'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              if (_isProcessing)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Membaca teks...'),
                      ],
                    ),
                  ),
                ),

              if (_imageFile != null && !_isProcessing) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    _imageFile!,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (_errorMsg != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_errorMsg!),
                ),
              ],

              Text(
                'Hasil Scan',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _ocrTextCtrl,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: 'Teks soal...',
                ),
              ),
              const SizedBox(height: 20),
              if (!isOnline) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Butuh internet untuk tanya AI.',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
              ElevatedButton.icon(
                onPressed:
                    (_isProcessing || !isOnline) ? null : _sendToAiTutor,
                icon: const Icon(Icons.smart_toy_rounded),
                label: Text(isOnline ? 'Tanya AI' : 'Offline'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
