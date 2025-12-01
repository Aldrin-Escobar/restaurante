# Implementation Plan

- [x] 1. Setup project structure and dependencies
  - Initialize Flutter project with Riverpod + Repository Pattern structure
  - Add dependencies: supabase_flutter, flutter_riverpod, go_router, hive, shared_preferences, firebase_messaging, faker
  - Configure Supabase client with environment variables from assets/env/.env
  - Setup routing with go_router for role-based navigation
  - Create folder structure: core/, models/, repositories/, screens/, widgets/
  - Create base Bottom Sheet components (BaseBottomSheet, FormBottomSheet, ConfirmationBottomSheet)
  - **IMPORTANTE**: Todas las interacciones modales deben usar Bottom Sheets, NO diálogos modales
  - _Requirements: All_

- [x] 2. Implement core infrastructure
  - [x] 2.1 Create error handling framework
    - Define AppException base class and specific error types (NetworkException, AuthException, ValidationException)
    - Create error message mapper for user-friendly messages in Spanish
    - _Requirements: All_

  - [x] 2.2 Setup Supabase service
    - Create SupabaseService class with connection management
    - Implement query helpers and error handling
    - Setup realtime subscriptions infrastructure
    - Create supabaseServiceProvider with Riverpod
    - _Requirements: All_

  - [x] 2.3 Configure local storage and services
    - Setup Hive for offline caching (platos, promociones, menu del día)
    - Configure shared_preferences for user settings
    - Create StorageService for managing local data
    - _Requirements: All_

- [x] 3. Implement data models
  - [x] 3.1 Create core models
    - Create User model with fromJson, toJson, copyWith
    - Create Plato model with fromJson, toJson, copyWith
    - Create Categoria model with fromJson, toJson, copyWith
    - Create Ingrediente model with fromJson, toJson, copyWith
    - _Requirements: All_

  - [x] 3.2 Create transaction models
    - Create Promocion model with fromJson, toJson, copyWith
    - Create PlatoDelDia model with fromJson, toJson, copyWith
    - Create Reserva model with fromJson, toJson, copyWith
    - Create Pedido model with fromJson, toJson, copyWith
    - Create PedidoDetalle model with fromJson, toJson, copyWith
    - Create StockIngrediente model with fromJson, toJson, copyWith
    - _Requirements: All_

- [ ] 4. Implement Authentication Module
  - [x] 4.1 Create AuthRepository
    - Implement register method with Supabase Auth + usuarios table sync
    - Implement login method with profile loading
    - Implement recoverPassword method
    - Implement updateProfile method
    - Implement logout method with local data cleanup
    - Create authStateChanges stream
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

  - [x] 4.2 Create auth providers
    - Create authRepositoryProvider
    - Create authStateProvider (StreamProvider)
    - Create currentUserProvider (StateProvider)
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

  - [ ]* 4.3 Write property test for auth
    - **Property 1: Registration creates both auth and database records**
    - **Validates: Requirements 1.1**

  - [ ]* 4.4 Write property test for auth
    - **Property 2: Login loads complete user profile**
    - **Validates: Requirements 1.2**

  - [ ]* 4.5 Write property test for auth
    - **Property 3: Profile updates persist all fields**
    - **Validates: Requirements 1.4**

  - [ ]* 4.6 Write property test for auth
    - **Property 4: Logout clears all session data**
    - **Validates: Requirements 1.5**

  - [x] 4.7 Create auth screens following design mockups
    - Build login screen with email/password inputs (match assets/design/ mockups)
    - Build registration screen with profile fields (match mockups)
    - Build password recovery screen (match mockups)
    - Build profile edit screen (match mockups)
    - Use Bottom Sheets for password recovery and profile editing
    - Handle loading states and error messages
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

