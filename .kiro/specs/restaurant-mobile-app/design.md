# Design Document

## Overview

La aplicación móvil del restaurante será desarrollada en Flutter para soportar iOS y Android desde una única base de código. La arquitectura seguirá el patrón Clean Architecture con separación clara entre capas de presentación, dominio y datos. Supabase proporcionará autenticación, base de datos PostgreSQL en tiempo real y almacenamiento de archivos para fotos de platos.

### UI/UX Design Reference

Los mockups de diseño de la interfaz se encuentran en `assets/design/`:
- `Captura de pantalla 2025-11-30 a la(s) 8.48.59 p. m..png`
- `Captura de pantalla 2025-11-30 a la(s) 8.49.38 p. m..png`

Todas las pantallas de la aplicación deben seguir fielmente estos diseños, incluyendo:
- Esquema de colores y paleta
- Tipografía y tamaños de fuente
- Espaciado y márgenes
- Componentes UI (botones, cards, inputs)
- Layout y estructura de navegación
- Iconografía y elementos visuales

### UI Interaction Pattern: Bottom Sheets

**IMPORTANTE**: Todas las interacciones modales en la aplicación deben usar **Bottom Sheets** en lugar de diálogos modales tradicionales.

**Casos de uso para Bottom Sheets**:
- Formularios (crear/editar platos, reservas, pedidos)
- Filtros (categorías, promociones, fechas)
- Confirmaciones (cancelar reserva, eliminar plato)
- Selección de opciones (cantidad, horario de recojo)
- Detalles expandibles (detalle de plato, detalle de pedido)
- Acciones rápidas (cambiar estado de pedido, marcar disponibilidad)

**Tipos de Bottom Sheets a usar**:
1. **Modal Bottom Sheet** (`showModalBottomSheet`): Para formularios y acciones que requieren atención completa
2. **Draggable Bottom Sheet** (`DraggableScrollableSheet`): Para contenido que puede expandirse/contraerse
3. **Persistent Bottom Sheet** (Scaffold bottomSheet): Para acciones contextuales persistentes

**Características**:
- Animación suave desde abajo
- Fondo semi-transparente (scrim)
- Arrastrable para cerrar
- Esquinas redondeadas superiores
- Handle visual en la parte superior (línea horizontal)
- Altura adaptable al contenido
- Soporte para scroll cuando el contenido es largo

### Tecnologías Principales

- **Frontend**: Flutter 3.x con Dart
- **Backend**: Supabase (PostgreSQL + Auth + Storage + Realtime)
- **State Management**: Riverpod para gestión de estado reactivo
- **Routing**: go_router para navegación declarativa
- **Local Storage**: shared_preferences para configuración y Hive para caché offline
- **Notificaciones**: Firebase Cloud Messaging (FCM)
- **Testing**: flutter_test + mockito para unit tests, faker para property-based testing

## Architecture

### Patrón: Riverpod + Repository Pattern

Esta arquitectura simplificada organiza el código en capas pragmáticas sin el overhead de Clean Architecture completa:

1. **UI Layer (Screens + Widgets)**: Pantallas y componentes visuales
2. **State Management (Providers)**: Riverpod providers para estado reactivo
3. **Repository Layer**: Lógica de negocio y acceso a datos
4. **Services Layer**: Servicios compartidos (Supabase, Notifications, Storage)
5. **Models**: Entidades de datos simples

