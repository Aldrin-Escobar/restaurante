# Requirements Document

## Introduction

Esta especificación define una aplicación móvil completa para un restaurante peruano que permite a los clientes realizar reservas, pedidos para llevar, ver el menú del día y promociones, mientras que el personal del restaurante puede gestionar platos, stock, pedidos y obtener reportes de ventas. La aplicación utilizará Flutter para el frontend móvil y Supabase para autenticación y base de datos PostgreSQL.

## Glossary

- **Sistema**: La aplicación móvil del restaurante
- **Cliente**: Usuario final que utiliza la app para reservar, pedir comida y ver el menú
- **Admin**: Usuario con rol administrativo que gestiona platos, promociones y menús del día
- **Personal_Cocina**: Usuario que trabaja en cocina y gestiona el estado de los pedidos
- **Empleado**: Usuario mesero que atiende mesas y gestiona reservas presenciales
- **Gerente**: Usuario con acceso a reportes, dashboards y análisis de ventas
- **Reserva**: Solicitud de mesa para una fecha y hora específica
- **Pedido_Takeaway**: Pedido para llevar que el cliente recoge en el restaurante
- **Plato_Del_Dia**: Plato especial ofrecido en el menú del día
- **Promocion**: Descuento aplicable a uno o más platos por tiempo limitado
- **Supabase_Auth**: Sistema de autenticación de Supabase
- **Carrito**: Colección temporal de platos seleccionados antes de confirmar un pedido

## Requirements

### Requirement 1: Autenticación y Perfil de Usuario

**User Story:** Como usuario, quiero registrarme y acceder a la aplicación de forma segura, para que pueda gestionar mi perfil y acceder a las funcionalidades según mi rol.

#### Acceptance Criteria

1. WHEN un usuario se registra con email y contraseña THEN THE Sistema SHALL crear una cuenta en Supabase_Auth y una entrada correspondiente en la tabla usuarios con rol CLIENTE
2. WHEN un usuario inicia sesión con credenciales válidas THEN THE Sistema SHALL autenticar al usuario mediante Supabase_Auth y cargar su perfil desde la tabla usuarios
3. WHEN un usuario solicita recuperar contraseña THEN THE Sistema SHALL enviar un enlace de recuperación mediante Supabase_Auth al email registrado
4. WHEN un Cliente actualiza su perfil THEN THE Sistema SHALL guardar nombre, teléfono, preferencias y alergias en la tabla usuarios
5. WHEN un usuario cierra sesión THEN THE Sistema SHALL invalidar la sesión de Supabase_Auth y limpiar datos locales sensibles

### Requirement 2: Home y Visualización de Platos del Día

**User Story:** Como Cliente, quiero ver los platos del día y promociones activas en la pantalla principal, para que pueda conocer las ofertas especiales del restaurante.

#### Acceptance Criteria

1. WHEN un Cliente accede al Home THEN THE Sistema SHALL mostrar un banner con las promociones activas de la tabla promociones donde es_activo es TRUE y la fecha actual está entre fecha_inicio y fecha_fin
2. WHEN un Cliente visualiza el Home THEN THE Sistema SHALL listar los platos del día desde la tabla menus_dia donde la fecha coincide con la fecha actual, mostrando foto, nombre y precio
3. WHEN un Cliente accede al Home THEN THE Sistema SHALL mostrar atajos para "Reservar mesa", "Pedir para llevar" y "Repetir último pedido"
4. WHEN un Cliente selecciona un plato del día THEN THE Sistema SHALL navegar a la pantalla de detalle del plato correspondiente
5. WHEN no existen platos del día para la fecha actual THEN THE Sistema SHALL mostrar un mensaje informativo y sugerir ver el catálogo completo

### Requirement 3: Catálogo y Detalle de Platos

**User Story:** Como Cliente, quiero explorar el catálogo completo de platos con filtros y ver información detallada de cada plato, para que pueda tomar decisiones informadas sobre qué ordenar.

#### Acceptance Criteria

1. WHEN un Cliente accede al catálogo THEN THE Sistema SHALL listar todos los platos de la tabla platos donde es_activo es TRUE
2. WHEN un Cliente aplica filtro por categoría THEN THE Sistema SHALL mostrar únicamente platos cuyo categoria_id coincida con la categoría seleccionada
3. WHEN un Cliente aplica filtro por promociones THEN THE Sistema SHALL mostrar únicamente platos que estén en la tabla promocion_plato vinculados a promociones activas
4. WHEN un Cliente selecciona un plato THEN THE Sistema SHALL mostrar nombre, foto, precio_base, descripcion, ingredientes desde plato_ingrediente, y si está en promoción o menú del día
5. WHEN un plato tiene promoción activa THEN THE Sistema SHALL calcular y mostrar el precio con descuento aplicado según tipo_descuento y valor_descuento de la tabla promociones

