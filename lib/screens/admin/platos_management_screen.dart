import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/admin_provider.dart';
import '../../core/providers/catalog_provider.dart';
import '../../core/providers/supabase_provider.dart';
import '../../models/plato.dart';
import '../../models/ingrediente.dart';
import '../../repositories/admin_repository.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/bottom_sheets/confirmation_bottom_sheet.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/custom_text_field.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';

/// Admin screen for managing platos (CRUD operations)
/// Validates: Requirements 9.1, 9.2, 9.3, 9.4, 9.5
class PlatosManagementScreen extends ConsumerStatefulWidget {
  const PlatosManagementScreen({super.key});

  @override
  ConsumerState<PlatosManagementScreen> createState() =>
      _PlatosManagementScreenState();
}

class _PlatosManagementScreenState
    extends ConsumerState<PlatosManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final platosAsync = ref.watch(allPlatosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Platos'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: platosAsync.when(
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPlatoFormBottomSheet(context, null),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Plato'),
      ),
    );
  }

  Widget _buildPlatosList(List<Plato> platos) {
    if (platos.isEmpty) {
      return const Center(
        child: Text(
          'No hay platos registrados',
          style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: platos.length,
      itemBuilder: (context, index) {
        final plato = platos[index];
        return _buildPlatoCard(plato);
      },
    );
  }

  Widget _buildPlatoCard(Plato plato) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: plato.foto != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  plato.foto!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.restaurant, size: 60),
                ),
              )
            : const Icon(Icons.restaurant, size: 60),
        title: Text(
          plato.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('S/ ${plato.precioBase.toStringAsFixed(2)}'),
            Text(
              plato.esActivo ? 'Activo' : 'Inactivo',
              style: TextStyle(
                color: plato.esActivo ? AppColors.success : AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _showPlatoFormBottomSheet(context, plato);
                break;
              case 'ingredients':
                _showIngredientsBottomSheet(context, plato);
                break;
              case 'deactivate':
                _deactivatePlato(plato);
                break;
              case 'activate':
                _activatePlato(plato);
                break;
              case 'delete':
                _showDeleteConfirmation(context, plato);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'ingredients',
              child: Row(
                children: [
                  Icon(Icons.list_alt, size: 20),
                  SizedBox(width: 8),
                  Text('Ingredientes'),
                ],
              ),
            ),
            if (plato.esActivo)
              const PopupMenuItem(
                value: 'deactivate',
                child: Row(
                  children: [
                    Icon(Icons.visibility_off, size: 20),
                    SizedBox(width: 8),
                    Text('Desactivar'),
                  ],
                ),
              )
            else
              const PopupMenuItem(
                value: 'activate',
                child: Row(
                  children: [
                    Icon(Icons.visibility, size: 20),
                    SizedBox(width: 8),
                    Text('Activar'),
                  ],
                ),
              ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: AppColors.error),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: AppColors.error)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPlatoFormBottomSheet(BuildContext context, Plato? plato) {
    showAppBottomSheet(
      context: context,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      child: _PlatoFormBottomSheet(plato: plato),
    );
  }

  void _showIngredientsBottomSheet(BuildContext context, Plato plato) {
    showAppBottomSheet(
      context: context,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      child: _IngredientsManagementBottomSheet(plato: plato),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Plato plato) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ConfirmationBottomSheet(
        title: 'Eliminar Plato',
        message:
            '¿Estás seguro de que deseas eliminar "${plato.nombre}"? Esta acción no se puede deshacer.',
        confirmButtonText: 'Eliminar',
        cancelButtonText: 'Cancelar',
        confirmButtonColor: AppColors.error,
        icon: Icons.delete_outline,
        onConfirm: () => _deletePlato(plato),
      ),
    );
  }

  Future<void> _deactivatePlato(Plato plato) async {
    try {
      final adminRepo = ref.read(adminRepositoryProvider);
      await adminRepo.deactivatePlato(plato.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plato desactivado exitosamente')),
        );
        ref.invalidate(allPlatosProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  Future<void> _activatePlato(Plato plato) async {
    try {
      final adminRepo = ref.read(adminRepositoryProvider);
      final updatedPlato = plato.copyWith(esActivo: true);
      await adminRepo.updatePlato(updatedPlato);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plato activado exitosamente')),
        );
        ref.invalidate(allPlatosProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  Future<void> _deletePlato(Plato plato) async {
    try {
      final adminRepo = ref.read(adminRepositoryProvider);
      await adminRepo.deletePlato(plato.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plato eliminado exitosamente')),
        );
        ref.invalidate(allPlatosProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }
}

/// Bottom Sheet for creating/editing platos
class _PlatoFormBottomSheet extends ConsumerStatefulWidget {
  final Plato? plato;

  const _PlatoFormBottomSheet({this.plato});

  @override
  ConsumerState<_PlatoFormBottomSheet> createState() =>
      _PlatoFormBottomSheetState();
}

class _PlatoFormBottomSheetState extends ConsumerState<_PlatoFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  late TextEditingController _precioController;
  late TextEditingController _fotoController;
  int? _selectedCategoriaId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.plato?.nombre ?? '');
    _descripcionController = TextEditingController(
      text: widget.plato?.descripcion ?? '',
    );
    _precioController = TextEditingController(
      text: widget.plato?.precioBase.toStringAsFixed(2) ?? '',
    );
    _fotoController = TextEditingController(text: widget.plato?.foto ?? '');
    _selectedCategoriaId = widget.plato?.categoriaId;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _fotoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriasAsync = ref.watch(categoriesProvider);
    final hasCategories = categoriasAsync.maybeWhen(
      data: (categorias) => categorias.isNotEmpty,
      orElse: () => false,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.plato == null ? 'Nuevo Plato' : 'Editar Plato',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _nombreController,
                label: 'Nombre del Plato',
                hint: 'Ej: Ceviche de Pescado',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descripcionController,
                label: 'Descripción',
                hint: 'Descripción del plato',
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _precioController,
                label: 'Precio Base (S/)',
                hint: '0.00',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El precio es requerido';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Ingrese un precio válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              categoriasAsync.when(
                data: (categorias) {
                  if (categorias.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.error),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'No hay categorías disponibles',
                            style: TextStyle(color: AppColors.error),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              ref.invalidate(categoriesProvider);
                            },
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    );
                  }

                  return DropdownButtonFormField<int>(
                    value: _selectedCategoriaId,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(),
                    ),
                    items: categorias.map((categoria) {
                      return DropdownMenuItem(
                        value: categoria.id,
                        child: Text(categoria.nombre),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoriaId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Seleccione una categoría';
                      }
                      return null;
                    },
                  );
                },
                loading: () => const SizedBox(
                  height: 60,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stack) => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.error),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Error al cargar categorías',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        error.toString(),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          ref.invalidate(categoriesProvider);
                        },
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _fotoController,
                label: 'URL de Foto',
                hint: 'https://...',
              ),
              const SizedBox(height: 24),
              if (_isLoading)
                const LoadingIndicator()
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: widget.plato == null ? 'Crear' : 'Guardar',
                        onPressed: hasCategories ? _savePlato : null,
                      ),
                    ),
                  ],
                ),
              if (!hasCategories)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Debe cargar las categorías antes de crear un plato',
                    style: TextStyle(color: AppColors.error, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _savePlato() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final adminRepo = ref.read(adminRepositoryProvider);
      final precio = double.parse(_precioController.text);

      if (widget.plato == null) {
        // Create new plato
        final newPlato = Plato(
          id: 0, // Will be assigned by database
          nombre: _nombreController.text.trim(),
          descripcion: _descripcionController.text.trim().isEmpty
              ? null
              : _descripcionController.text.trim(),
          precioBase: precio,
          categoriaId: _selectedCategoriaId!,
          foto: _fotoController.text.trim().isEmpty
              ? null
              : _fotoController.text.trim(),
          esActivo: true,
        );

        print('Creating plato: ${newPlato.toJson()}'); // Debug log
        await adminRepo.createPlato(newPlato);
        print('Plato created successfully'); // Debug log

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Plato creado exitosamente'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } else {
        // Update existing plato
        final updatedPlato = widget.plato!.copyWith(
          nombre: _nombreController.text.trim(),
          descripcion: _descripcionController.text.trim().isEmpty
              ? null
              : _descripcionController.text.trim(),
          precioBase: precio,
          categoriaId: _selectedCategoriaId!,
          foto: _fotoController.text.trim().isEmpty
              ? null
              : _fotoController.text.trim(),
        );

        await adminRepo.updatePlato(updatedPlato);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Plato actualizado exitosamente'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }

      if (mounted) {
        ref.invalidate(allPlatosProvider);
        Navigator.pop(context);
      }
    } catch (e, stackTrace) {
      print('Error saving plato: $e'); // Debug log
      print('Stack trace: $stackTrace'); // Debug log

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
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

/// Bottom Sheet for managing plato ingredients
class _IngredientsManagementBottomSheet extends ConsumerStatefulWidget {
  final Plato plato;

  const _IngredientsManagementBottomSheet({required this.plato});

  @override
  ConsumerState<_IngredientsManagementBottomSheet> createState() =>
      _IngredientsManagementBottomSheetState();
}

class _IngredientsManagementBottomSheetState
    extends ConsumerState<_IngredientsManagementBottomSheet> {
  final Map<int, double> _ingredientQuantities = {};
  final Map<int, TextEditingController> _controllers = {};
  bool _isLoading = false;
  bool _isInitialLoading = true;
  List<Ingrediente> _ingredientes = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final supabase = ref.read(supabaseServiceProvider);

      // Cargar todos los ingredientes
      final ingredientesData = await supabase.select('ingredientes');
      _ingredientes = ingredientesData
          .map((json) => Ingrediente.fromJson(json))
          .toList();

      // Cargar ingredientes ya asignados al plato
      final platoIngredientesData = await supabase.client
          .from('plato_ingrediente')
          .select()
          .eq('plato_id', widget.plato.id);

      for (final item in platoIngredientesData) {
        final ingredienteId = item['ingrediente_id'] as int;
        final cantidad = (item['cantidad'] as num).toDouble();
        _ingredientQuantities[ingredienteId] = cantidad;
        _controllers[ingredienteId] = TextEditingController(
          text: cantidad.toString(),
        );
      }

      if (mounted) {
        setState(() {
          _isInitialLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isInitialLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cargando datos: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Ingredientes de ${widget.plato.nombre}',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          child: _isInitialLoading
              ? const SizedBox(
                  height: 100,
                  child: Center(child: LoadingIndicator()),
                )
              : _buildIngredientesList(),
        ),
        const SizedBox(height: 16),
        CustomButton(
          text: 'Guardar Ingredientes',
          onPressed: _isLoading || _isInitialLoading ? null : _saveIngredients,
          isLoading: _isLoading,
        ),
      ],
    );
  }

  Widget _buildIngredientesList() {
    if (_ingredientes.isEmpty) {
      return const Center(child: Text('No hay ingredientes disponibles'));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: _ingredientes.length,
      itemBuilder: (context, index) {
        final ingrediente = _ingredientes[index];
        final isSelected = _ingredientQuantities.containsKey(ingrediente.id);

        // Crear controller si no existe
        if (!_controllers.containsKey(ingrediente.id)) {
          _controllers[ingrediente.id] = TextEditingController(text: '1.0');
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
                      _ingredientQuantities[ingrediente.id] = 1.0;
                      _controllers[ingrediente.id]?.text = '1.0';
                    } else {
                      _ingredientQuantities.remove(ingrediente.id);
                    }
                  });
                },
                title: Text(ingrediente.nombre),
                subtitle: Text(
                  'Unidad: ${ingrediente.unidadMedida} - Costo: S/ ${ingrediente.costoUnitario.toStringAsFixed(2)}',
                ),
              ),
              if (isSelected)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: TextFormField(
                    controller: _controllers[ingrediente.id],
                    decoration: InputDecoration(
                      labelText: 'Cantidad (${ingrediente.unidadMedida})',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final newCantidad = double.tryParse(value);
                      if (newCantidad != null && newCantidad > 0) {
                        _ingredientQuantities[ingrediente.id] = newCantidad;
                      }
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveIngredients() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final adminRepo = ref.read(adminRepositoryProvider);
      final ingredientes = _ingredientQuantities.entries
          .map(
            (entry) => PlatoIngrediente(
              ingredienteId: entry.key,
              cantidad: entry.value,
            ),
          )
          .toList();

      await adminRepo.updatePlatoIngredients(widget.plato.id, ingredientes);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ingredientes actualizados exitosamente'),
          ),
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

/// Provider for all platos (including inactive ones for admin)
final allPlatosProvider = FutureProvider<List<Plato>>((ref) async {
  final supabase = ref.watch(supabaseServiceProvider);
  final records = await supabase.select('platos');
  return records.map((json) => Plato.fromJson(json)).toList();
});

/// Provider for all ingredientes
final allIngredientesProvider = FutureProvider<List<Ingrediente>>((ref) async {
  final supabase = ref.watch(supabaseServiceProvider);
  final records = await supabase.select('ingredientes');
  return records.map((json) => Ingrediente.fromJson(json)).toList();
});
