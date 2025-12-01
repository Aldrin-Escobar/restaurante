import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/admin_provider.dart';
import '../../core/providers/supabase_provider.dart';
import '../../models/plato.dart';
import '../../models/plato_del_dia.dart';
import '../../repositories/admin_repository.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/bottom_sheets/confirmation_bottom_sheet.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/loading_indicator.dart';

/// Admin screen for managing daily menu
class DailyMenuManagementScreen extends ConsumerStatefulWidget {
  const DailyMenuManagementScreen({super.key});

  @override
  ConsumerState<DailyMenuManagementScreen> createState() =>
      _DailyMenuManagementScreenState();
}

class _DailyMenuManagementScreenState
    extends ConsumerState<DailyMenuManagementScreen> {
  DateTime _selectedDate = DateTime.now();
  List<PlatoDelDia> _menuItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenuForDate();
  }

  Future<void> _loadMenuForDate() async {
    setState(() => _isLoading = true);

    try {
      final supabase = ref.read(supabaseServiceProvider);
      final fechaStr = _selectedDate.toIso8601String().split('T')[0];

      final response = await supabase.client
          .from('menus_dia')
          .select('*, platos!inner(*)')
          .eq('fecha', fechaStr);

      _menuItems = (response as List).map((item) {
        final platoData = item['platos'] as Map<String, dynamic>;
        return PlatoDelDia(
          id: item['id'] as int,
          plato: Plato.fromJson(platoData),
          fecha: DateTime.parse(item['fecha'] as String),
          precio: (item['precio'] as num).toDouble(),
          esEspecial: item['es_especial'] as bool? ?? false,
        );
      }).toList();

      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Menú del Día'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildDateSelector(),
          Expanded(child: _buildMenuContent()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showConfigureMenuBottomSheet(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Configurar Menú'),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                _selectedDate = _selectedDate.subtract(const Duration(days: 1));
              });
              _loadMenuForDate();
            },
          ),
          Expanded(
            child: InkWell(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_today, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _formatDate(_selectedDate),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                _selectedDate = _selectedDate.add(const Duration(days: 1));
              });
              _loadMenuForDate();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuContent() {
    if (_isLoading) {
      return const Center(child: LoadingIndicator());
    }

    if (_menuItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu,
              size: 64,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'No hay menú configurado para esta fecha',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'Presiona el botón + para configurar',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _menuItems.length,
      itemBuilder: (context, index) {
        final item = _menuItems[index];
        return _buildMenuItemCard(item);
      },
    );
  }

  Widget _buildMenuItemCard(PlatoDelDia item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: item.plato.foto != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.plato.foto!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.restaurant, size: 60),
                ),
              )
            : const Icon(Icons.restaurant, size: 60),
        title: Text(
          item.plato.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('S/ ${item.precio.toStringAsFixed(2)}'),
            if (item.esEspecial)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'ESPECIAL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: AppColors.error),
          onPressed: () => _confirmDeleteItem(item),
        ),
      ),
    );
  }

  void _confirmDeleteItem(PlatoDelDia item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ConfirmationBottomSheet(
        title: 'Eliminar del Menú',
        message: '¿Eliminar "${item.plato.nombre}" del menú de este día?',
        confirmButtonText: 'Eliminar',
        cancelButtonText: 'Cancelar',
        confirmButtonColor: AppColors.error,
        icon: Icons.delete_outline,
        onConfirm: () => _deleteMenuItem(item),
      ),
    );
  }

  Future<void> _deleteMenuItem(PlatoDelDia item) async {
    try {
      final supabase = ref.read(supabaseServiceProvider);
      await supabase.client.from('menus_dia').delete().eq('id', item.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plato eliminado del menú')),
        );
        _loadMenuForDate();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return '${date.day} de ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _loadMenuForDate();
    }
  }

  void _showConfigureMenuBottomSheet(BuildContext context) {
    showAppBottomSheet(
      context: context,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      child: _ConfigureMenuBottomSheet(
        fecha: _selectedDate,
        existingItems: _menuItems,
        onSaved: () => _loadMenuForDate(),
      ),
    );
  }
}

/// Bottom Sheet for configuring daily menu
class _ConfigureMenuBottomSheet extends ConsumerStatefulWidget {
  final DateTime fecha;
  final List<PlatoDelDia> existingItems;
  final VoidCallback onSaved;

  const _ConfigureMenuBottomSheet({
    required this.fecha,
    required this.existingItems,
    required this.onSaved,
  });

