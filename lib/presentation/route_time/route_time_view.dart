import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../data/models/sales_setting_model.dart';
import 'route_time_controller.dart';

/// View for the Route Time module (Waktu Keliling).
///
/// Displays start/end time controls, vehicle selector, fuel data form,
/// and a save button to persist route time data to tb_sales_rekap.
///
/// Requirements: 17.1, 17.2, 17.3, 17.4, 17.5
class RouteTimeView extends GetView<RouteTimeController> {
  const RouteTimeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waktu Keliling'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Route Time Card ─────────────────────────────
              _buildRouteTimeCard(context),
              const SizedBox(height: 16),

              // ── Vehicle Selection ───────────────────────────
              _buildVehicleCard(context),
              const SizedBox(height: 16),

              // ── Fuel Data ───────────────────────────────────
              _buildFuelCard(context),
              const SizedBox(height: 24),

              // ── Save Button ─────────────────────────────────
              _buildSaveButton(context),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildRouteTimeCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Waktu Rute',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Start/End time display ────────────────────────
            Row(
              children: [
                Expanded(
                  child: _buildTimeDisplay(
                    context,
                    label: 'Mulai',
                    time: controller.startTime.value,
                    icon: Icons.play_arrow,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.arrow_forward, color: cs.outline, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTimeDisplay(
                    context,
                    label: 'Selesai',
                    time: controller.endTime.value,
                    icon: Icons.stop,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Start/End buttons ─────────────────────────────
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.startTime.value.isNotEmpty
                        ? null
                        : controller.startRoute,
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Mulai Rute'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.green.withValues(alpha: 0.3),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.hasActiveRoute()
                        ? controller.endRoute
                        : null,
                    icon: const Icon(Icons.stop, size: 18),
                    label: const Text('Akhiri Rute'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.red.withValues(alpha: 0.3),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeDisplay(
    BuildContext context, {
    required String label,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 2),
          Text(
            time.isEmpty ? '--:--' : time,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: time.isEmpty ? Colors.grey : color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.directions_car, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Kendaraan',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: controller.selectedVehicle.value.isEmpty
                  ? null
                  : controller.selectedVehicle.value,
              decoration: const InputDecoration(
                labelText: 'Pilih Kendaraan',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              items: controller.vehicleList
                  .map((KendaraanInitModel vehicle) => DropdownMenuItem(
                        value: vehicle.nokend,
                        child: Text(
                          '${vehicle.nokend}${vehicle.driver.isNotEmpty ? ' - ${vehicle.driver}' : ''}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  controller.selectVehicle(val);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFuelCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_gas_station, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Data BBM',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Fuel Type ─────────────────────────────────────
            DropdownButtonFormField<String>(
              initialValue: controller.fuelType.value.isEmpty
                  ? null
                  : controller.fuelType.value,
              decoration: const InputDecoration(
                labelText: 'Jenis BBM',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              items: RouteTimeController.fuelTypes
                  .map((type) => DropdownMenuItem(
                        value: type,
                        child: Text(type, style: const TextStyle(fontSize: 14)),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  controller.selectFuelType(val);
                }
              },
            ),
            const SizedBox(height: 12),

            // ── Fuel Cost ─────────────────────────────────────
            _FuelCostField(controller: controller),
            const SizedBox(height: 12),

            // ── Payment Method ────────────────────────────────
            DropdownButtonFormField<String>(
              initialValue: controller.fuelPaymentMethod.value.isEmpty
                  ? null
                  : controller.fuelPaymentMethod.value,
              decoration: const InputDecoration(
                labelText: 'Cara Bayar',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              items: RouteTimeController.paymentMethods
                  .map((method) => DropdownMenuItem(
                        value: method,
                        child:
                            Text(method, style: const TextStyle(fontSize: 14)),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  controller.selectPaymentMethod(val);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: controller.startTime.value.isEmpty
            ? null
            : controller.saveRouteTime,
        icon: const Icon(Icons.save, size: 20),
        label: const Text('Simpan Waktu Keliling'),
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          disabledBackgroundColor: cs.primary.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// FUEL COST FIELD (Stateful for local text controller)
// ═══════════════════════════════════════════════════════════════════════════════

class _FuelCostField extends StatefulWidget {
  final RouteTimeController controller;

  const _FuelCostField({required this.controller});

  @override
  State<_FuelCostField> createState() => _FuelCostFieldState();
}

class _FuelCostFieldState extends State<_FuelCostField> {
  final _costController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.controller.fuelCost.value > 0) {
      _costController.text = widget.controller.fuelCost.value.toString();
    }
  }

  @override
  void dispose() {
    _costController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _costController,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],
      decoration: const InputDecoration(
        labelText: 'Biaya BBM (Rp)',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      onChanged: (value) {
        final cost = int.tryParse(value) ?? 0;
        widget.controller.setFuelCost(cost);
      },
    );
  }
}
