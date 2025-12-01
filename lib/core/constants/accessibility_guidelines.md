# Accessibility Guidelines for Restaurant App

## Overview
This document outlines the accessibility features and best practices implemented in the restaurant mobile app to ensure it's usable by everyone, including people with disabilities.

## Key Accessibility Features

### 1. Screen Reader Support
- All interactive elements have semantic labels
- Images have descriptive alt text
- Status changes are announced to screen readers
- Navigation is logical and sequential

### 2. Text Scaling
- All text respects system text size settings
- Text scale factor is clamped between 0.8x and 2.0x
- Layouts adapt to larger text sizes
- No text is cut off when scaled

### 3. Color Contrast
- All text meets WCAG AA standards (4.5:1 contrast ratio)
- Interactive elements are distinguishable
- Status indicators use both color and text/icons
- Error states are clearly visible

### 4. Touch Targets
- All interactive elements are at least 48x48 dp
- Adequate spacing between touch targets
- Buttons have clear visual feedback on press

### 5. Keyboard Navigation
- All interactive elements are keyboard accessible
- Focus indicators are visible
- Tab order is logical

## Implementation Guidelines

### Adding Semantic Labels

```dart
// For buttons
CustomButton(
  text: 'Agregar al Carrito',
  semanticLabel: 'Agregar plato al carrito',
  semanticHint: 'Toca dos veces para agregar',
  onPressed: () {},
)

// For images
Semantics(
  label: 'Foto de ${plato.nombre}',
  child: Image.network(plato.foto),
)

// For status badges
Semantics(
  label: 'Estado del pedido: ${AccessibilityUtils.statusLabel(pedido.estado)}',
  child: StatusBadge(label: pedido.estado),
)
```

### Price Announcements

```dart
Semantics(
  label: AccessibilityUtils.priceLabel(plato.precio),
  child: PriceDisplay(price: plato.precio),
)
```

### Date and Time

```dart
Semantics(
  label: AccessibilityUtils.dateLabel(reserva.fechaHora),
  child: Text(formatDate(reserva.fechaHora)),
)
```

### Interactive Lists

```dart
ListView.builder(
  itemBuilder: (context, index) {
    return Semantics(
      label: 'Plato ${index + 1} de ${platos.length}',
      child: PlatoCard(plato: platos[index]),
    );
  },
)
```

## Testing Accessibility

### iOS (VoiceOver)
1. Enable VoiceOver: Settings > Accessibility > VoiceOver
2. Navigate with swipe gestures
3. Double-tap to activate elements
4. Test all screens and interactions

### Android (TalkBack)
1. Enable TalkBack: Settings > Accessibility > TalkBack
2. Navigate with swipe gestures
3. Double-tap to activate elements
4. Test all screens and interactions

### Text Scaling
1. iOS: Settings > Display & Brightness > Text Size
2. Android: Settings > Display > Font size
3. Test with maximum text size
4. Ensure no text is cut off

### Color Contrast
1. Use contrast checker tools
2. Test in grayscale mode
3. Ensure status is not conveyed by color alone

## Common Patterns

### Loading States
```dart
Semantics(
  label: 'Cargando platos',
  child: LoadingIndicator(message: 'Cargando...'),
)
```

### Empty States
```dart
EmptyStateWidget(
  message: 'No hay pedidos',
  subtitle: 'Tus pedidos aparecerán aquí',
  // Automatically has proper semantics
)
```

### Error States
```dart
Semantics(
  label: 'Error: ${error.message}',
  child: ErrorDisplayWidget(message: error.message),
)
```

### Forms
```dart
CustomTextField(
  label: 'Correo Electrónico',
  semanticLabel: 'Campo de correo electrónico',
  hint: 'ejemplo@correo.com',
)
```

## Checklist for New Features

- [ ] All buttons have semantic labels
- [ ] All images have descriptive labels
- [ ] All form fields have labels and hints
- [ ] Status changes are announced
- [ ] Touch targets are at least 48x48 dp
- [ ] Color contrast meets WCAG AA
- [ ] Text scales properly
- [ ] Tested with screen reader
- [ ] Tested with maximum text size
- [ ] Keyboard navigation works

## Resources

- [Flutter Accessibility](https://docs.flutter.dev/development/accessibility-and-localization/accessibility)
- [WCAG 2.1 Guidelines](https://www.w3.org/WAI/WCAG21/quickref/)
- [Material Design Accessibility](https://material.io/design/usability/accessibility.html)