- [x] 5. Implement Home Module
  - [x] 5.1 Create HomeRepository
    - Implement getActivePromotions with date and active filters
    - Implement getTodayMenu for current date
    - Implement getLastOrder for user
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

  - [x] 5.2 Create home providers
    - Create homeRepositoryProvider
    - Create activePromotionsProvider (FutureProvider)
    - Create todayMenuProvider (FutureProvider)
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

  - [ ]* 5.3 Write property test for home
    - **Property 5: Active promotions filter correctly**
    - **Validates: Requirements 2.1**

  - [ ]* 5.4 Write property test for home
    - **Property 6: Today's menu matches current date**
    - **Validates: Requirements 2.2**

  - [x] 5.5 Create home screen following design mockups
    - Build home screen with banner carousel for promotions (match assets/design/ mockups)
    - Display today's menu items with photos and prices (match mockup layout)
    - Add shortcut buttons for "Reservar mesa", "Pedir para llevar", "Repetir último pedido" (match mockup styling)
    - Handle empty states when no menu items exist
    - Match exact UI design from mockups
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [ ] 6. Implement Catalog Module
  - [x] 6.1 Create CatalogRepository
    - Implement getAllPlatos (only es_activo = true)
    - Implement getPlatosByCategory with category filter
    - Implement getPlatosInPromotion with active promotion filter
    - Implement getPlatoDetail with full information
    - Implement getCategories
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

  - [x] 6.2 Create catalog providers
    - Create catalogRepositoryProvider
    - Create categoriesProvider (FutureProvider)
    - Create platosProvider with family for filters (FutureProvider.family)
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

  - [ ]* 6.3 Write property test for catalog
    - **Property 7: Catalog shows only active platos**
    - **Validates: Requirements 3.1**

  - [ ]* 6.4 Write property test for catalog
    - **Property 8: Category filter is exclusive**
    - **Validates: Requirements 3.2**

  - [ ]* 6.5 Write property test for catalog
    - **Property 9: Promotion filter shows only promoted items**
    - **Validates: Requirements 3.3**

  - [ ]* 6.6 Write property test for catalog
    - **Property 10: Plato detail contains all required fields**
    - **Validates: Requirements 3.4**

  - [ ]* 6.7 Write property test for catalog
    - **Property 11: Discount calculation is accurate**
    - **Validates: Requirements 3.5**

  - [x] 6.8 Create catalog screens following design mockups
    - Build catalog list screen with grid/list view toggle (match assets/design/ mockups)
    - Add category filter chips (match mockup styling)
    - Add promotion filter toggle (match mockup styling)
    - Build plato detail as Bottom Sheet with all information (match mockup layout)
    - Use Bottom Sheet for filters (categorías, promociones)
    - Display discounted price when promotion is active
    - Match exact UI design from mockups
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [ ] 7. Implement Reservations Module
  - [x] 7.1 Create ReservationRepository
    - Implement createReservation with confirmation code generation
    - Implement getUserReservations
    - Implement getFutureReservations with date filter
    - Implement cancelReservation
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

  - [x] 7.2 Create reservation providers
    - Create reservationRepositoryProvider
    - Create userReservationsProvider (FutureProvider.family)
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

  - [ ]* 7.3 Write property test for reservations
    - **Property 12: Reservation creation stores all data**
    - **Validates: Requirements 4.2**

  - [ ]* 7.4 Write property test for reservations
    - **Property 13: Confirmation codes are unique**
    - **Validates: Requirements 4.3**

  - [ ]* 7.5 Write property test for reservations
    - **Property 14: Future reservations filter by date**
    - **Validates: Requirements 4.4**

  - [ ]* 7.6 Write property test for reservations
    - **Property 15: Cancellation updates status**
    - **Validates: Requirements 4.5**

  - [x] 7.7 Create reservation screens following design mockups
    - Build reservation form as Bottom Sheet with date/time picker, number of people, notes (match mockups)
    - Display confirmation as Bottom Sheet with QR code (match mockups)
    - Build reservations list screen with future/past tabs (match mockups)
    - Use Bottom Sheet for cancel reservation confirmation
    - Match exact UI design from mockups
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [ ] 8. Implement Orders Module (Cart and Takeaway)
  - [x] 8.1 Create cart state management
    - Create CartNotifier extending StateNotifier<List<CarritoItem>>
    - Implement addItem, removeItem, updateQuantity, clear methods
    - Implement totalBruto, descuentoTotal, totalNeto getters
    - Persist cart to local storage
    - _Requirements: 5.1, 5.2_

  - [x] 8.2 Create OrderRepository
    - Implement createOrder with transaction (pedidos + pedido_detalle + reserva for takeaway)
    - Implement getUserOrders with chronological sorting
    - Implement getOrderDetail
    - Implement getOrderItems
    - Implement updateOrderStatus
    - _Requirements: 5.3, 5.4, 5.5, 6.1, 6.4_

  - [x] 8.3 Create order providers
    - Create cartProvider (StateNotifierProvider)
    - Create orderRepositoryProvider
    - Create userOrdersProvider (FutureProvider.family)
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 6.1_

  - [ ]* 8.4 Write property test for cart
    - **Property 16: Cart maintains item quantities**
    - **Validates: Requirements 5.1**

  - [ ]* 8.5 Write property test for cart
    - **Property 17: Cart total calculation is correct**
    - **Validates: Requirements 5.2**

  - [ ]* 8.6 Write property test for orders
    - **Property 18: Order creation persists all details**
    - **Validates: Requirements 5.3**

  - [ ]* 8.7 Write property test for orders
    - **Property 19: Takeaway orders create reservations**
    - **Validates: Requirements 5.4**

  - [ ]* 8.8 Write property test for orders
    - **Property 20: Order history is chronologically sorted**
    - **Validates: Requirements 6.1**

  - [ ]* 8.9 Write property test for orders
    - **Property 21: Repeat order loads all items**
    - **Validates: Requirements 6.2**

  - [ ]* 8.10 Write property test for orders
    - **Property 22: Repeated orders use current prices**
    - **Validates: Requirements 6.5**

  - [x] 8.11 Create order screens following design mockups
    - Build cart screen with item list, quantities, and totals (match mockups)
    - Use Bottom Sheet for pickup time selector for takeaway (match mockups)
    - Use Bottom Sheet for order confirmation (match mockups)
    - Build order status tracking screen (match mockups)
    - Build order history screen with detail view (match mockups)
    - Use Bottom Sheet for order details
    - Add "Repeat order" button in history with Bottom Sheet confirmation
    - Match exact UI design from mockups
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 6.1, 6.2, 6.3, 6.4, 6.5_