### Estructura de Carpetas

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_routes.dart
│   │   └── app_strings.dart
│   ├── providers/
│   │   ├── supabase_provider.dart
│   │   └── auth_provider.dart
│   ├── services/
│   │   ├── supabase_service.dart
│   │   ├── notification_service.dart
│   │   └── storage_service.dart
│   ├── utils/
│   │   ├── validators.dart
│   │   ├── formatters.dart
│   │   └── extensions.dart
│   └── errors/
│       └── app_exception.dart
├── models/
│   ├── user.dart
│   ├── plato.dart
│   ├── categoria.dart
│   ├── promocion.dart
│   ├── reserva.dart
│   ├── pedido.dart
│   └── ingrediente.dart
├── repositories/
│   ├── auth_repository.dart
│   ├── home_repository.dart
│   ├── catalog_repository.dart
│   ├── reservation_repository.dart
│   ├── order_repository.dart
│   ├── admin_repository.dart
│   ├── kitchen_repository.dart
│   └── reports_repository.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   └── profile_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── catalog/
│   │   ├── catalog_screen.dart
│   │   └── plato_detail_screen.dart
│   ├── reservations/
│   │   ├── create_reservation_screen.dart
│   │   └── reservations_list_screen.dart
│   ├── orders/
│   │   ├── cart_screen.dart
│   │   ├── order_status_screen.dart
│   │   └── order_history_screen.dart
│   ├── admin/
│   │   ├── admin_home_screen.dart
│   │   ├── platos_management_screen.dart
│   │   ├── promotions_screen.dart
│   │   └── stock_screen.dart
│   ├── kitchen/
│   │   └── kitchen_panel_screen.dart
│   └── reports/
│       └── reports_dashboard_screen.dart
├── widgets/
│   ├── shared/
│   │   ├── custom_button.dart
│   │   ├── custom_text_field.dart
│   │   ├── loading_indicator.dart
│   │   ├── error_widget.dart
│   │   └── bottom_sheets/
│   │       ├── base_bottom_sheet.dart
│   │       ├── form_bottom_sheet.dart
│   │       ├── filter_bottom_sheet.dart
│   │       └── confirmation_bottom_sheet.dart
│   └── [feature-specific widgets]
└── main.dart
```

### Bottom Sheet Components

Todos los componentes de Bottom Sheet deben seguir un patrón consistente:

```dart
// Base Bottom Sheet con handle y esquinas redondeadas
class BaseBottomSheet extends StatelessWidget {
  final Widget child;
  final double? initialChildSize;
  final double? minChildSize;
  final double? maxChildSize;
  
  const BaseBottomSheet({
    required this.child,
    this.initialChildSize = 0.5,
    this.minChildSize = 0.25,
    this.maxChildSize = 0.95,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle visual
          Container(
            margin: EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// Ejemplo de uso para formularios
void showFormBottomSheet(BuildContext context, Widget form) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: BaseBottomSheet(
        initialChildSize: 0.7,
        child: form,
      ),
    ),
  );
}

// Ejemplo de uso para confirmaciones
void showConfirmationBottomSheet(
  BuildContext context, {
  required String title,
  required String message,
  required VoidCallback onConfirm,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => BaseBottomSheet(
      initialChildSize: 0.3,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Text(message),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancelar'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    child: Text('Confirmar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
```

### Flujo de Datos Simplificado

```
UI Widget → Riverpod Provider → Repository → Supabase Service → PostgreSQL
     ↑                                                    ↓
     └──────────── State Update ←────────────────────────┘
```

### Ventajas de esta Arquitectura

1. **Menos Boilerplate**: No necesitas DTOs, mappers, ni use cases separados
2. **Más Rápido**: Menos archivos = desarrollo más ágil
3. **Fácil de Entender**: Flujo directo de datos
4. **Testeable**: Los repositories son fáciles de mockear
5. **Escalable**: Puedes agregar capas después si es necesario

## Components and Interfaces

### 1. Authentication Module

**Model**:
```dart
class User {
  final int id;
  final String nombre;
  final String? email;
  final String? telefono;
  final String rol;
  final Map<String, dynamic>? preferencias;
  final List<String>? alergias;
}
```

**Repository**:
```dart
class AuthRepository {
  final SupabaseService _supabase;
  
  Future<User> register(String email, String password, String nombre);
  Future<User> login(String email, String password);
  Future<void> recoverPassword(String email);
  Future<User> updateProfile(User user);
  Future<void> logout();
  Stream<User?> get authStateChanges;
}
```

**Provider**:
```dart
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(supabaseServiceProvider));
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = StateProvider<User?>((ref) => null);
```

### 2. Home Module

**Models**:
```dart
class Promocion {
  final int id;
  final String titulo;
  final String? descripcion;
  final String tipoDescuento;
  final double valorDescuento;
  final DateTime fechaInicio;
  final DateTime? fechaFin;
  final bool esActivo;
}

class PlatoDelDia {
  final int id;
  final Plato plato;
  final DateTime fecha;
  final double precio;
  final bool esEspecial;
}
```

**Repository**:
```dart
class HomeRepository {
  final SupabaseService _supabase;
  
  Future<List<Promocion>> getActivePromotions();
  Future<List<PlatoDelDia>> getTodayMenu();
  Future<Pedido?> getLastOrder(int userId);
}
```

**Providers**:
```dart
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.read(supabaseServiceProvider));
});

