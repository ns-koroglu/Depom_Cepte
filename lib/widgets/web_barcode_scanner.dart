

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';





class WebBarcodeScannerScreen extends StatefulWidget {
  const WebBarcodeScannerScreen({super.key});

  @override
  State<WebBarcodeScannerScreen> createState() =>
      _WebBarcodeScannerScreenState();
}

class _WebBarcodeScannerScreenState extends State<WebBarcodeScannerScreen> {
  
  final MobileScannerController _controller = MobileScannerController(
    
    torchEnabled: false,
    
    detectionSpeed: DetectionSpeed.normal,
    detectionTimeoutMs: 1000,
  );

  
  bool _isProcessing = false;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      await _controller.start();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Kamera başlatma hatası: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barkodu Tara'),
        actions: [
          
          IconButton(
            icon: Icon(
              _isCameraInitialized
                  ? Icons.camera_alt
                  : Icons.camera_alt_outlined,
              color: _isCameraInitialized ? Colors.white : Colors.red,
            ),
            tooltip: _isCameraInitialized ? 'Kamera Aktif' : 'Kamera Kapalı',
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          
          MobileScanner(
            controller: _controller,
            
            errorBuilder: (context, error, child) {
              final errorMessage = error.errorDetails?.message ??
                  'Bilinmeyen bir kamera hatası.';
              return _buildErrorOverlay(errorMessage);
            },

            
            placeholderBuilder: (context, child) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Kamera başlatılıyor...'),
                  ],
                ),
              );
            },

            
            onDetect: (capture) {
              _handleBarcodeDetection(capture);
            },
          ),

          
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.qr_code_scanner,
                    color: Colors.green.withOpacity(0.7),
                    size: 50,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Barkodu bu alana hizalayın',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          blurRadius: 10,
                          color: Colors.black,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    _isCameraInitialized
                        ? 'Kamera hazır - Barkodu tarayıcıya doğru tutun'
                        : 'Kamera başlatılıyor...',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  if (_isProcessing)
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.green),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Barkod işleniyor...',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          
          _showManualBarcodeDialog();
        },
        tooltip: 'Manuel Barkod Girişi',
        child: const Icon(Icons.keyboard),
      ),
    );
  }

  void _handleBarcodeDetection(BarcodeCapture capture) {
    if (_isProcessing || !_isCameraInitialized) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? code = barcodes.first.rawValue;
    if (code != null && code.trim().isNotEmpty) {
      setState(() {
        _isProcessing = true;
      });

      
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          
          Navigator.of(context).pop(code.trim());
        }
      });
    }
  }

  void _showManualBarcodeDialog() {
    final TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manuel Barkod Girişi'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Barkod numarasını girin',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              final code = controller.text.trim();
              if (code.isNotEmpty) {
                Navigator.of(context)
                  ..pop()
                  ..pop(code);
              }
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  
  Widget _buildErrorOverlay(String message) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.symmetric(horizontal: 30),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 50),
            const SizedBox(height: 16),
            const Text(
              'Kamera Hatası',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Kameraya erişilemiyor. Lütfen tarayıcınızdan bu site için kamera izinlerini kontrol edin.\n\nHata Detayı: $message',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Column(
              children: [
                ElevatedButton(
                  onPressed: () => _initializeCamera(),
                  child: const Text('Tekrar Dene'),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Geri Dön'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    
    _controller.dispose();
    super.dispose();
  }
}
