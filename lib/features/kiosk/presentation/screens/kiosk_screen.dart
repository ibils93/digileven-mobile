import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/kiosk_provider.dart';

class KioskScreen extends ConsumerStatefulWidget {
  const KioskScreen({super.key});

  @override
  ConsumerState<KioskScreen> createState() => _KioskScreenState();
}

class _KioskScreenState extends ConsumerState<KioskScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterTts _flutterTts = FlutterTts();
  final TextEditingController _nisnController = TextEditingController();
  bool _isScanning = true;

  @override
  void initState() {
    super.initState();
    _initTts();
    _scannerController.start();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('id-ID');
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5);
  }

  Future<void> _playBeep() async {
    await _audioPlayer.play(AssetSource('sounds/beep.mp3'));
  }

  Future<void> _playSuccess() async {
    await _audioPlayer.play(AssetSource('sounds/success.mp3'));
  }

  Future<void> _playError() async {
    await _audioPlayer.play(AssetSource('sounds/error.mp3'));
  }

  Future<void> _speak(String text) async {
    await _flutterTts.speak(text);
  }

  Future<void> _handleScanResult(dynamic result) async {
    final authState = ref.read(authProvider);
    final tenantId = authState.user?.tenantId;
    if (tenantId == null || tenantId.isEmpty) return;

    ref.read(kioskProvider.notifier).setTenantId(tenantId);

    if (result is Barcode && result.rawValue != null) {
      await _playBeep();
      await ref.read(kioskProvider.notifier).scanStudent(code: result.rawValue!);

      final scanResult = ref.read(kioskProvider).lastScanResult;
      if (scanResult != null) {
        if (scanResult.success && !scanResult.alreadyScanned) {
          await _playSuccess();
          await _speak(
            '${AppStrings.voiceSuccess}, ${scanResult.siswa?.nama}. '
            '${AppStrings.voiceKelas} ${scanResult.siswa?.kelas}. '
            '${scanResult.statusTelat == 'tepat' ? AppStrings.voiceTepatWaktu : '${AppStrings.voiceTerlambat} ${scanResult.telatMenit} menit'}.',
          );
        } else if (scanResult.alreadyScanned) {
          await _playError();
          await _speak('${scanResult.siswa?.nama} ${AppStrings.voiceDuplicate}.');
        } else {
          await _playError();
          await _speak(AppStrings.voiceNotFound);
        }
      }
    }
  }

  Future<void> _handleManualSubmit() async {
    final nisn = _nisnController.text.trim();
    if (nisn.isEmpty) return;

    final authState = ref.read(authProvider);
    final tenantId = authState.user?.tenantId;
    if (tenantId == null || tenantId.isEmpty) return;

    ref.read(kioskProvider.notifier).setTenantId(tenantId);

    await _playBeep();
    await ref.read(kioskProvider.notifier).scanStudent(code: nisn);

    final scanResult = ref.read(kioskProvider).lastScanResult;
    if (scanResult != null) {
      if (scanResult.success && !scanResult.alreadyScanned) {
        await _playSuccess();
        await _speak(
          '${AppStrings.voiceSuccess}, ${scanResult.siswa?.nama}. '
          '${AppStrings.voiceKelas} ${scanResult.siswa?.kelas}.',
        );
      } else if (scanResult.alreadyScanned) {
        await _playError();
        await _speak('${scanResult.siswa?.nama} ${AppStrings.voiceDuplicate}.');
      }
    }

    _nisnController.clear();
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _audioPlayer.dispose();
    _flutterTts.stop();
    _nisnController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kioskState = ref.watch(kioskProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.kioskTitle),
        actions: [
          IconButton(
            icon: Icon(
              _scannerController.torchEnabled
                  ? Icons.flash_on
                  : Icons.flash_off,
            ),
            onPressed: () => _scannerController.toggleTorch(),
          ),
          IconButton(
            icon: Icon(
              _scannerController.facing == CameraFacing.front
                  ? Icons.camera_front
                  : Icons.camera_rear,
            ),
            onPressed: () => _scannerController.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Camera Viewfinder
              Expanded(
                flex: 3,
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: MobileScanner(
                      controller: _scannerController,
                      onDetect: (capture) {
                        final barcodes = capture.barcodes;
                        for (final barcode in barcodes) {
                          _handleScanResult(barcode);
                          break; // Process first barcode only
                        }
                      },
                    ),
                  ),
                ),
              ),

              // Scan Method Toggle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text(AppStrings.kioskQRCode),
                        selected: kioskState.scanMethod == 'qr',
                        onSelected: (selected) {
                          if (selected) {
                            ref
                                .read(kioskProvider.notifier)
                                .setScanMethod('qr');
                            _scannerController.start();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text(AppStrings.kioskManual),
                        selected: kioskState.scanMethod == 'manual',
                        onSelected: (selected) {
                          if (selected) {
                            ref
                                .read(kioskProvider.notifier)
                                .setScanMethod('manual');
                            _scannerController.stop();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Manual Input
              if (kioskState.scanMethod == 'manual')
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _nisnController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: AppStrings.kioskManualHint,
                            prefixIcon: Icon(Icons.search),
                          ),
                          onSubmitted: (_) => _handleManualSubmit(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _handleManualSubmit,
                        child: const Text('Scan'),
                      ),
                    ],
                  ),
                ),

              // Stats Panel
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.kioskStatsTotal,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _StatCard(
                          label: AppStrings.kioskStatsTepat,
                          value: kioskState.stats.tepatWaktu,
                          color: AppColors.success,
                          icon: Icons.check_circle,
                        ),
                        const SizedBox(width: 8),
                        _StatCard(
                          label: AppStrings.kioskStatsTelat,
                          value: kioskState.stats.terlambat,
                          color: AppColors.warning,
                          icon: Icons.warning,
                        ),
                        const SizedBox(width: 8),
                        _StatCard(
                          label: AppStrings.kioskStatsTotal,
                          value: kioskState.stats.total,
                          color: AppColors.info,
                          icon: Icons.people,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Scan History
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.kioskScanHistory,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          itemCount: kioskState.scanHistory.length,
                          itemBuilder: (context, index) {
                            final item = kioskState.scanHistory[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: item.status == 'Sudah Absen'
                                    ? AppColors.warning.withOpacity(0.1)
                                    : AppColors.success.withOpacity(0.1),
                                child: Icon(
                                  item.status == 'Sudah Absen'
                                      ? Icons.warning
                                      : Icons.check,
                                  color: item.status == 'Sudah Absen'
                                      ? AppColors.warning
                                      : AppColors.success,
                                  size: 20,
                                ),
                              ),
                              title: Text(item.nama),
                              subtitle: Text(item.kelas),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    item.waktu,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    item.status,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: item.status == 'Sudah Absen'
                                          ? AppColors.warning
                                          : AppColors.success,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Overlay Feedback
          if (kioskState.showOverlay && kioskState.lastScanResult != null)
            _ScanOverlay(result: kioskState.lastScanResult!),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                value.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanOverlay extends StatelessWidget {
  final ScanResult result;

  const _ScanOverlay({required this.result});

  @override
  Widget build(BuildContext context) {
    final isSuccess = result.success && !result.alreadyScanned;
    final isDuplicate = result.alreadyScanned;

    Color bgColor;
    Color iconColor;
    String title;
    String message;
    IconData icon;

    if (isSuccess) {
      bgColor = AppColors.success.withOpacity(0.95);
      iconColor = Colors.white;
      title = AppStrings.kioskSuccess;
      message = '${result.siswa?.nama}\n'
          '${AppStrings.voiceKelas} ${result.siswa?.kelas}\n'
          '${result.waktu} • ${result.statusTelat == 'tepat' ? AppStrings.kioskTepatWaktu : '${AppStrings.kioskTerlambat} ${result.telatMenit} menit'}';
      icon = Icons.check_circle;
    } else if (isDuplicate) {
      bgColor = AppColors.warning.withOpacity(0.95);
      iconColor = Colors.white;
      title = AppStrings.kioskDuplicate;
      message = result.siswa?.nama ?? '';
      icon = Icons.warning;
    } else {
      bgColor = AppColors.error.withOpacity(0.95);
      iconColor = Colors.white;
      title = AppStrings.kioskError;
      message = result.error ?? AppStrings.voiceNotFound;
      icon = Icons.error;
    }

    return Container(
      color: bgColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: iconColor),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: 20,
                color: iconColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