final activePromotionsProvider = FutureProvider<List<Promocion>>((ref) {
  return ref.watch(homeRepositoryProvider).getActivePromotions();
});

final todayMenuProvider = FutureProvider<List<PlatoDelDia>>((ref) {
  return ref.watch(homeRepositoryProvider).getTodayMenu();
});
```

### 3. Catalog Module

**Models**:
```dart
class Plato {
  final int id;
  final String nombre;
  final String? descripcion;
  final double precioBase;
  final int categoriaId;
  final String? foto;
  final bool esActivo;
  final List<Ingrediente>? ingredientes;
  final Promocion? promocionActiva;
  
  double get precioFinal => promocionActiva != null 
    ? calculateDiscountedPrice() 
    : precioBase;
}

class Categoria {
  final int id;
  final String nombre;
}
```

**Repository**:
```dart
class CatalogRepository {
  final SupabaseService _supabase;
  
  Future<List<Plato>> getAllPlatos();
  Future<List<Plato>> getPlatosByCategory(int categoryId);
  Future<List<Plato>> getPlatosInPromotion();
  Future<Plato> getPlatoDetail(int platoId);
  Future<List<Categoria>> getCategories();
}
```

**Providers**:
```dart
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.read(supabaseServiceProvider));
});

final categoriesProvider = FutureProvider<List<Categoria>>((ref) {
  return ref.watch(catalogRepositoryProvider).getCategories();
});

final platosProvider = FutureProvider.family<List<Plato>, CatalogFilter>((ref, filter) {
  final repo = ref.watch(catalogRepositoryProvider);
  if (filter.categoryId != null) {
    return repo.getPlatosByCategory(filter.categoryId!);
  } else if (filter.onlyPromotions) {
    return repo.getPlatosInPromotion();
  }
  return repo.getAllPlatos();
});
```

### 4. Reservations Module

**Model**:
```dart
class Reserva {
  final int id;
  final int clienteId;
  final int? mesaId;
  final DateTime fechaHora;
  final int? numPersonas;
  final String tipo; // MESA, TAKEAWAY
  final String estado; // PENDIENTE, CONFIRMADA, CANCELADA, COMPLETADA
  final String? notas;
  final String? codigoConfirmacion;
}
```

**Repository**:
```dart
class ReservationRepository {
  final SupabaseService _supabase;
  
  Future<Reserva> createReservation(Reserva reserva);
  Future<List<Reserva>> getUserReservations(int userId);
  Future<List<Reserva>> getFutureReservations(int userId);
  Future<void> cancelReservation(int reservaId);
  String generateConfirmationCode();
}
```

**Providers**:
```dart
final reservationRepositoryProvider = Provider<ReservationRepository>((ref) {
  return ReservationRepository(ref.read(supabaseServiceProvider));
});

final userReservationsProvider = FutureProvider.family<List<Reserva>, int>((ref, userId) {
  return ref.watch(reservationRepositoryProvider).getUserReservations(userId);
});
```

### 5. Orders Module

**Models**:
```dart
class Pedido {
  final int id;
  final int clienteId;
  final int? reservaId;
  final String tipo;
  final String estado;
  final double totalBruto;
  final double descuentoTotal;
  final double totalNeto;
  final DateTime creadoEn;
  final List<PedidoDetalle>? detalles;
}

