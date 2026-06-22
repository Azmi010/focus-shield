import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:focus_shield/services/screentime_service.dart';
import 'package:focus_shield/theme/colors.dart';
import 'package:focus_shield/theme/theme_controller.dart';
import 'package:focus_shield/app/modules/home/presentation/widgets/change_pin_dialog.dart';
import 'package:focus_shield/app/modules/home/presentation/widgets/radial_gauge.dart';
import 'package:focus_shield/app/widgets/app_snackbar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  bool _isServiceRunning = false;
  bool _hasOverlayPermission = false;
  bool _hasUsageStatsPermission = false;

  int _secondsToday = 0;
  int _secondsWeek = 0;
  int _limitSeconds = 60 * 60;
  String _limitType = "daily";
  int _limitMinutesDaily = 60;
  int _limitHoursWeekly = 60;
  String _currentPin = "1234";
  bool _isInteractingWithSlider = false;

  StreamSubscription<Map<String, dynamic>>? _timeSubscription;
  Timer? _statusTimer;

  late AnimationController _radialController;

  @override
  void initState() {
    super.initState();
    ScreenTimeService.init();

    _radialController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _checkStatusAndPermissions();

    _timeSubscription = ScreenTimeService.onTimeUpdate.listen((data) {
      if (mounted) {
        setState(() {
          _secondsToday = data['secondsToday'] ?? 0;
          _secondsWeek = data['secondsWeek'] ?? 0;
          _limitType = data['limitType'] ?? "daily";
          
          if (!_isInteractingWithSlider) {
            _limitSeconds = data['limitSeconds'] ?? 3600;
            if (_limitSeconds < 10) _limitSeconds = 10;
            
            if (_limitType == "weekly") {
              _limitHoursWeekly = _limitSeconds ~/ 3600;
            } else {
              _limitMinutesDaily = _limitSeconds ~/ 60;
            }
          }
        });
      }
    });

    _statusTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _checkStatusAndPermissions();
    });
  }

  @override
  void dispose() {
    _timeSubscription?.cancel();
    _statusTimer?.cancel();
    _radialController.dispose();
    super.dispose();
  }

  Future<void> _checkStatusAndPermissions() async {
    final isRunning = await ScreenTimeService.isServiceRunning();
    final overlayPerm = await ScreenTimeService.checkOverlayPermission();
    final usagePerm = await ScreenTimeService.checkUsageStatsPermission();
    final timeData = await ScreenTimeService.getScreenTimeToday();

    if (mounted) {
      setState(() {
        _isServiceRunning = isRunning;
        _hasOverlayPermission = overlayPerm;
        _hasUsageStatsPermission = usagePerm;

        if (!_isServiceRunning || _secondsToday == 0) {
          _secondsToday = timeData['secondsToday'] ?? 0;
          _secondsWeek = timeData['secondsWeek'] ?? 0;
          _limitType = timeData['limitType'] ?? "daily";
          
          if (!_isInteractingWithSlider) {
            _limitSeconds = timeData['limitSeconds'] ?? 3600;
            if (_limitSeconds < 10) _limitSeconds = 10;
            
            if (_limitType == "weekly") {
              _limitHoursWeekly = _limitSeconds ~/ 3600;
            } else {
              _limitMinutesDaily = _limitSeconds ~/ 60;
            }
          }
        }
      });
    }
  }

  Future<void> _toggleService(bool value) async {
    if (value) {
      // Check permissions first
      if (!_hasOverlayPermission) {
        _showPermissionAlert(
          title: "Izin Gambar di Atas Aplikasi Lain",
          description:
              "Focus Shield memerlukan izin ini untuk menampilkan layar blokir saat batas waktu tercapai.",
          onRequest: () async {
            await ScreenTimeService.requestOverlayPermission();
          },
        );
        return;
      }

      if (!_hasUsageStatsPermission) {
        _showPermissionAlert(
          title: "Izin Akses Penggunaan",
          description:
              "Focus Shield memerlukan izin ini untuk mendeteksi screen time perangkat secara akurat.",
          onRequest: () async {
            await ScreenTimeService.requestUsageStatsPermission();
          },
        );
        return;
      }

      final success = await ScreenTimeService.startService(
        limitMinutes: _limitMinutesDaily == 0 ? 1 : _limitMinutesDaily,
        limitHours: _limitHoursWeekly == 0 ? 1 : _limitHoursWeekly,
        limitType: _limitType,
        pin: _currentPin,
      );

      if (!mounted) return;
      if (success) {
        setState(() {
          _isServiceRunning = true;
        });
        AppSnackbar.show(context, message: "Focus Shield berhasil diaktifkan!", isSuccess: true);
      } else {
        AppSnackbar.show(context, message: "Gagal mengaktifkan layanan.", isSuccess: false);
      }
    } else {
      // Stop service
      final success = await ScreenTimeService.stopService();
      if (!mounted) return;
      if (success) {
        setState(() {
          _isServiceRunning = false;
        });
        AppSnackbar.show(context, message: "Focus Shield dinonaktifkan.", isSuccess: false);
      }
    }
  }

  Future<void> _changeLimit(int newValue, {bool updateNative = true}) async {
    if (newValue < 1) newValue = 1;
    setState(() {
      if (_limitType == "weekly") {
        _limitHoursWeekly = newValue;
        _limitSeconds = newValue * 60 * 60;
      } else {
        _limitMinutesDaily = newValue;
        _limitSeconds = newValue * 60;
      }
    });

    if (updateNative) {
      await ScreenTimeService.updateLimit(newValue, limitType: _limitType);
    }
  }

  Future<void> _updateLimitType(String newType) async {
    if (newType == _limitType) return;
    
    setState(() {
      _limitType = newType;
      if (newType == "weekly") {
        _limitSeconds = _limitHoursWeekly * 60 * 60;
      } else {
        _limitSeconds = _limitMinutesDaily * 60;
      }
    });

    await ScreenTimeService.updateLimit(
      newType == "weekly" ? _limitHoursWeekly : _limitMinutesDaily,
      limitType: newType,
    );
  }

  Future<void> _changePinDialog() async {
    final newPin = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (context) => ChangePinDialog(currentPin: _currentPin),
    );

    if (newPin != null && mounted) {
      setState(() {
        _currentPin = newPin;
      });
      if (_isServiceRunning) {
        await ScreenTimeService.updatePin(newPin);
      }
      if (!mounted) return;
      AppSnackbar.show(context, message: "PIN Pengunci berhasil diperbarui!", isSuccess: true);
    }
  }

  void _showPermissionAlert({
    required String title,
    required String description,
    required VoidCallback onRequest,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardColors,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warningColor,
              size: 28,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          description,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textColorSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Nanti saja",
              style: GoogleFonts.poppins(color: AppColors.textColorSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onRequest();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              "Buka Pengaturan",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Simulations
  Future<void> _simulateLock() async {
    // Check permission first
    if (!_hasOverlayPermission) {
      _toggleService(true);
      return;
    }

    AppSnackbar.show(context, message: "Memulai simulasi limit 10 detik...", isSuccess: true);

    // Stop service first if running to clear previous timer variables
    await ScreenTimeService.stopService();

    // Set seconds elapsed to 50 seconds in SharedPreferences first, meaning only 10 seconds remain!
    await ScreenTimeService.resetScreenTime(seconds: 50, limitType: "daily");

    // Start with 1 minute limit (60 seconds)
    await ScreenTimeService.startService(
      limitMinutes: 1, 
      pin: _currentPin, 
      limitType: "daily",
      limitHours: 1
    );

    setState(() {
      _isServiceRunning = true;
      _limitType = "daily";
      _secondsToday = 50;
      _limitSeconds = 60;
    });
  }

  Future<void> _resetCounter() async {
    await ScreenTimeService.resetScreenTime(seconds: 0, limitType: _limitType);
    if (!mounted) return;
    setState(() {
      if (_limitType == "weekly") {
        _secondsWeek = 0;
      } else {
        _secondsToday = 0;
      }
    });
    AppSnackbar.show(
      context, 
      message: _limitType == "weekly" 
          ? "Waktu penggunaan minggu ini di-reset ke 0."
          : "Waktu penggunaan hari ini di-reset ke 0.", 
      isSuccess: true
    );
  }

  String _formatDuration(int totalSeconds) {
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;

    final String hoursStr = hours.toString().padLeft(2, '0');
    final String minutesStr = minutes.toString().padLeft(2, '0');
    final String secondsStr = seconds.toString().padLeft(2, '0');

    if (hours > 0 || _limitType == "weekly") {
      return "$hoursStr:$minutesStr:$secondsStr";
    }
    return "$minutesStr:$secondsStr";
  }

  @override
  Widget build(BuildContext context) {
    final bool isWeekly = _limitType == "weekly";
    final int activeSeconds = isWeekly ? _secondsWeek : _secondsToday;
    final double percent = (activeSeconds / _limitSeconds).clamp(0.0, 1.0);
    final int remainingSeconds = (_limitSeconds - activeSeconds).clamp(
      0,
      _limitSeconds,
    );

    Color progressColor = AppColors.primaryColor;
    if (percent > 0.8) {
      progressColor = AppColors.errorColor;
    } else if (percent > 0.5) {
      progressColor = AppColors.warningColor;
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        title: Text(
          'Focus Shield',
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textColorPrimary,
        actions: [
          IconButton(
            icon: Icon(
              AppColors.isThemeLight
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
              color: AppColors.textColorPrimary,
            ),
            onPressed: () {
              Modular.get<ThemeController>().toggleTheme();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 12),

            // Radial Gauge Container
            RadialGauge(
              percentage: percent,
              subtitleText: _isServiceRunning ? (isWeekly ? "MINGGUAN" : "TERPAKAI") : "TIDAK AKTIF",
              centerText: _formatDuration(activeSeconds),
              bottomText: "Batas: ${_formatDuration(_limitSeconds)}",
              progressColor: progressColor,
            ),
            const SizedBox(height: 28),

            // Mode Lock Status Message
            if (_isServiceRunning) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: progressColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: progressColor.withAlpha(75)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      percent >= 1.0 ? Icons.lock : Icons.timer,
                      size: 16,
                      color: progressColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      percent >= 1.0
                          ? "HP Terkunci"
                          : "Sisa Waktu: ${_formatDuration(remainingSeconds)}",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: progressColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Active Toggle Card
            Card(
              elevation: 4,
              shadowColor: AppColors.shadowColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              color: AppColors.cardColors,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: _isServiceRunning
                          ? AppColors.successColor.withAlpha(50)
                          : AppColors.textColorGrey.withAlpha(50),
                      radius: 26,
                      child: Icon(
                        _isServiceRunning
                            ? Icons.shield_outlined
                            : Icons.shield_moon_outlined,
                        color: _isServiceRunning
                            ? AppColors.successColor
                            : AppColors.textColorGrey,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Status Proteksi",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.textColorPrimary,
                            ),
                          ),
                          Text(
                            _isServiceRunning
                                ? "Layanan aktif di latar belakang"
                                : "Layanan tidak aktif",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textColorSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isServiceRunning,
                      activeThumbColor: AppColors.successColor,
                      activeTrackColor: AppColors.successColor.withAlpha(50),
                      inactiveThumbColor: AppColors.isThemeLight
                          ? AppColors.whiteColor
                          : AppColors.textColorSecondary,
                      inactiveTrackColor: AppColors.borderColor,
                      onChanged: _toggleService,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Limit and PIN Config Card
            Card(
              elevation: 4,
              shadowColor: AppColors.shadowColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              color: AppColors.cardColors,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Pengaturan Batas",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textColorPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Limit Type Tab Selector
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.pageBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildTypeTab(
                              label: "Harian",
                              isActive: !isWeekly,
                              onTap: () => _updateLimitType("daily"),
                            ),
                          ),
                          Expanded(
                            child: _buildTypeTab(
                              label: "Mingguan",
                              isActive: isWeekly,
                              onTap: () => _updateLimitType("weekly"),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Limit Slider Info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isWeekly ? "Batas Mingguan" : "Batas Harian",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textColorSecondary,
                          ),
                        ),
                        Text(
                          isWeekly
                              ? "${_limitSeconds ~/ 3600} Jam"
                              : "${_limitSeconds ~/ 60} Menit",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: isWeekly
                          ? (_limitSeconds ~/ 3600).toDouble().clamp(1.0, 168.0)
                          : (_limitSeconds ~/ 60).toDouble().clamp(1.0, 480.0),
                      min: 1,
                      max: isWeekly ? 168 : 480,
                      divisions: isWeekly ? 167 : 479,
                      activeColor: AppColors.primaryColor,
                      inactiveColor: AppColors.borderColor,
                      onChangeStart: (val) {
                        _isInteractingWithSlider = true;
                      },
                      onChanged: (val) {
                        _changeLimit(val.toInt(), updateNative: false);
                      },
                      onChangeEnd: (val) async {
                        await ScreenTimeService.updateLimit(val.toInt(), limitType: _limitType);
                        Future.delayed(const Duration(milliseconds: 1200), () {
                          if (mounted) {
                            setState(() {
                              _isInteractingWithSlider = false;
                            });
                          }
                        });
                      },
                    ),

                    // Quick adjustment buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: isWeekly
                          ? [
                              _buildQuickTimeButton(label: "-10j", value: -10),
                              _buildQuickTimeButton(label: "-2j", value: -2),
                              _buildQuickTimeButton(label: "+2j", value: 2),
                              _buildQuickTimeButton(label: "+10j", value: 10),
                            ]
                          : [
                              _buildQuickTimeButton(label: "-30m", value: -30),
                              _buildQuickTimeButton(label: "-10m", value: -10),
                              _buildQuickTimeButton(label: "+10m", value: 10),
                              _buildQuickTimeButton(label: "+30m", value: 30),
                            ],
                    ),

                    const Divider(height: 32),

                    // Security lock PIN row
                    Row(
                      children: [
                        const Icon(
                          Icons.pin_outlined,
                          color: AppColors.primaryColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "PIN Pengunci",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppColors.textColorPrimary,
                                ),
                              ),
                              Text(
                                "Untuk bypass / tambah durasi",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.textColorSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _changePinDialog,
                          icon: const Icon(Icons.edit, size: 14),
                          label: Text(
                            "Ubah PIN",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Permissions Status Card
            Card(
              elevation: 4,
              shadowColor: AppColors.shadowColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              color: AppColors.cardColors,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Izin Sistem Operasi",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textColorPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Overlay permission status row
                    _buildPermissionRow(
                      title: "Tampil di atas aplikasi lain",
                      subtitle: "Wajib untuk memblokir layar HP",
                      isGranted: _hasOverlayPermission,
                      onRequest: () async {
                        await ScreenTimeService.requestOverlayPermission();
                      },
                    ),
                    const Divider(height: 24),

                    // Usage stats permission status row
                    _buildPermissionRow(
                      title: "Akses data penggunaan aplikasi",
                      subtitle: "Wajib untuk menghitung screen time",
                      isGranted: _hasUsageStatsPermission,
                      onRequest: () async {
                        await ScreenTimeService.requestUsageStatsPermission();
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Simulation / Debug Panel Card
            Card(
              elevation: 4,
              shadowColor: AppColors.shadowColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              color: AppColors.cardElevated,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.bug_report_outlined,
                          color: AppColors.warningColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Pusat Simulasi & Developer",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.textColorPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Gunakan tombol di bawah ini untuk menguji aplikasi secara instan.",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textColorSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _simulateLock,
                            icon: const Icon(
                              Icons.bolt,
                              color: Colors.white,
                              size: 18,
                            ),
                            label: Text(
                              "Simulasi 10 Detik",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.warningColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _resetCounter,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(
                              "Reset Waktu",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: const BorderSide(
                                color: AppColors.primaryColor,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickTimeButton({required String label, required int value}) {
    return InkWell(
      onTap: () async {
        setState(() {
          _isInteractingWithSlider = true;
        });
        final isWeekly = _limitType == "weekly";
        final currentValue = isWeekly ? (_limitSeconds ~/ 3600) : (_limitSeconds ~/ 60);
        await _changeLimit(currentValue + value);
        
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) {
            setState(() {
              _isInteractingWithSlider = false;
            });
          }
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primaryColor.withAlpha(75)),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: AppColors.primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildTypeTab({required String label, required bool isActive, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.cardColors : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.shadowColor.withAlpha(20),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isActive ? AppColors.primaryColor : AppColors.textColorSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionRow({
    required String title,
    required String subtitle,
    required bool isGranted,
    required VoidCallback onRequest,
  }) {
    return Row(
      children: [
        Icon(
          isGranted ? Icons.check_circle : Icons.cancel,
          color: isGranted ? AppColors.successColor : AppColors.errorColor,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.textColorPrimary,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.textColorSecondary,
                ),
              ),
            ],
          ),
        ),
        if (!isGranted)
          ElevatedButton(
            onPressed: onRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: Text(
              "Izinkan",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Colors.white,
              ),
            ),
          )
        else
          Text(
            "Aktif",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: AppColors.successColor,
            ),
          ),
      ],
    );
  }
}
