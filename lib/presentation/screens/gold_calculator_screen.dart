import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/themes/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../blocs/gold_calculator/gold_calculator_bloc.dart';
import '../blocs/gold_calculator/gold_calculator_event.dart';
import '../blocs/gold_calculator/gold_calculator_state.dart';

class GoldCalculatorScreen extends StatefulWidget {
  final ValueNotifier<ThemeMode> themeNotifier;

  const GoldCalculatorScreen({super.key, required this.themeNotifier});

  @override
  State<GoldCalculatorScreen> createState() => _GoldCalculatorScreenState();
}

class _GoldCalculatorScreenState extends State<GoldCalculatorScreen> {
  final TextEditingController _weightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Dispatch initial load event
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GoldCalculatorBloc>().add(const FetchGoldPrice());
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gold Calculator'),
        actions: [
          IconButton(
            icon: Icon(
              widget.themeNotifier.value == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip: 'Toggle Theme',
            onPressed: () {
              widget.themeNotifier.value = widget.themeNotifier.value == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Price',
            onPressed: () {
              context.read<GoldCalculatorBloc>().add(const FetchGoldPrice());
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<GoldCalculatorBloc, GoldCalculatorState>(
          listener: (context, state) {
            // Synchronize controller if weight changes externally or is reset
            if (state.weightInput != _weightController.text && state.weightInput.isEmpty) {
              _weightController.clear();
            }
          },
          builder: (context, state) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: _buildBodyByStatus(context, state, isDark),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBodyByStatus(
    BuildContext context,
    GoldCalculatorState state,
    bool isDark,
  ) {
    // If we have an initial state or hard error state with NO cached gold price
    if (state.status == GoldCalculatorStatus.initial ||
        (state.status == GoldCalculatorStatus.loading && state.goldPrice == null)) {
      return const Center(
        key: ValueKey('main-loading'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primaryGold),
            SizedBox(height: 16),
            Text(
              'Menghubungkan ke Gold Rates Feed...',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    if (state.status == GoldCalculatorStatus.failure && state.goldPrice == null) {
      return Center(
        key: const ValueKey('main-failure'),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 0,
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Koneksi Gagal',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.error,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.errorMessage ?? 'Gagal mengambil data harga emas terbaru.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGold,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Coba Lagi'),
                    onPressed: () {
                      context.read<GoldCalculatorBloc>().add(const FetchGoldPrice());
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Success state (or loading with background data available)
    final goldPrice = state.goldPrice!;
    
    return SingleChildScrollView(
      key: const ValueKey('main-content'),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Offline Banner / Sync Status
          _buildSyncIndicator(state, isDark),
          const SizedBox(height: 20),

          // Main Interactive Calculator Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Kalkulasi Nilai Emas',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),

                  // Gold Weight Input field
                  TextField(
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    decoration: InputDecoration(
                      labelText: 'Berat Emas',
                      hintText: '0.00',
                      suffixText: 'gram',
                      errorText: state.inputValidationError,
                      prefixIcon: const Icon(Icons.scale_rounded, color: AppColors.primaryGold),
                    ),
                    onChanged: (value) {
                      context.read<GoldCalculatorBloc>().add(WeightChanged(value));
                    },
                  ),
                  const SizedBox(height: 20),

                  // Purity (Karat) Dropdown selection
                  DropdownButtonFormField<int>(
                    value: state.karat,
                    decoration: InputDecoration(
                      labelText: 'Kemurnian Emas (Karat)',
                      prefixIcon: const Icon(Icons.workspace_premium_rounded, color: AppColors.primaryGold),
                      filled: true,
                      fillColor: isDark ? AppColors.darkBg : AppColors.lightSurfaceCard,
                    ),
                    style: TextStyle(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    items: const [
                      DropdownMenuItem(
                        value: 24,
                        child: Text('24K - Emas Murni (100%)'),
                      ),
                      DropdownMenuItem(
                        value: 22,
                        child: Text('22K - Emas Standar (~91.6%)'),
                      ),
                      DropdownMenuItem(
                        value: 18,
                        child: Text('18K - Emas Perhiasan (75%)'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        context.read<GoldCalculatorBloc>().add(KaratChanged(value));
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Estimation Results Section
          Card(
            // Apply slight gold border if light/dark surface is enabled
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(
                color: AppColors.primaryGold,
                width: 1.5,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: isDark
                      ? [AppColors.darkSurface, const Color(0xFF1E2638)]
                      : [AppColors.lightSurface, const Color(0xFFFFFDF5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Hasil Estimasi',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (state.status == GoldCalculatorStatus.loading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(AppColors.primaryGold),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Price Per Gram details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Harga per Gram:',
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        CurrencyFormatter.toIDR(state.pricePerGram),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 0.8),
                  
                  // Giant dynamic estimated total price
                  const Text(
                    'TOTAL ESTIMASI NILAI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: AppColors.primaryGold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.toIDR(state.totalPrice),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : AppColors.lightTextPrimary,
                        ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Metadata Last Updated
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Update Terakhir: ${CurrencyFormatter.formatTimestamp(goldPrice.timestamp)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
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
          
          // Action Button / Manual Refresh
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
              foregroundColor: isDark ? Colors.white : AppColors.lightTextPrimary,
              elevation: 1,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.8,
                ),
              ),
            ),
            icon: const Icon(Icons.sync_rounded, color: AppColors.primaryGold),
            label: const Text(
              'Perbarui Harga Pasar',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            onPressed: state.status == GoldCalculatorStatus.loading
                ? null
                : () {
                    context.read<GoldCalculatorBloc>().add(const FetchGoldPrice());
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildSyncIndicator(GoldCalculatorState state, bool isDark) {
    if (state.isOffline) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.warning.withOpacity(isDark ? 0.15 : 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.warning.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.wifi_off_rounded, color: AppColors.warning, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Mode Offline: Menggunakan harga pasar tersimpan.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.warning : const Color(0xFFB45309),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(isDark ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.success.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_done_rounded, color: AppColors.success, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Koneksi Aktif: Menampilkan harga pasar langsung.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.success : const Color(0xFF047857),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