### Requirement 4: Reserva de Mesa

**User Story:** Como Cliente, quiero reservar una mesa para una fecha y hora específica, para que pueda asegurar mi lugar en el restaurante.

#### Acceptance Criteria

1. WHEN un Cliente inicia una reserva de mesa THEN THE Sistema SHALL solicitar fecha, hora, número de personas y comentarios especiales
2. WHEN un Cliente confirma una reserva THEN THE Sistema SHALL crear un registro en la tabla reservas con tipo MESA, estado PENDIENTE, y los datos proporcionados
3. WHEN una reserva es creada exitosamente THEN THE Sistema SHALL generar un código único de confirmación y mostrarlo al Cliente
4. WHEN un Cliente visualiza sus reservas futuras THEN THE Sistema SHALL listar todas las reservas de la tabla reservas donde cliente_id coincide con el usuario y fecha_hora es posterior a la fecha actual
5. WHEN un Cliente cancela una reserva futura THEN THE Sistema SHALL actualizar el estado de la reserva a CANCELADA en la tabla reservas

### Requirement 5: Pedido para Llevar (Takeaway)

**User Story:** Como Cliente, quiero realizar pedidos para llevar seleccionando platos del menú, para que pueda recoger mi comida en el horario que elija.

#### Acceptance Criteria

1. WHEN un Cliente agrega platos al Carrito THEN THE Sistema SHALL almacenar temporalmente los platos seleccionados con sus cantidades
2. WHEN un Cliente visualiza el Carrito THEN THE Sistema SHALL calcular el total_bruto sumando precio_unitario por cantidad de cada plato, y aplicar descuentos de promociones activas para calcular total_neto
3. WHEN un Cliente confirma un Pedido_Takeaway THEN THE Sistema SHALL crear un registro en la tabla pedidos con tipo TAKEAWAY y estado PENDIENTE, y registros en pedido_detalle para cada plato
4. WHEN un Pedido_Takeaway es confirmado THEN THE Sistema SHALL crear una reserva en la tabla reservas con tipo TAKEAWAY y la fecha_hora de recojo seleccionada
5. WHEN un Cliente visualiza el estado de su Pedido_Takeaway THEN THE Sistema SHALL mostrar el estado actual desde la tabla pedidos (PENDIENTE, EN_PREPARACION, LISTO, ENTREGADO)

### Requirement 6: Repetir Pedidos Previos

**User Story:** Como Cliente, quiero repetir pedidos que he realizado anteriormente, para que pueda volver a ordenar mis platos favoritos rápidamente.

#### Acceptance Criteria

1. WHEN un Cliente accede al historial de pedidos THEN THE Sistema SHALL listar todos los pedidos de la tabla pedidos donde cliente_id coincide con el usuario, ordenados por creado_en descendente
2. WHEN un Cliente selecciona "Repetir pedido" THEN THE Sistema SHALL cargar en el Carrito todos los platos del pedido_detalle asociado al pedido seleccionado con sus cantidades originales
3. WHEN un pedido es cargado para repetir THEN THE Sistema SHALL permitir al Cliente modificar cantidades antes de confirmar
4. WHEN un Cliente visualiza el detalle de un pedido previo THEN THE Sistema SHALL mostrar todos los platos, cantidades, precios y total del pedido desde pedido_detalle
5. WHEN los precios de platos han cambiado desde el pedido original THEN THE Sistema SHALL utilizar los precios actuales de la tabla platos al repetir el pedido

### Requirement 7: Historial de Reservas y Pedidos

**User Story:** Como Cliente, quiero ver el historial completo de mis reservas y pedidos, para que pueda revisar mis transacciones pasadas y futuras.

#### Acceptance Criteria

1. WHEN un Cliente accede al historial THEN THE Sistema SHALL mostrar dos secciones: reservas y pedidos
2. WHEN un Cliente visualiza reservas THEN THE Sistema SHALL listar todas las reservas de la tabla reservas donde cliente_id coincide con el usuario, separadas en "Próximas" y "Pasadas" según fecha_hora
3. WHEN un Cliente visualiza pedidos THEN THE Sistema SHALL listar todos los pedidos de la tabla pedidos donde cliente_id coincide con el usuario, mostrando tipo, estado, total_neto y creado_en
4. WHEN un Cliente selecciona una reserva del historial THEN THE Sistema SHALL mostrar todos los detalles: fecha_hora, num_personas, mesa_id, estado y notas
5. WHEN un Cliente selecciona un pedido del historial THEN THE Sistema SHALL mostrar el detalle completo desde pedido_detalle con todos los platos y cantidades

### Requirement 8: Notificaciones Push

**User Story:** Como Cliente, quiero recibir notificaciones sobre mis reservas y pedidos, para que esté informado de cambios importantes y recordatorios.

#### Acceptance Criteria