class PedidoDetalle {
  final int id;
  final int pedidoId;
  final int platoId;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;
}

class CarritoItem {
  final Plato plato;
  int cantidad;
}
```

**Repository**:
```dart
class OrderRepository {
  final SupabaseService _supabase;
  
  Future<Pedido> createOrder(Pedido pedido, List<PedidoDetalle> detalles);
  Future<List<Pedido>> getUserOrders(int userId);
  Future<Pedido> getOrderDetail(int pedidoId);
  Future<List<PedidoDetalle>> getOrderItems(int pedidoId);
  Future<void> updateOrderStatus(int pedidoId, String estado);
}
```

**Providers**:
```dart
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.read(supabaseServiceProvider));
});

// Cart state management
final cartProvider = StateNotifierProvider<CartNotifier, List<CarritoItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<CarritoItem>> {
  CartNotifier() : super([]);
  
  void addItem(Plato plato, int cantidad);
  void removeItem(int platoId);
  void updateQuantity(int platoId, int cantidad);
  void clear();
  
  double get totalBruto => /* calculate */;
  double get descuentoTotal => /* calculate */;
  double get totalNeto => /* calculate */;
}
```

### 6. Admin Module

**Repository**:
```dart
class AdminRepository {
  final SupabaseService _supabase;
  
  // Platos
  Future<Plato> createPlato(Plato plato);
  Future<Plato> updatePlato(Plato plato);
  Future<void> deactivatePlato(int platoId);
  Future<void> deletePlato(int platoId);
  Future<void> updatePlatoIngredients(int platoId, List<PlatoIngrediente> ingredientes);
  
  // Promociones
  Future<Promocion> createPromotion(Promocion promocion);
  Future<void> assignPlatosToPromotion(int promocionId, List<int> platoIds);
  
  // Menú del día
  Future<void> configureDailyMenu(DateTime fecha, List<MenuDia> items);
  Future<Map<DateTime, List<MenuDia>>> getMenuCalendar(DateTime inicio, DateTime fin);
  
  // Stock
  Future<List<StockIngrediente>> getStock();
  Future<void> adjustStock(int ingredienteId, double cantidad, int userId);
}
```

**Providers**:
```dart
final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.read(supabaseServiceProvider));
});

final stockProvider = FutureProvider<List<StockIngrediente>>((ref) {
  return ref.watch(adminRepositoryProvider).getStock();
});
```

### 7. Kitchen Module

**Repository**:
```dart
class KitchenRepository {
  final SupabaseService _supabase;
  
  Future<List<Pedido>> getActivePedidos();
  Future<List<Pedido>> getPedidosByStatus(String estado);
  Future<void> updatePedidoStatus(int pedidoId, String estado, int userId);
  Future<List<Reserva>> getTodayReservations();
  Future<void> updateReservationStatus(int reservaId, String estado);
}
```

**Providers**:
```dart
final kitchenRepositoryProvider = Provider<KitchenRepository>((ref) {
  return KitchenRepository(ref.read(supabaseServiceProvider));
});

final activePedidosProvider = StreamProvider<List<Pedido>>((ref) {
  // Realtime subscription to active orders
  return ref.watch(kitchenRepositoryProvider).watchActivePedidos();
});
```

### 8. Reports Module

**Models**:
```dart
class VentasReport {
  final String periodo;
  final double totalVentas;
  final int numPedidos;
}

class PlatoVentas {
  final Plato plato;
  final int cantidadVendida;
  final double totalVentas;
}
```

**Repository**:
```dart
class ReportsRepository {
  final SupabaseService _supabase;
  
