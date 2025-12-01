import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/admin_provider.dart';
import '../../core/providers/home_provider.dart';
import '../../core/providers/catalog_provider.dart';
import '../../models/promocion.dart';
import '../../models/plato.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/custom_text_field.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';

/// Admin screen for managing promotions
/// Validates: Requirements 10.1, 10.2, 10.3, 10.4, 10.5
class PromotionsManagementScreen extends ConsumerStatefulWidget {
  const PromotionsManagementScreen({super.key});

  @override
  ConsumerState<PromotionsManagementScreen> createState() =>
      _PromotionsManagementScreenState();
}

class _PromotionsManagementScreenState
    extends ConsumerState<PromotionsManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final promotionsAsync = ref.watch(activePromotionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Promociones'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: promotionsAsync.when(
        data: (promotions) => _buildPromotionsList(promotions),
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, stack) => Center(
          child: ErrorDisplayWidget(
            message: error.toString(),
            onRetry: () {
              ref.invalidate(activePromotionsProvider);
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPromotionFormBottomSheet(context, null),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Nueva Promoción'),
      ),
    );
  }

  Widget _buildPromotionsList(List<Promocion> promotions) {
    if (promotions.isEmpty) {
      return const Center(
        child: Text(
          'No hay promociones registradas',
          style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: promotions.length,
      itemBuilder: (context, index) {
        final promocion = promotions[index];
        return _buildPromotionCard(promocion);
      },
    );
  }

  Widget _buildPromotionCard(Promocion promocion) {
    final now = DateTime.now();
    final isActive =
        promocion.esActivo &&
        now.isAfter(promocion.fechaInicio) &&
        (promocion.fechaFin == null || now.isBefore(promocion.fechaFin!));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive
              ? AppColors.success
              : AppColors.textSecondary,
          child: Icon(
            isActive ? Icons.local_offer : Icons.local_offer_outlined,
            color: Colors.white,
          ),
        ),
        title: Text(
          promocion.titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              promocion.tipoDescuento == 'PORCENTAJE'
                  ? '${promocion.valorDescuento.toStringAsFixed(0)}% de descuento'
                  : 'S/ ${promocion.valorDescuento.toStringAsFixed(2)} de descuento',
            ),
            Text(
              'Desde: ${_formatDate(promocion.fechaInicio)} - Hasta: ${promocion.fechaFin != null ? _formatDate(promocion.fechaFin!) : 'Sin límite'}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              isActive ? 'Activa' : 'Inactiva',
              style: TextStyle(
                color: isActive ? AppColors.success : AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'assign':
                _showAssignPlatosBottomSheet(context, promocion);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'assign',
              child: Row(
                children: [
                  Icon(Icons.restaurant_menu, size: 20),
                  SizedBox(width: 8),
                  Text('Asignar Platos'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _showPromotionFormBottomSheet(
    BuildContext context,
    Promocion? promocion,
  ) {
    showAppBottomSheet(
      context: context,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      child: _PromotionFormBottomSheet(promocion: promocion),
    );
  }

  void _showAssignPlatosBottomSheet(BuildContext context, Promocion promocion) {
    showAppBottomSheet(
      context: context,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      child: _AssignPlatosBottomSheet(promocion: promocion),
    );
  }
}

/// Bottom Sheet for creating/editing promotions
class _PromotionFormBottomSheet extends ConsumerStatefulWidget {
  final Promocion? promocion;

  const _PromotionFormBottomSheet({this.promocion});

  @override
  ConsumerState<_PromotionFormBottomSheet> createState() =>
      _PromotionFormBottomSheetState();
}

class _PromotionFormBottomSheetState
    extends ConsumerState<_PromotionFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tituloController;
  late TextEditingController _descripcionController;
  late TextEditingController _valorDescuentoController;
  String _tipoDescuento = 'PORCENTAJE';
  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(
      text: widget.promocion?.titulo ?? '',
    );
    _descripcionController = TextEditingController(
      text: widget.promocion?.descripcion ?? '',
    );
    _valorDescuentoController = TextEditingController(
      text: widget.promocion?.valorDescuento.toString() ?? '',
    );
    _tipoDescuento = widget.promocion?.tipoDescuento ?? 'PORCENTAJE';
    _fechaInicio = widget.promocion?.fechaInicio;
    _fechaFin = widget.promocion?.fechaFin;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _valorDescuentoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.promocion == null
                    ? 'Nueva Promoción'
                    : 'Editar Promoción',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _tituloController,
                label: 'Título',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El título es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descripcionController,
                label: 'Descripción',
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _tipoDescuento,
                decoration: const InputDecoration(
                  labelText: 'Tipo de Descuento',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'PORCENTAJE',
                    child: Text('Porcentaje (%)'),
                  ),
                  DropdownMenuItem(
                    value: 'FIJO',
                    child: Text('Monto Fijo (S/)'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _tipoDescuento = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _valorDescuentoController,
                label: _tipoDescuento == 'PORCENTAJE'
                    ? 'Valor del Descuento (%)'
                    : 'Valor del Descuento (S/)',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El valor del descuento es requerido';
                  }
                  final number = double.tryParse(value);
                  if (number == null || number <= 0) {
                    return 'Ingrese un valor válido';
                  }
                  if (_tipoDescuento == 'PORCENTAJE' && number > 100) {
                    return 'El porcentaje no puede ser mayor a 100';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Fecha de Inicio'),
                subtitle: Text(
                  _fechaInicio != null
                      ? _formatDate(_fechaInicio!)
                      : 'Seleccionar fecha',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectFechaInicio(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: AppColors.border),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Fecha de Fin (Opcional)'),
                subtitle: Text(
                  _fechaFin != null
                      ? _formatDate(_fechaFin!)
                      : 'Sin fecha de fin',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_fechaFin != null)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _fechaFin = null;
                          });
                        },
                      ),
                    const Icon(Icons.calendar_today),
                  ],
                ),
                onTap: () => _selectFechaFin(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: AppColors.border),
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: widget.promocion == null
                    ? 'Crear Promoción'
                    : 'Guardar Cambios',
                onPressed: _isLoading ? null : _savePromotion,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _selectFechaInicio(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaInicio ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _fechaInicio = picked;
      });
    }
  }

  Future<void> _selectFechaFin(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaFin ?? _fechaInicio ?? DateTime.now(),
      firstDate: _fechaInicio ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _fechaFin = picked;
      });
    }
  }

  Future<void> _savePromotion() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_fechaInicio == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione una fecha de inicio')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final adminRepo = ref.read(adminRepositoryProvider);

      final promocion = Promocion(
        id: widget.promocion?.id ?? 0,
        titulo: _tituloController.text,
        descripcion: _descripcionController.text.isEmpty
            ? null
            : _descripcionController.text,
        tipoDescuento: _tipoDescuento,
        valorDescuento: double.parse(_valorDescuentoController.text),
        fechaInicio: _fechaInicio!,
        fechaFin: _fechaFin,
        esActivo: true,
      );

      await adminRepo.createPromotion(promocion);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Promoción guardada exitosamente')),
        );
        ref.invalidate(activePromotionsProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

/// Bottom Sheet for assigning platos to a promotion
class _AssignPlatosBottomSheet extends ConsumerStatefulWidget {
  final Promocion promocion;

  const _AssignPlatosBottomSheet({required this.promocion});

  @override
  ConsumerState<_AssignPlatosBottomSheet> createState() =>
      _AssignPlatosBottomSheetState();
}

class _AssignPlatosBottomSheetState
    extends ConsumerState<_AssignPlatosBottomSheet> {
  final Set<int> _selectedPlatoIds = {};
  bool _isLoading = false;
  bool _isLoadingAssigned = true;

  @override
  void initState() {
    super.initState();
    _loadAssignedPlatos();
  }

  Future<void> _loadAssignedPlatos() async {
    try {
      final adminRepo = ref.read(adminRepositoryProvider);
      final assignedIds = await adminRepo.getPlatosForPromotion(
        widget.promocion.id,
      );
      if (mounted) {
        setState(() {
          _selectedPlatoIds.addAll(assignedIds);
          _isLoadingAssigned = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingAssigned = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final platosAsync = ref.watch(allPlatosProvider);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Asignar Platos a "${widget.promocion.titulo}"',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.4,
            child: _isLoadingAssigned
                ? const Center(child: LoadingIndicator())
                : platosAsync.when(
                    data: (platos) => _buildPlatosList(platos),
                    loading: () => const Center(child: LoadingIndicator()),
                    error: (error, stack) => Center(
                      child: ErrorDisplayWidget(
                        message: error.toString(),
                        onRetry: () {
                          ref.invalidate(allPlatosProvider);
                        },
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: 'Guardar Asignación',
            onPressed: _isLoading ? null : _saveAssignment,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildPlatosList(List<Plato> platos) {
    if (platos.isEmpty) {
      return const Center(child: Text('No hay platos disponibles'));
    }

    return ListView.builder(
      itemCount: platos.length,
      itemBuilder: (context, index) {
        final plato = platos[index];
        final isSelected = _selectedPlatoIds.contains(plato.id);

        return CheckboxListTile(
          value: isSelected,
          onChanged: (value) {
            setState(() {
              if (value == true) {
                _selectedPlatoIds.add(plato.id);
              } else {
                _selectedPlatoIds.remove(plato.id);
              }
            });
          },
          title: Text(plato.nombre),
          subtitle: Text('S/ ${plato.precioBase.toStringAsFixed(2)}'),
          secondary: plato.foto != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    plato.foto!,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.restaurant),
                  ),
                )
              : const Icon(Icons.restaurant),
        );
      },
    );
  }

  Future<void> _saveAssignment() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final adminRepo = ref.read(adminRepositoryProvider);
      await adminRepo.assignPlatosToPromotion(
        widget.promocion.id,
        _selectedPlatoIds.toList(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Platos asignados exitosamente')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