1. WHEN una reserva está próxima (2 horas antes) THEN THE Sistema SHALL enviar una notificación push al Cliente recordando la reserva con fecha, hora y número de personas
2. WHEN un Pedido_Takeaway cambia a estado LISTO THEN THE Sistema SHALL enviar una notificación push al Cliente informando que puede recoger su pedido
3. WHEN el Admin activa una nueva promoción THEN THE Sistema SHALL enviar una notificación push a todos los Clientes informando sobre la promoción
4. WHEN se publica un nuevo Plato_Del_Dia THEN THE Sistema SHALL enviar una notificación push a los Clientes que han habilitado notificaciones de menú del día
5. WHEN un Cliente desactiva notificaciones en configuración THEN THE Sistema SHALL dejar de enviar notificaciones push a ese usuario

### Requirement 9: Gestión de Platos (Admin)

**User Story:** Como Admin, quiero gestionar el catálogo de platos del restaurante, para que pueda mantener actualizada la oferta disponible para los clientes.

#### Acceptance Criteria

1. WHEN un Admin crea un plato THEN THE Sistema SHALL insertar un registro en la tabla platos con nombre, descripcion, precio_base, categoria_id y es_activo TRUE
2. WHEN un Admin actualiza un plato THEN THE Sistema SHALL modificar los campos correspondientes en la tabla platos
3. WHEN un Admin desactiva un plato THEN THE Sistema SHALL actualizar es_activo a FALSE en la tabla platos, ocultándolo del catálogo público
4. WHEN un Admin elimina un plato THEN THE Sistema SHALL verificar que no exista en pedidos activos antes de permitir la eliminación
5. WHEN un Admin gestiona ingredientes de un plato THEN THE Sistema SHALL actualizar la tabla plato_ingrediente con las cantidades de cada ingrediente_id asociado al plato_id

### Requirement 10: Gestión de Promociones y Menú del Día (Admin)

**User Story:** Como Admin, quiero configurar promociones y platos del día, para que pueda ofrecer ofertas especiales a los clientes.

#### Acceptance Criteria

1. WHEN un Admin crea una promoción THEN THE Sistema SHALL insertar un registro en la tabla promociones con titulo, descripcion, tipo_descuento, valor_descuento, fecha_inicio, fecha_fin y es_activo TRUE
2. WHEN un Admin asigna platos a una promoción THEN THE Sistema SHALL insertar registros en la tabla promocion_plato vinculando promocion_id con cada plato_id seleccionado
3. WHEN un Admin configura el menú del día THEN THE Sistema SHALL insertar registros en la tabla menus_dia con fecha, plato_id y precio para cada plato del día
4. WHEN un Admin visualiza el calendario de menús THEN THE Sistema SHALL mostrar todos los registros de menus_dia agrupados por fecha
5. WHEN una promoción expira (fecha actual > fecha_fin) THEN THE Sistema SHALL actualizar es_activo a FALSE automáticamente en la tabla promociones

### Requirement 11: Gestión de Stock de Ingredientes (Admin)

**User Story:** Como Admin, quiero gestionar el stock de ingredientes, para que pueda controlar el inventario y recibir alertas de stock bajo.

#### Acceptance Criteria

1. WHEN un Admin visualiza el stock THEN THE Sistema SHALL listar todos los ingredientes de la tabla stock_ingrediente con cantidad_actual y stock_minimo
2. WHEN un Admin ajusta el stock de un ingrediente THEN THE Sistema SHALL actualizar cantidad_actual en la tabla stock_ingrediente y registrar actualizado_por con el id del Admin y actualizado_en con la fecha actual
3. WHEN la cantidad_actual de un ingrediente es menor o igual a stock_minimo THEN THE Sistema SHALL mostrar una alerta visual al Admin
4. WHEN un Admin registra entrada de stock THEN THE Sistema SHALL incrementar cantidad_actual del ingrediente correspondiente en la tabla stock_ingrediente
5. WHEN un Admin registra salida de stock THEN THE Sistema SHALL decrementar cantidad_actual del ingrediente correspondiente en la tabla stock_ingrediente

### Requirement 12: Panel de Cocina

**User Story:** Como Personal_Cocina, quiero ver todos los pedidos activos en una cola organizada, para que pueda preparar los platos de manera eficiente.

#### Acceptance Criteria

1. WHEN Personal_Cocina accede al panel THEN THE Sistema SHALL listar todos los pedidos de la tabla pedidos con estado PENDIENTE o EN_PREPARACION, ordenados por creado_en ascendente
2. WHEN Personal_Cocina visualiza un pedido THEN THE Sistema SHALL mostrar el detalle desde pedido_detalle con todos los platos, cantidades, y notas de la reserva si existe
3. WHEN Personal_Cocina filtra por estado THEN THE Sistema SHALL mostrar únicamente pedidos que coincidan con el estado seleccionado
4. WHEN Personal_Cocina cambia el estado de un pedido a EN_PREPARACION THEN THE Sistema SHALL actualizar el campo estado en la tabla pedidos y registrar cocina_responsable con el id del usuario
5. WHEN Personal_Cocina marca un pedido como LISTO THEN THE Sistema SHALL actualizar el estado a LISTO en la tabla pedidos y enviar notificación al Cliente si es Pedido_Takeaway