  Future<VentasReport> getSalesReport(DateTime inicio, DateTime fin, String periodo);
  Future<List<PlatoVentas>> getSalesByPlato(DateTime inicio, DateTime fin);
  Future<List<PromocionEfectividad>> getSalesByPromotion(DateTime inicio, DateTime fin);
  Future<List<MargenPlato>> getMarginByPlato(DateTime inicio, DateTime fin);
  Future<String> exportReport(String reportType, DateTime inicio, DateTime fin);
}
```

**Providers**:
```dart
final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepository(ref.read(supabaseServiceProvider));
});

final salesReportProvider = FutureProvider.family<VentasReport, DateRange>((ref, range) {
  return ref.watch(reportsRepositoryProvider).getSalesReport(range.inicio, range.fin, range.periodo);
});
```

### 9. Notifications Module

**Service**:
```dart
class NotificationService {
  final FirebaseMessaging _fcm;
  
  Future<void> initialize();
  Future<void> sendNotification(String userId, String title, String body, Map<String, dynamic> data);
  Future<void> scheduleNotification(DateTime when, String userId, String title, String body);
  Future<void> updatePreferences(int userId, Map<String, bool> preferences);
}
```

**Provider**:
```dart
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
```

## Data Models

Todos los modelos son clases simples de Dart con:
- Constructores con parámetros nombrados
- Método `fromJson` para deserialización desde Supabase
- Método `toJson` para serialización hacia Supabase
- Método `copyWith` para crear copias inmutables con cambios

### Ejemplo de Modelo Completo

```dart
class User {
  final int id;
  final String nombre;
  final String? email;
  final String? telefono;
  final String rol;
  final Map<String, dynamic>? preferencias;
  final List<String>? alergias;

  User({
    required this.id,
    required this.nombre,
    this.email,
    this.telefono,
    required this.rol,
    this.preferencias,
    this.alergias,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      nombre: json['nombre'],
      email: json['email'],
      telefono: json['telefono'],
      rol: json['rol'],
      preferencias: json['preferencias'],
      alergias: json['alergias'] != null 
        ? List<String>.from(json['alergias']) 
        : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'rol': rol,
      'preferencias': preferencias,
      'alergias': alergias,
    };
  }