  @override
  ConsumerState<_ConfigureMenuBottomSheet> createState() =>
      _ConfigureMenuBottomSheetState();
}

class _ConfigureMenuBottomSheetState
    extends ConsumerState<_ConfigureMenuBottomSheet> {
  final Map<int, MenuItemConfig> _menuItems = {};
  final Map<int, TextEditingController> _priceControllers = {};
  bool _isLoading = false;
  bool _isInitialLoading = true;
  List<Plato> _platos = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    for (final controller in _priceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final supabase = ref.read(supabaseServiceProvider);

      // Cargar todos los platos activos
      final platosData = await supabase.client
          .from('platos')
          .select()
          .eq('es_activo', true);

      _platos = (platosData as List)
          .map((json) => Plato.fromJson(json))
          .toList();

      // Pre-seleccionar los platos existentes en el menú
      for (final item in widget.existingItems) {
        _menuItems[item.plato.id] = MenuItemConfig(
          platoId: item.plato.id,
          precio: item.precio,
          esEspecial: item.esEspecial,
        );
        _priceControllers[item.plato.id] = TextEditingController(
          text: item.precio.toStringAsFixed(2),
        );
      }

      if (mounted) setState(() => _isInitialLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() => _isInitialLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Configurar Menú del Día',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          _formatDate(widget.fecha),
          style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          child: _isInitialLoading
              ? const Center(child: LoadingIndicator())
              : _buildPlatosList(),
        ),
        const SizedBox(height: 16),
        CustomButton(
          text: 'Guardar Menú',
          onPressed: _isLoading || _isInitialLoading ? null : _saveMenu,
          isLoading: _isLoading,
        ),
      ],
    );
  }

  Widget _buildPlatosList() {
    if (_platos.isEmpty) {
      return const Center(child: Text('No hay platos disponibles'));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: _platos.length,
      itemBuilder: (context, index) {
        final plato = _platos[index];
        final isSelected = _menuItems.containsKey(plato.id);
        final config = _menuItems[plato.id];

        // Crear controller si no existe
        if (!_priceControllers.containsKey(plato.id)) {
          _priceControllers[plato.id] = TextEditingController(
            text: plato.precioBase.toStringAsFixed(2),
          );
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Column(
            children: [
              CheckboxListTile(
                value: isSelected,
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _menuItems[plato.id] = MenuItemConfig(
                        platoId: plato.id,
                        precio: plato.precioBase,
                        esEspecial: false,
                      );
                      _priceControllers[plato.id]?.text = plato.precioBase
                          .toStringAsFixed(2);
                    } else {
                      _menuItems.remove(plato.id);
                    }
                  });
                },
                title: Text(plato.nombre),
                subtitle: Text(
                  'Precio base: S/ ${plato.precioBase.toStringAsFixed(2)}',
                ),
                secondary: plato.foto != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          plato.foto!,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.restaurant),
                        ),
                      )
                    : const Icon(Icons.restaurant),
              ),
              if (isSelected && config != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceControllers[plato.id],
                          decoration: const InputDecoration(
                            labelText: 'Precio del día',
                            prefixText: 'S/ ',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final precio = double.tryParse(value);
                            if (precio != null) {
                              _menuItems[plato.id] = config.copyWith(
                                precio: precio,
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Row(
                        children: [
                          Checkbox(
                            value: config.esEspecial,
                            onChanged: (value) {
                              setState(() {
                                _menuItems[plato.id] = config.copyWith(
                                  esEspecial: value ?? false,
                                );
                              });
                            },
                          ),
                          const Text('Especial'),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _saveMenu() async {
    if (_menuItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione al menos un plato')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final adminRepo = ref.read(adminRepositoryProvider);
      final items = _menuItems.values
          .map(
            (config) => MenuDiaItem(
              platoId: config.platoId,
              precio: config.precio,
              esEspecial: config.esEspecial,
            ),
          )
          .toList();

      await adminRepo.configureDailyMenu(widget.fecha, items);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Menú del día guardado exitosamente')),
        );
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

/// Configuration for a menu item
class MenuItemConfig {
  final int platoId;
  final double precio;
  final bool esEspecial;

  MenuItemConfig({
    required this.platoId,
    required this.precio,
    required this.esEspecial,
  });

  MenuItemConfig copyWith({int? platoId, double? precio, bool? esEspecial}) {
    return MenuItemConfig(
      platoId: platoId ?? this.platoId,
      precio: precio ?? this.precio,
      esEspecial: esEspecial ?? this.esEspecial,
    );
  }
}