### Requirement 13: Gestión de Reservas del Día (Personal_Cocina y Empleado)

**User Story:** Como Personal_Cocina o Empleado, quiero ver las reservas del día, para que pueda preparar y atender a los clientes según su horario de llegada.

#### Acceptance Criteria

1. WHEN Personal_Cocina o Empleado accede a reservas del día THEN THE Sistema SHALL listar todas las reservas de la tabla reservas donde fecha_hora corresponde al día actual y tipo es MESA
2. WHEN se visualiza una reserva THEN THE Sistema SHALL mostrar hora, mesa_id, num_personas, nombre del Cliente desde usuarios, y notas
3. WHEN un Empleado marca "cliente llegó" THEN THE Sistema SHALL actualizar el estado de la reserva a CONFIRMADA en la tabla reservas
4. WHEN un Empleado marca "no se presentó" THEN THE Sistema SHALL actualizar el estado de la reserva a CANCELADA en la tabla reservas
5. WHEN una reserva incluye pedidos anticipados THEN THE Sistema SHALL mostrar los platos del pedido asociado desde pedido_detalle

### Requirement 14: Gestión de Stock Rápido (Empleado)

**User Story:** Como Empleado, quiero marcar rápidamente cuando un plato o ingrediente se agota, para que los clientes no puedan ordenar items no disponibles.

#### Acceptance Criteria

1. WHEN un Empleado marca un plato como agotado THEN THE Sistema SHALL actualizar es_activo a FALSE temporalmente en la tabla platos
2. WHEN un Empleado marca un ingrediente como agotado THEN THE Sistema SHALL actualizar cantidad_actual a 0 en la tabla stock_ingrediente
3. WHEN un plato es marcado como agotado THEN THE Sistema SHALL ocultar el plato del catálogo público inmediatamente
4. WHEN un Empleado restaura disponibilidad de un plato THEN THE Sistema SHALL actualizar es_activo a TRUE en la tabla platos
5. WHEN un ingrediente está agotado THEN THE Sistema SHALL mostrar alerta a Personal_Cocina y Admin en sus paneles

### Requirement 15: Dashboard de Ventas y Reportes (Gerente)

**User Story:** Como Gerente, quiero visualizar dashboards de ventas y generar reportes, para que pueda analizar el desempeño del restaurante y tomar decisiones informadas.

#### Acceptance Criteria

1. WHEN un Gerente accede al dashboard THEN THE Sistema SHALL calcular y mostrar ventas totales sumando total_neto de la tabla pedidos agrupadas por día, semana y mes
2. WHEN un Gerente visualiza ventas por plato THEN THE Sistema SHALL sumar la cantidad vendida de cada plato desde pedido_detalle agrupado por plato_id
3. WHEN un Gerente visualiza ventas por promoción THEN THE Sistema SHALL calcular el total de descuentos aplicados sumando descuento_total de pedidos que incluyen platos de cada promoción
4. WHEN un Gerente visualiza margen por plato THEN THE Sistema SHALL calcular la diferencia entre precio_unitario y costo_unitario multiplicado por cantidad desde pedido_detalle
5. WHEN un Gerente genera reporte de platos más vendidos THEN THE Sistema SHALL ordenar platos por cantidad total vendida desde pedido_detalle en orden descendente

### Requirement 16: Reportes Adicionales (Gerente)

**User Story:** Como Gerente, quiero generar reportes específicos sobre platos menos vendidos y efectividad de promociones, para que pueda optimizar el menú y las estrategias de marketing.

#### Acceptance Criteria

1. WHEN un Gerente solicita reporte de platos menos vendidos THEN THE Sistema SHALL ordenar platos por cantidad total vendida desde pedido_detalle en orden ascendente
2. WHEN un Gerente visualiza efectividad de promociones THEN THE Sistema SHALL calcular para cada promoción el número de pedidos que la utilizaron y el descuento total aplicado
3. WHEN un Gerente filtra reportes por rango de fechas THEN THE Sistema SHALL considerar únicamente pedidos donde creado_en está dentro del rango seleccionado
4. WHEN un Gerente exporta un reporte THEN THE Sistema SHALL generar un archivo CSV o PDF con los datos del reporte solicitado
5. WHEN no existen datos para un reporte THEN THE Sistema SHALL mostrar un mensaje informativo indicando que no hay datos disponibles para el período seleccionado