- [x] 9. Implement History Module
  - [x] 9.1 Create history screen following design mockups
    - Build combined history screen with reservations and orders tabs (match mockups)
    - Group reservations into "Próximas" and "Pasadas"
    - Display order list with tipo, estado, total_neto, creado_en
    - Create detail views for reservations and orders
    - Match exact UI design from mockups
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5_

  - [ ]* 9.2 Write property test for history
    - **Property 23: Reservations are grouped by time**
    - **Validates: Requirements 7.2**

  - [ ]* 9.3 Write property test for history
    - **Property 24: Order list shows required fields**
    - **Validates: Requirements 7.3**

- [ ] 10. Implement Notifications Module
  - [ ] 10.1 Setup Firebase Cloud Messaging
    - Configure FCM for iOS and Android
    - Request notification permissions
    - Handle token registration and updates
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

  - [ ] 10.2 Create NotificationService
    - Implement initialize method
    - Implement sendNotification method
    - Implement scheduleNotification for reservation reminders
    - Handle notification taps and deep linking
    - Store notification preferences in user profile
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

  - [ ] 10.3 Create notification provider
    - Create notificationServiceProvider
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

  - [ ]* 10.4 Write property test for notifications
    - **Property 25: Reservation reminders trigger at correct time**
    - **Validates: Requirements 8.1**

  - [ ]* 10.5 Write property test for notifications
    - **Property 26: Order ready triggers notification**
    - **Validates: Requirements 8.2**

  - [ ]* 10.6 Write property test for notifications
    - **Property 27: Promotion notifications broadcast to all**
    - **Validates: Requirements 8.3**

  - [ ]* 10.7 Write property test for notifications
    - **Property 28: Notification preferences are respected**
    - **Validates: Requirements 8.5**

  - [ ] 10.8 Create notification settings UI
    - Build settings screen with notification toggles (match mockups if available)
    - Allow users to enable/disable specific notification types
    - _Requirements: 8.5_

