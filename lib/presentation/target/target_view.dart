import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/models.dart';
import 'target_controller.dart';

/// View for the Target module.
///
/// Displays sales target achievement across tabbed views:
/// Global detail, Category points, Product points, Customer.
/// Includes month/year period filter and sub-category product filter.
///
/// Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.7, 11.8
class TargetView extends GetView<TargetController> {
  const TargetView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Target'),
          centerTitle: true,
          bottom: TabBar(
            onTap: controller.changeTab,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Global'),
              Tab(text: 'Kategori'),
              Tab(text: 'Produk'),
              Tab(text: 'Customer'),
            ],
          ),
        ),
        body: Column(
          children: [
            _buildPeriodFilter(context),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value.isNotEmpty) {
                  return _buildErrorState(context);
                }

                return TabBarView(
                  children: [
                    _buildGlobalTab(context),
                    _buildKategoriTab(context),
                    _buildProdukTab(context),
                    _buildCustomerTab(context),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // PERIOD FILTER (Requirement 11.7)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildPeriodFilter(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            border: Border(
              bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3)),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_month, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Text(
                controller.periodDisplay,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () => _showPeriodPicker(context),
                icon: const Icon(Icons.filter_list, size: 18),
                label: const Text('Ubah'),
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  textStyle: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ));
  }

  void _showPeriodPicker(BuildContext context) {
    int tempMonth = controller.selectedMonth.value;
    int tempYear = controller.selectedYear.value;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: const Text('Pilih Periode'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: tempMonth,
                    decoration: const InputDecoration(labelText: 'Bulan'),
                    items: List.generate(12, (i) {
                      final m = i + 1;
                      return DropdownMenuItem(
                        value: m,
                        child: Text(_monthName(m)),
                      );
                    }),
                    onChanged: (v) {
                      if (v != null) setState(() => tempMonth = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: tempYear,
                    decoration: const InputDecoration(labelText: 'Tahun'),
                    items: List.generate(5, (i) {
                      final y = DateTime.now().year - 2 + i;
                      return DropdownMenuItem(
                        value: y,
                        child: Text(y.toString()),
                      );
                    }),
                    onChanged: (v) {
                      if (v != null) setState(() => tempYear = v);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    controller.filterByPeriod(tempMonth, tempYear);
                  },
                  child: const Text('Terapkan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ERROR STATE (Requirement 11.8)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildErrorState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: cs.error),
            const SizedBox(height: 16),
            Text(
              controller.errorMessage.value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: controller.loadTargets,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // GLOBAL TAB (Requirements 11.1, 11.2)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildGlobalTab(BuildContext context) {
    final targets = controller.globalTargets;

    if (targets.isEmpty) {
      return _buildEmptyTab(context, 'Tidak ada data target global.');
    }

    return RefreshIndicator(
      onRefresh: controller.loadTargets,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: targets.length,
        itemBuilder: (context, index) {
          final item = targets[index];
          return _buildGlobalCard(context, item);
        },
      ),
    );
  }

  Widget _buildGlobalCard(BuildContext context, DataTarget2Global item) {
    final cs = Theme.of(context).colorScheme;
    final progress = (item.percentage / 100).clamp(0.0, 1.0);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.metrik.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${item.percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: item.percentage >= 100
                        ? Colors.green.shade700
                        : cs.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: cs.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  item.percentage >= 100 ? Colors.green : cs.primary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetricLabel(context, 'Target', item.target.toString()),
                _buildMetricLabel(context, 'Actual', item.actual.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // KATEGORI TAB (Requirement 11.3)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildKategoriTab(BuildContext context) {
    final targets = controller.poinKategoriTargets;

    if (targets.isEmpty) {
      return _buildEmptyTab(context, 'Tidak ada data target kategori.');
    }

    return RefreshIndicator(
      onRefresh: controller.loadTargets,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: targets.length,
        itemBuilder: (context, index) {
          final item = targets[index];
          return _buildKategoriCard(context, item);
        },
      ),
    );
  }

  Widget _buildKategoriCard(BuildContext context, DataTarget2PoinKategori item) {
    final cs = Theme.of(context).colorScheme;
    final progress = (item.percentage / 100).clamp(0.0, 1.0);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.kategori,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  '${item.percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: item.percentage >= 100
                        ? Colors.green.shade700
                        : cs.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: cs.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  item.percentage >= 100 ? Colors.green : cs.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetricLabel(
                    context, 'Target', item.targetPoin.toString()),
                _buildMetricLabel(
                    context, 'Actual', item.actualPoin.toString()),
                _buildMetricLabel(
                    context, 'Insentif', 'Rp ${item.insentif}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // PRODUK TAB (Requirements 11.4, 11.5)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildProdukTab(BuildContext context) {
    return Column(
      children: [
        _buildSubCategoryFilter(context),
        Expanded(
          child: Obx(() {
            final targets = controller.poinProdukTargets;

            if (targets.isEmpty) {
              return _buildEmptyTab(
                  context, 'Tidak ada data target produk.');
            }

            return RefreshIndicator(
              onRefresh: controller.loadTargets,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: targets.length,
                itemBuilder: (context, index) {
                  final item = targets[index];
                  return _buildProdukCard(context, item);
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSubCategoryFilter(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: controller.subCategories.map((sub) {
              final isSelected = controller.selectedSubCategory.value == sub;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(sub),
                  selected: isSelected,
                  onSelected: (_) => controller.filterBySubCategory(sub),
                  selectedColor: cs.primaryContainer,
                  labelStyle: TextStyle(
                    color: isSelected ? cs.onPrimaryContainer : cs.onSurface,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              );
            }).toList(),
          ),
        ));
  }

  Widget _buildProdukCard(BuildContext context, DataTarget2PoinProduk item) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.idprod,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.outline,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Target: ${item.targetPoin}',
                  style: TextStyle(fontSize: 12, color: cs.outline),
                ),
                const SizedBox(height: 2),
                Text(
                  'Actual: ${item.actualPoin}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: item.actualPoin >= item.targetPoin
                        ? Colors.green.shade700
                        : cs.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // CUSTOMER TAB
  // ═══════════════════════════════════════════════════════════════

  Widget _buildCustomerTab(BuildContext context) {
    // Customer tab uses poinTargets data as overall poin achievement
    final targets = controller.poinTargets;

    if (targets.isEmpty) {
      return _buildEmptyTab(context, 'Tidak ada data target poin.');
    }

    return RefreshIndicator(
      onRefresh: controller.loadTargets,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: targets.length,
        itemBuilder: (context, index) {
          final item = targets[index];
          return _buildPoinCard(context, item);
        },
      ),
    );
  }

  Widget _buildPoinCard(BuildContext context, DataTarget2Poin item) {
    final cs = Theme.of(context).colorScheme;
    final progress = (item.percentage / 100).clamp(0.0, 1.0);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Poin Achievement',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                Text(
                  '${item.percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: item.percentage >= 100
                        ? Colors.green.shade700
                        : cs.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: cs.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  item.percentage >= 100 ? Colors.green : cs.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetricLabel(
                    context, 'Target', item.targetPoin.toString()),
                _buildMetricLabel(
                    context, 'Actual', item.actualPoin.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SHARED WIDGETS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildEmptyTab(BuildContext context, String message) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_outlined, size: 64, color: cs.outline),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.outline,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricLabel(BuildContext context, String label, String value) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: cs.outline),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  String _monthName(int month) {
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return (month >= 1 && month <= 12) ? months[month] : '';
  }
}