  User copyWith({
    int? id,
    String? nombre,
    String? email,
    String? telefono,
    String? rol,
    Map<String, dynamic>? preferencias,
    List<String>? alergias,
  }) {
    return User(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      rol: rol ?? this.rol,
      preferencias: preferencias ?? this.preferencias,
      alergias: alergias ?? this.alergias,
    );
  }
}
```

### Lista de Modelos Necesarios

Todos los modelos seguirán el patrón anterior:

- `User` - Usuario del sistema
- `Plato` - Plato del menú
- `Categoria` - Categoría de platos
- `Ingrediente` - Ingrediente
- `Promocion` - Promoción/descuento
- `PlatoDelDia` - Plato del menú del día
- `Reserva` - Reserva de mesa o takeaway
- `Pedido` - Pedido
- `PedidoDetalle` - Detalle de items del pedido
- `StockIngrediente` - Stock de ingredientes
- `Mesa` - Mesa del restaurante

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Authentication Properties

**Property 1: Registration creates both auth and database records**
*For any* valid email and password combination, when a user registers, both Supabase Auth and the usuarios table should contain matching records with rol CLIENTE.
**Validates: Requirements 1.1**

**Property 2: Login loads complete user profile**
*For any* valid credentials, successful authentication should return a User object with all profile fields populated from the usuarios table.
**Validates: Requirements 1.2**

**Property 3: Profile updates persist all fields**
*For any* User object with modified fields (nombre, telefono, preferencias, alergias), calling updateProfile should result in all changes being saved to the usuarios table.
**Validates: Requirements 1.4**

**Property 4: Logout clears all session data**
*For any* authenticated user, calling logout should invalidate the Supabase session and clear all locally stored sensitive data.
**Validates: Requirements 1.5**

### Home and Menu Properties

**Property 5: Active promotions filter correctly**
*For any* current date, getActivePromotions should return only promotions where es_activo is TRUE and the current date is between fecha_inicio and fecha_fin.
**Validates: Requirements 2.1**

**Property 6: Today's menu matches current date**
*For any* date, getTodayMenu should return only platos from menus_dia where fecha equals the queried date.
**Validates: Requirements 2.2**

### Catalog Properties

**Property 7: Catalog shows only active platos**
*For any* catalog query, all returned platos should have es_activo set to TRUE.
**Validates: Requirements 3.1**

**Property 8: Category filter is exclusive**
*For any* selected category, getPlatosByCategory should return only platos where categoria_id matches the selected category.
**Validates: Requirements 3.2**

**Property 9: Promotion filter shows only promoted items**
*For any* promotion filter query, all returned platos should exist in promocion_plato linked to active promotions.
**Validates: Requirements 3.3**

**Property 10: Plato detail contains all required fields**
*For any* plato, getPlatoDetail should return an object containing nombre, foto, precio_base, descripcion, ingredientes, and promotion status.
**Validates: Requirements 3.4**

**Property 11: Discount calculation is accurate**
*For any* plato with an active promotion, the calculated discounted price should equal precio_base minus (valor_descuento if tipo_descuento is FIJO, or precio_base * valor_descuento / 100 if tipo_descuento is PORCENTAJE).
**Validates: Requirements 3.5**

### Reservation Properties

**Property 12: Reservation creation stores all data**
*For any* valid reservation data, createReservation should insert a record in reservas with tipo MESA, estado PENDIENTE, and all provided fields.
**Validates: Requirements 4.2**

**Property 13: Confirmation codes are unique**
*For any* two different reservations, their codigoConfirmacion values should be distinct.
**Validates: Requirements 4.3**

**Property 14: Future reservations filter by date**
*For any* user and current datetime, getFutureReservations should return only reservas where fecha_hora is greater than the current datetime.
**Validates: Requirements 4.4**

**Property 15: Cancellation updates status**
*For any* reservation, calling cancelReservation should update the estado field to CANCELADA in the reservas table.
**Validates: Requirements 4.5**

### Order and Cart Properties

**Property 16: Cart maintains item quantities**
*For any* sequence of addToCart operations, the cart should contain all added platos with their accumulated quantities.
**Validates: Requirements 5.1**

**Property 17: Cart total calculation is correct**
*For any* cart state, the calculated total_bruto should equal the sum of (precio_unitario * cantidad) for all items, and total_neto should equal total_bruto minus applicable promotion discounts.
**Validates: Requirements 5.2**

**Property 18: Order creation persists all details**
*For any* confirmed takeaway order, createOrder should insert records in both pedidos and pedido_detalle tables with all cart items.
**Validates: Requirements 5.3**

**Property 19: Takeaway orders create reservations**
*For any* confirmed Pedido_Takeaway, a corresponding reserva record with tipo TAKEAWAY should exist.
**Validates: Requirements 5.4**

**Property 20: Order history is chronologically sorted**
*For any* user, getUserOrders should return pedidos ordered by creado_en in descending order.
**Validates: Requirements 6.1**

**Property 21: Repeat order loads all items**
*For any* previous order, calling repeatOrder should populate the cart with all items from pedido_detalle with their original quantities.
**Validates: Requirements 6.2**

**Property 22: Repeated orders use current prices**
*For any* repeated order, the prices used should be the current precio_base from the platos table, not the historical precioUnitario from pedido_detalle.
**Validates: Requirements 6.5**

### History Properties

**Property 23: Reservations are grouped by time**
*For any* user's reservations, they should be separated into two groups: those with fecha_hora in the future ("Próximas") and those in the past ("Pasadas").
**Validates: Requirements 7.2**

**Property 24: Order list shows required fields**
*For any* order in the history list, the display should include tipo, estado, total_neto, and creado_en.
**Validates: Requirements 7.3**

### Notification Properties

**Property 25: Reservation reminders trigger at correct time**
*For any* reservation, a notification should be scheduled for exactly 2 hours before fecha_hora.
**Validates: Requirements 8.1**

**Property 26: Order ready triggers notification**
*For any* Pedido_Takeaway, when estado changes to LISTO, a notification should be sent to the cliente.
**Validates: Requirements 8.2**

**Property 27: Promotion notifications broadcast to all**
*For any* newly activated promotion, all users with rol CLIENTE should receive a notification.
**Validates: Requirements 8.3**

**Property 28: Notification preferences are respected**
*For any* user who has disabled notifications, no push notifications should be sent regardless of events.
**Validates: Requirements 8.5**

### Admin Properties

**Property 29: Plato creation inserts complete record**
*For any* valid plato data, createPlato should insert a record in platos with all provided fields and es_activo TRUE.
**Validates: Requirements 9.1**

**Property 30: Plato deactivation hides from catalog**
*For any* plato, calling deactivatePlato should set es_activo to FALSE, causing it to be excluded from catalog queries.
**Validates: Requirements 9.3**

**Property 31: Plato deletion validates no active orders**
*For any* plato, deletePlato should fail if the plato exists in pedido_detalle for any pedido with estado not ENTREGADO or CANCELADO.
**Validates: Requirements 9.4**

**Property 32: Promotion creation stores all data**
*For any* valid promotion data, createPromotion should insert a record in promociones with all fields and es_activo TRUE.
**Validates: Requirements 10.1**

**Property 33: Promotion expiration is automatic**
*For any* promotion where current date is greater than fecha_fin, es_activo should be FALSE.
**Validates: Requirements 10.5**

### Stock Properties

**Property 34: Stock adjustments update quantity**
*For any* stock adjustment, the cantidad_actual in stock_ingrediente should change by the adjustment amount.
**Validates: Requirements 11.2**

**Property 35: Low stock triggers alerts**
*For any* ingrediente where cantidad_actual <= stock_minimo, an alert should be displayed to Admin users.
**Validates: Requirements 11.3**

**Property 36: Stock entry increases quantity**
*For any* stock entry operation, cantidad_actual should increase by the entry amount.
**Validates: Requirements 11.4**

**Property 37: Stock exit decreases quantity**
*For any* stock exit operation, cantidad_actual should decrease by the exit amount.
**Validates: Requirements 11.5**

### Kitchen Properties

**Property 38: Kitchen panel filters active orders**
*For any* kitchen panel query, only pedidos with estado PENDIENTE or EN_PREPARACION should be returned.
**Validates: Requirements 12.1**

**Property 39: Status filter is exclusive**
*For any* selected estado, getPedidosByStatus should return only pedidos matching that exact estado.
**Validates: Requirements 12.3**

**Property 40: Status update records responsible user**
*For any* pedido status change to EN_PREPARACION, the cocina_responsable field should be set to the current user's id.
**Validates: Requirements 12.4**

**Property 41: Ready status triggers notification**
*For any* Pedido_Takeaway, when estado changes to LISTO, a notification should be sent to the cliente_id.
**Validates: Requirements 12.5**

### Staff Properties

**Property 42: Today's reservations filter by date and type**
*For any* query for today's reservations, only reservas where fecha_hora is today and tipo is MESA should be returned.
**Validates: Requirements 13.1**

**Property 43: Client arrival updates status**
*For any* reserva, marking "cliente llegó" should update estado to CONFIRMADA.
**Validates: Requirements 13.3**

**Property 44: No-show updates status**
*For any* reserva, marking "no se presentó" should update estado to CANCELADA.
**Validates: Requirements 13.4**

**Property 45: Marking plato unavailable hides it**
*For any* plato marked as agotado, es_activo should be FALSE and the plato should not appear in public catalog queries.
**Validates: Requirements 14.1, 14.3**

### Reports Properties

**Property 46: Sales aggregation is accurate**
*For any* date range, total sales should equal the sum of total_neto from all pedidos where creado_en is within the range.
**Validates: Requirements 15.1**

**Property 47: Sales by plato aggregates correctly**
*For any* date range, sales by plato should sum cantidad from pedido_detalle for pedidos within the range, grouped by plato_id.
**Validates: Requirements 15.2**

**Property 48: Margin calculation is correct**
*For any* plato in a report, margin should equal (precio_unitario - costo_unitario) * cantidad.
**Validates: Requirements 15.4**

**Property 49: Top sellers are sorted descending**
*For any* top selling platos report, platos should be ordered by total cantidad sold in descending order.
**Validates: Requirements 15.5**

**Property 50: Least sellers are sorted ascending**
*For any* least selling platos report, platos should be ordered by total cantidad sold in ascending order.
**Validates: Requirements 16.1**

**Property 51: Date range filter is inclusive**
*For any* report with date range, only pedidos where creado_en >= inicio AND creado_en <= fin should be included.
**Validates: Requirements 16.3**

## Error Handling

### Estrategia Simplificada

Los repositorios lanzan excepciones que son capturadas por los providers de Riverpod:

```dart
class AppException implements Exception {
  final String message;
  final String? code;
  