- [ ] 11. Checkpoint - Ensure all client-facing features are working
  - Ensure all tests pass, ask the user if questions arise.

- [x] 12. Implement Admin Module (Platos Management)
  - [x] 12.1 Create AdminRepository (platos section)
    - Implement createPlato
    - Implement updatePlato
    - Implement deactivatePlato
    - Implement deletePlato with validation against active orders
    - Implement updatePlatoIngredients
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

  - [x] 12.2 Create admin providers for platos
    - Create adminRepositoryProvider
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

  - [ ]* 12.3 Write property test for admin platos
    - **Property 29: Plato creation inserts complete record**
    - **Validates: Requirements 9.1**

  - [ ]* 12.4 Write property test for admin platos
    - **Property 30: Plato deactivation hides from catalog**
    - **Validates: Requirements 9.3**

  - [ ]* 12.5 Write property test for admin platos
    - **Property 31: Plato deletion validates no active orders**
    - **Validates: Requirements 9.4**

  - [x] 12.6 Create admin platos screens following design mockups
    - Build platos management screen with CRUD operations (match mockups if available)
    - Use Bottom Sheet for plato form with all fields (nombre, descripcion, precio, categoria, foto upload)
    - Use Bottom Sheet for ingredients management interface
    - Use Bottom Sheet for delete confirmation
    - Add photo upload with Supabase Storage
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

- [x] 13. Implement Admin Module (Promotions and Daily Menu)
  - [x] 13.1 Extend AdminRepository (promotions section)
    - Implement createPromotion
    - Implement assignPlatosToPromotion
    - Implement configureDailyMenu
    - Implement getMenuCalendar
    - Implement automatic promotion expiration check
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_

  - [ ]* 13.2 Write property test for admin promotions
    - **Property 32: Promotion creation stores all data**
    - **Validates: Requirements 10.1**

  - [ ]* 13.3 Write property test for admin promotions
    - **Property 33: Promotion expiration is automatic**
    - **Validates: Requirements 10.5**

  - [x] 13.4 Create admin promotions screens following design mockups
    - Build promotions management screen with list and form (match mockups if available)
    - Use Bottom Sheet for promotion form with tipo_descuento selector and date pickers
    - Use Bottom Sheet for plato assignment interface for promotions
    - Use Bottom Sheet for daily menu configuration with calendar view
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_

- [ ] 14. Implement Admin Module (Stock Management)
  - [x] 14.1 Extend AdminRepository (stock section)
    - Implement getStock
    - Implement adjustStock with audit trail
    - Implement low stock alert logic
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5_

  - [x] 14.2 Create stock provider
    - Create stockProvider (FutureProvider)
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5_

  - [ ]* 14.3 Write property test for admin stock
    - **Property 34: Stock adjustments update quantity**
    - **Validates: Requirements 11.2**

  - [ ]* 14.4 Write property test for admin stock
    - **Property 35: Low stock triggers alerts**
    - **Validates: Requirements 11.3**

  - [ ]* 14.5 Write property test for admin stock
    - **Property 36: Stock entry increases quantity**
    - **Validates: Requirements 11.4**

  - [ ]* 14.6 Write property test for admin stock
    - **Property 37: Stock exit decreases quantity**
    - **Validates: Requirements 11.5**

  - [x] 14.7 Create admin stock screens following design mockups
    - Build stock list screen with cantidad_actual and stock_minimo (match mockups if available)
    - Highlight low stock items with visual alerts
    - Use Bottom Sheet for stock adjustment form (entry/exit)
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5_

