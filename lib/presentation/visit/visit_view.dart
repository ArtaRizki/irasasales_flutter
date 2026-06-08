import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'visit_controller.dart';

/// View for the Visit module.
///
/// Displays the daily customer visit schedule and provides
/// functionality to record visit changes with a reason.
///
/// Requirements: 10.1, 10.2, 10.3
class VisitView extends GetView<VisitController> {
  const VisitView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kunjungan'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadVisitSchedule,
            tooltip: 'Muat Ulang',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.visitList.isEmpty) {
          return _buildEmptyState(context);
        }

        return _buildVisitList(context);
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // EMPTY STATE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildEmptyState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy_outlined,
              size: 80,
              color: cs.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak Ada Jadwal',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada jadwal kunjungan untuk hari ini.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.outline,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: controller.loadVisitSchedule,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang'),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // VISIT LIST (Requirement 10.1)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildVisitList(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.loadVisitSchedule,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: controller.visitList.length,
        itemBuilder: (context, index) {
          final visit = controller.visitList[index];
          return _buildVisitCard(context, visit);
        },
      ),
    );
  }

  Widget _buildVisitCard(BuildContext context, Map<String, dynamic> visit) {
    final cs = Theme.of(context).colorScheme;
    final customerName = visit['customer']?.toString() ?? '-';
    final idcust = visit['idcust']?.toString() ?? '';
    final isjadwal = visit['isjadwal'];
    final isScheduled = isjadwal == 1 || isjadwal == '1';

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: isScheduled
              ? cs.primaryContainer
              : cs.tertiaryContainer,
          child: Icon(
            isScheduled ? Icons.check_circle : Icons.schedule,
            color: isScheduled
                ? cs.onPrimaryContainer
                : cs.onTertiaryContainer,
            size: 20,
          ),
        ),
        title: Text(
          customerName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          idcust,
          style: TextStyle(fontSize: 12, color: cs.outline),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isScheduled
                ? Colors.green.shade50
                : Colors.orange.shade50,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            isScheduled ? 'Terjadwal' : 'Tidak Terjadwal',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isScheduled
                  ? Colors.green.shade700
                  : Colors.orange.shade700,
            ),
          ),
        ),
        onTap: () => _showVisitChangeDialog(context, visit),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // VISIT CHANGE DIALOG (Requirements 10.2, 10.3)
  // ═══════════════════════════════════════════════════════════════

  void _showVisitChangeDialog(BuildContext context, Map<String, dynamic> visit) {
    final customerName = visit['customer']?.toString() ?? '-';
    final idcust = visit['idcust']?.toString() ?? '';
    final keteranganCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text('Ubah Kunjungan - $customerName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ID Customer: $idcust',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: keteranganCtrl,
              decoration: const InputDecoration(
                labelText: 'Keterangan (Alasan) *',
                hintText: 'Masukkan alasan perubahan',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              textInputAction: TextInputAction.done,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final keterangan = keteranganCtrl.text;
              Get.back();
              controller.saveVisitChange(idcust, keterangan);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