  AppException(this.message, {this.code});
}

class NetworkException extends AppException {
  NetworkException(String message) : super(message, code: 'network_error');
}

class AuthException extends AppException {
  AuthException(String message) : super(message, code: 'auth_error');
}

class ValidationException extends AppException {
  ValidationException(String message) : super(message, code: 'validation_error');
}
```

### Manejo en UI

Los providers de Riverpod manejan automáticamente los estados de error:

```dart
// En el widget
ref.watch(platosProvider).when(
  data: (platos) => PlatosList(platos),
  loading: () => LoadingIndicator(),
  error: (error, stack) => ErrorWidget(error.toString()),
);
```

### Offline Support

- **Caché**: Hive para datos del catálogo, promociones y menú del día
- **Sincronización**: Cola de operaciones pendientes que se ejecutan cuando vuelve la conexión
- **Indicadores**: Banner visual cuando la app está offline

## Testing Strategy

### Unit Testing

La aplicación utilizará `flutter_test` para unit tests que verificarán:

- Lógica de negocio en Use Cases
- Transformaciones de datos en DTOs
- Cálculos (descuentos, totales, márgenes)
- Validaciones de entrada
- Manejo de errores

Ejemplos de unit tests:
- Verificar que el cálculo de descuento PORCENTAJE es correcto con valores específicos
- Verificar que la validación de email rechaza formatos inválidos
- Verificar que el código de confirmación tiene el formato esperado

### Property-Based Testing

La aplicación utilizará el paquete `faker` de Dart para generar datos aleatorios y `test` para implementar property-based tests. Cada correctness property del diseño será implementada como un property-based test.

**Configuración**:
- Cada property test ejecutará un mínimo de 100 iteraciones con datos aleatorios
- Los tests usarán `faker` para generar emails, nombres, fechas, números, etc.
- Cada test estará etiquetado con: `// Feature: restaurant-mobile-app, Property X: [descripción]`

**Estrategia de Generadores**:
- Generador de usuarios con roles aleatorios
- Generador de platos con precios y categorías válidas
- Generador de pedidos con múltiples items
- Generador de fechas futuras para reservas
- Generador de promociones con diferentes tipos de descuento

**Ejemplos de Property Tests**:
- Property 11 (Discount calculation): Generar 100 platos con promociones aleatorias y verificar que el cálculo de descuento es correcto
- Property 17 (Cart total): Generar 100 carritos con diferentes combinaciones de platos y verificar que los totales son correctos
- Property 22 (Current prices): Generar pedidos históricos, cambiar precios, repetir pedidos y verificar que se usan precios actuales

### Integration Testing

- Tests de integración con Supabase usando base de datos de prueba
- Tests de flujos completos (registro → login → crear pedido)
- Tests de sincronización offline → online

### Widget Testing

- Tests de widgets individuales
- Tests de navegación entre pantallas
- Tests de interacción del usuario (tap, scroll, input)

### Cobertura de Tests

- Objetivo: 80% de cobertura de código
- 100% de cobertura de Use Cases
- 100% de correctness properties implementadas como property tests