- [-] 15. Implement Kitchen Module
  - [x] 15.1 Create KitchenRepository
    - Implement getActivePedidos with status filters
    - Implement getPedidosByStatus
    - Implement updatePedidoStatus with cocina_responsable tracking
    - Implement getTodayReservations with tipo MESA filter
    - Implement updateReservationStatus
    - Setup realtime subscriptions for live order updates
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 13.1, 13.2, 13.3, 13.4, 13.5_

  - [x] 15.2 Create kitchen providers
    - Create kitchenRepositoryProvider
    - Create activePedidosProvider (StreamProvider for realtime)
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 13.1, 13.2, 13.3, 13.4, 13.5_

  - [ ]* 15.3 Write property test for kitchen
    - **Property 38: Kitchen panel filters active orders**
    - **Validates: Requirements 12.1**

  - [ ]* 15.4 Write property test for kitchen
    - **Property 39: Status filter is exclusive**
    - **Validates: Requirements 12.3**

  - [ ]* 15.5 Write property test for kitchen
    - **Property 40: Status update records responsible user**
    - **Validates: Requirements 12.4**

  - [ ]* 15.6 Write property test for kitchen
    - **Property 41: Ready status triggers notification**
    - **Validates: Requirements 12.5**

  - [ ]* 15.7 Write property test for kitchen
    - **Property 42: Today's reservations filter by date and type**
    - **Validates: Requirements 13.1**

  - [ ]* 15.8 Write property test for kitchen
    - **Property 43: Client arrival updates status**
    - **Validates: Requirements 13.3**

  - [ ]* 15.9 Write property test for kitchen
    - **Property 44: No-show updates status**
    - **Validates: Requirements 13.4**

  - [x] 15.10 Create kitchen screens following design mockups
    - Build kitchen panel with order queue (card-based layout, match mockups if available)
    - Use Bottom Sheet for order details with platos, quantities, and notes
    - Add status filter chips (PENDIENTE, EN_PREPARACION, LISTO)
    - Use Bottom Sheet for status update actions
    - Build today's reservations view
    - Use Bottom Sheet for "Cliente llegó" and "No se presentó" confirmations
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 13.1, 13.2, 13.3, 13.4, 13.5_

- [ ] 16. Implement Employee Module (Quick Stock Management)
  - [x] 16.1 Create EmployeeRepository
    - Implement markPlatoUnavailable (set es_activo = false)
    - Implement markIngredientUnavailable (set cantidad_actual = 0)
    - Implement restorePlatoAvailability (set es_activo = true)
    - Trigger alerts to kitchen and admin roles
    - _Requirements: 14.1, 14.2, 14.3, 14.4, 14.5_

  - [x] 16.2 Create employee provider
    - Create employeeRepositoryProvider
    - _Requirements: 14.1, 14.2, 14.3, 14.4, 14.5_

  - [ ]* 16.3 Write property test for employee
    - **Property 45: Marking plato unavailable hides it**
    - **Validates: Requirements 14.1, 14.3**

  - [x] 16.4 Create employee screens following design mockups
    - Build quick stock management screen with platos and ingredientes lists (match mockups if available)
    - Add toggle switches for availability
    - Show visual indicators for unavailable items
    - _Requirements: 14.1, 14.2, 14.3, 14.4, 14.5_

- [ ] 17. Implement Reports Module
  - [x] 17.1 Create ReportsRepository
    - Implement getSalesReport with aggregation queries
    - Implement getSalesByPlato with grouping
    - Implement getSalesByPromotion
    - Implement getMarginByPlato with profit calculations
    - Implement date range filtering
    - Implement CSV/PDF export functionality
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 16.1, 16.2, 16.3, 16.4, 16.5_

  - [x] 17.2 Create reports providers
    - Create reportsRepositoryProvider
    - Create salesReportProvider (FutureProvider.family)
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 16.1, 16.2, 16.3, 16.4, 16.5_

  - [ ]* 17.3 Write property test for reports
    - **Property 46: Sales aggregation is accurate**
    - **Validates: Requirements 15.1**

  - [ ]* 17.4 Write property test for reports
    - **Property 47: Sales by plato aggregates correctly**
    - **Validates: Requirements 15.2**

  - [ ]* 17.5 Write property test for reports
    - **Property 48: Margin calculation is correct**
    - **Validates: Requirements 15.4**

  - [ ]* 17.6 Write property test for reports
    - **Property 49: Top sellers are sorted descending**
    - **Validates: Requirements 15.5**

  - [ ]* 17.7 Write property test for reports
    - **Property 50: Least sellers are sorted ascending**
    - **Validates: Requirements 16.1**

  - [ ]* 17.8 Write property test for reports
    - **Property 51: Date range filter is inclusive**
    - **Validates: Requirements 16.3**

  - [x] 17.9 Create reports screens following design mockups
    - Build dashboard screen with sales charts (day/week/month, match mockups if available)
    - Build sales by plato report with bar chart
    - Build sales by promotion report
    - Build margin by plato report
    - Build top/least selling platos reports
    - Use Bottom Sheet for date range picker for all reports
    - Use Bottom Sheet for export options (CSV/PDF)
    - Use fl_chart package for visualizations
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 16.1, 16.2, 16.3, 16.4, 16.5_

- [x] 18. Implement Role-Based Navigation and Access Control
  - [x] 18.1 Setup role-based routing
    - Configure go_router with role-based guards
    - Define routes for each role (CLIENTE, ADMIN, COCINA, EMPLEADO, GERENTE)
    - Implement redirect logic based on user role
    - _Requirements: All_

  - [x] 18.2 Create role-specific home screens
    - Build Cliente home (existing home screen)
    - Build Admin home with management options
    - Build Cocina home (kitchen panel)
    - Build Empleado home (reservations + quick stock)
    - Build Gerente home (reports dashboard)
    - Match design mockups from assets/design/
    - _Requirements: All_

- [x] 19. Implement Offline Support and Sync
  - [x] 19.1 Setup offline caching
    - Cache catalog data with Hive
    - Cache promotions and daily menu
    - Implement cache expiration strategy
    - _Requirements: All_

  - [x] 19.2 Implement operation queue
    - Create queue for pending operations (orders, reservations)
    - Implement sync logic when connection is restored
    - Show sync status in UI
    - _Requirements: All_

  - [x] 19.3 Add offline indicators
    - Show offline banner when no connection
    - Disable features that require connectivity
    - Show cached data with timestamp
    - _Requirements: All_

- [x] 20. Polish UI/UX and Accessibility
  - [x] 20.1 Implement consistent theming following design mockups
    - Extract color scheme and typography from design mockups in assets/design/
    - Create reusable widget components matching the mockup designs
    - Implement consistent spacing, borders, and shadows as shown in mockups
    - Ensure all screens follow the exact layout and visual style from the PNG designs
    - _Requirements: All_

  - [x] 20.2 Add loading and empty states
    - Create loading skeletons for all screens
    - Design empty state illustrations and messages
    - Add pull-to-refresh where appropriate
    - _Requirements: All_

  - [x] 20.3 Implement accessibility features
    - Add semantic labels for screen readers
    - Ensure proper contrast ratios
    - Support text scaling
    - Test with TalkBack/VoiceOver
    - _Requirements: All_

- [ ] 21. Final Checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.
