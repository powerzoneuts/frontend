# Sistema de Diseño — UTS POWER ZONE (Fase 01)

## 1. Identidad visual y fuente oficial

- **Estilo:** *Fresh Apple Liquid Glass* adaptado a Flutter Android.
- **Fuente oficial:** Proyecto Hatchable `UTS POWER ZONE — UX/UI` (`proj_i9Rh6GBBA83J`, v15, `https://uts-power-zone-uxui.hatchable.site/`).
- **Aclaración técnica:** La implementación busca fidelidad visual con el prototipo de Hatchable usando primitivas nativas de Flutter (`BackdropFilter`, `ImageFilter.blur`, `ClipRRect`, `DecoratedBox`, gradientes y sombras suaves). No reproduce tecnología propietaria de Apple ni simula controles del sistema operativo iOS.

---

## 2. Paleta cromática y estados semánticos

### Tokens originales de Hatchable (`AppPalette`)

`Forest` (`#173F35`), `ForestSecondary` (`#24584A`), `Wine` (`#6B2438`), `Cream` (`#F1E7D2`), `Night` (`#0D2230`), `DigitalBlue` (`#4EA6D8`), `SmokeWhite` (`#F7F8F4`), `Success` (`#23845D`), `Error` (`#B54736`), `Ink` (`#152720`), `Muted` (`#66756E`), `Border` (`#DCE4DC`).

> **Nota:** Estos hexadecimales corresponden al prototipo Hatchable y no constituyen valores certificados del manual institucional UTS.

### Tokens semánticos por tema (`PzColorTheme`)

- **Estados soportados:** Normal, Presionado, Seleccionado, Enfocado (`focusRing: DigitalBlue`), Deshabilitado (`disabledSurface` / `disabledText`), Cargando, Éxito (`success` / `successContainer`), Error (`error` / `errorContainer`), Advertencia (`warning` / `warningContainer`) e Información (`info` / `infoContainer`).
- **Temas y persistencia:** `ThemeMode.system`, `ThemeMode.light` y `ThemeMode.dark` + `reduceTransparency` persistidos localmente mediante `shared_preferences` (`AppearancePreferencesRepository`) sin almacenar datos personales.

---

## 3. Tipografía, espaciado y movimiento

- **Tipografía:** `Manrope` (400–800) para títulos/identidad y `DM Sans` (400–700) para cuerpo, formularios y metadatos, empaquetadas localmente en `assets/fonts/`. Respeta `textScaler` del sistema Android.
- **Espaciado (`AppSpacing`):** base `4 dp`; escala `4, 8, 12, 16, 20, 24, 32, 40, 48 dp`; márgenes `20 dp`; radios `12–24 dp`; botón primario `52 dp`; objetivo táctil mínimo `48 × 48 dp`.
- **Movimiento (`AppMotion`):** duraciones `180 ms` (`fast`), `220 ms` (`medium`) y `260 ms` (`slow`) con `Curves.easeOutCubic`; retorna `Duration.zero` automáticamente cuando `MediaQuery.disableAnimationsOf(context)` está activo.

---

## 4. Material Liquid Glass (`PzGlassTheme` y `PzGlassSurface`)

- **Variantes (`PzGlassVariant`):**
  - `light`: desenfoque suave (`0.72 × blurSigma`), radio `16 dp`, sombra corta; ideal para chips e iconos flotantes.
  - `regular`: desenfoque estándar (`14.0` sigma), gradiente translúcido, borde luminoso y línea especular superior de `1 px`; ideal para tarjetas contextuales.
  - `elevated`: desenfoque reforzado (`1.35 × blurSigma`), radio `24 dp` y mayor separación; reservado para barra inferior flotante, barra superior, diálogos, hojas inferiores, FAB y avisos superpuestos.
- **Modos accesibles:** `highContrast: true` aumenta opacidad y borde; `reduceTransparency: true` desactiva `BackdropFilter` y usa superficies sólidas elevadas.
- **Restricciones obligatorias:** nunca aplicar vidrio detrás de códigos QR ni texto crítico; evitar desenfoques globales permanentes o capas anidadas innecesarias.

---

## 5. Catálogo de componentes públicos (`package:uts_powerzone/shared/widgets/design_system.dart`)

### 5.1 Estructura y texto (Terminados)

| Componente | Finalidad | Parámetros clave | Variantes / Estados | Uso / Restricciones |
|---|---|---|---|---|
| `PzScaffold` | Base de pantalla con SafeArea y franja `DEV` | `body`, `appBar`, `bottomNavigationBar`, `floatingActionButton`, `scrollable`, `extendBody` | Normal / `DEV` / `PROD` | Usar `extendBody: true` solo con barra flotante inferior |
| `PzBrandMark` | Emblema `UTS POWER ZONE` | `subtitle`, `invertOnHero` | Claro / Oscuro / Hero | Mantener proporciones del emblema |
| `PzText` | Texto vinculado al `TextTheme` | `data`, `variant`, `color`, `maxLines`, `overflow` | `display`, `headline`, `title`, `body`, `bodySecondary`, `label`, `caption`, `metadata`, `eyebrow` | No desactivar escalado del sistema |

### 5.2 Superficies y tarjetas (Terminados)

| Componente | Finalidad | Parámetros clave | Variantes / Estados | Uso / Restricciones |
|---|---|---|---|---|
| `PzSurface` | Contenedor sólido limpio | `child`, `padding`, `backgroundColor`, `borderColor`, `borderRadius` | Personalizable por tema | Preferir frente al vidrio para texto denso y formularios |
| `PzGlassSurface` | Material Fresh Apple Liquid Glass | `child`, `variant`, `highContrast`, `reduceTransparency`, `enableBlur`, `tintColor` | `light`, `regular`, `elevated` | Prohibido detrás de QR o texto crítico |
| `PzInfoCard` | Tarjeta informativa | `title`, `description`, `icon`, `badge`, `footer`, `useGlass` | Sólida / Glass | Datos configurables sin acoplamiento |
| `PzActionCard` | Tarjeta navegable / accionable | `title`, `subtitle`, `icon`, `onTap`, `trailing`, `useGlass` | Normal / Inactivo | Altura mínima táctil garantizada |
| `PzMetricCard` | Indicador numérico destacado | `label`, `value`, `caption`, `icon`, `badge`, `useGlass` | Sólida / Glass | Rotular claramente datos de demo si aplica |
| `PzStatusCard` | Tarjeta con insignia de estado | `kind`, `statusLabel`, `title`, `description`, `action` | 8 tipos de `PzStatusKind` | Combina insignia + icono + texto |
| `PzListTile` | Fila de lista accesible | `title`, `subtitle`, `leading`, `trailing`, `onTap` | Normal / Pulsado | Mínimo `48 dp` de altura |
| `PzSectionContainer` | Envoltorio uniforme de sección | `title`, `subtitle`, `trailing`, `child`, `useSurface` | Con/sin tarjeta | Mantiene jerarquía uniforme |
| `PzBadge` | Etiqueta semántica de estado | `label`, `tone`, `icon` | `neutral`, `primary`, `wine`, `success`, `warning`, `error`, `info` | Siempre con icono + texto |
| `PzFilterChip` | Chip seleccionable accesible | `label`, `selected`, `onSelected`, `icon` | Seleccionado / No seleccionado | Mínimo `48 dp` de alto |
| `PzAvatar` | Avatar cuadrado redondeado con iniciales | `initials`, `size`, `useWineTone`, `semanticLabel` | Tono vino / bosque | Inspirado en `.avatar` de Hatchable |
| `PzDivider` | Separador con texto opcional | `label` | Simple / Con etiqueta | — |

### 5.3 Botones (Terminados)

| Componente | Finalidad | Parámetros clave | Variantes / Estados | Uso / Restricciones |
|---|---|---|---|---|
| `PzPrimaryButton` | Acción dominante (`52 dp`) | `label`, `onPressed`, `icon`, `isLoading`, `expand`, `enableHaptics` | Normal, carga, deshabilitado | Bloquea clics repetidos mientras `isLoading` es `true` |
| `PzSecondaryButton` | Acción alternativa con contorno | `label`, `onPressed`, `icon`, `isLoading`, `expand` | Normal, carga, deshabilitado | Mínimo `52 dp` |
| `PzTertiaryButton` | Acción textual secundaria | `label`, `onPressed`, `icon`, `isLoading` | Normal, carga, deshabilitado | Mínimo `48 dp` |
| `PzDestructiveButton` | Acción crítica / cancelación | `label`, `onPressed`, `outlined`, `isLoading` | Sólido / Contorno | Usar confirmación (`showPzConfirmDialog`) si es irreversible |
| `PzIconButton` | Acción icónica circular `48×48 dp` | `icon`, `tooltip`, `onPressed`, `useGlass`, `isSelected` | Sólido / Glass / Seleccionado | `tooltip` obligatorio para lector de pantalla |
| `PzFloatingActionButton` | Botón flotante de acción | `icon`, `tooltip`, `onPressed`, `label`, `useGlass` | Compacto / Extendido / Glass | Máximo uno por pantalla |
| `PzGlassButton` | Botón interactivo Liquid Glass | `label`, `onPressed`, `icon`, `variant`, `isLoading` | `light`, `regular`, `elevated` | Reservar para acciones sobre fondos con profundidad |
| `PzExternalAuthButton` | Botón genérico para proveedor externo | `label`, `onPressed`, `helperCaption`, `isLoading` | Normal, carga, deshabilitado | En Fase 02 conectado en `LoginScreen` (`A02`) al adaptador Microsoft Entra ID (`OAuthProvider.azure`) |

### 5.4 Formularios y controles (Terminados)

| Componente | Finalidad | Parámetros clave | Estados | Restricciones |
|---|---|---|---|---|
| `PzTextField` | Entrada de texto y multilínea | `label`, `hintText`, `helperText`, `errorText`, `prefixIcon`, `suffixIcon`, `maxLines`, `enabled`, `obscureText` | Normal, enfoque, error, deshabilitado | Etiqueta visible superior obligatoria |
| `PzNumericField` | Entrada numérica filtrada | `label`, `allowDecimals`, `helperText`, `errorText`, `enabled` | Normal, enfoque, error, deshabilitado | — |
| `PzSearchField` | Búsqueda con botón limpiar | `label`, `hintText`, `onChanged`, `onSubmitted`, `enabled` | Vacío / Con texto / Inactivo | — |
| `PzDropdownField<T>` | Selector desplegable | `label`, `items`, `value`, `onChanged`, `errorText`, `enabled` | Normal, error, deshabilitado | — |
| `PzSegmentedControl<T>` | Selector segmentado animado | `options`, `selectedValue`, `onChanged`, `enabled` | Seleccionado / Inactivo | Se apila automáticamente en anchos estrechos |
| `PzCheckboxTile` | Casilla con fila de `48 dp` | `label`, `subtitle`, `value`, `onChanged`, `enabled` | Marcado / No marcado / Inactivo | — |
| `PzRadioTile<T>` | Opción única accesible | `label`, `value`, `groupValue`, `onChanged`, `enabled` | Seleccionado / Inactivo | — |
| `PzSwitchTile` | Interruptor accesible | `label`, `subtitle`, `value`, `onChanged`, `enabled` | Activo / Inactivo / Deshabilitado | — |
| `PzDatePickerField` | Selector visual de fecha (`es_CO`) | `label`, `selectedDate`, `onDateSelected`, `errorText`, `enabled` | Vacío / Con fecha / Error | Sin lógica de horarios ni reservas en Fase 01 |
| `PzSliderField` | Control deslizante con lectura | `label`, `value`, `min`, `max`, `divisions`, `valueSuffix` | Normal / Deshabilitado | Muestra valor actual en insignia |

### 5.5 Navegación, ventanas y feedback (Terminados)

| Componente | Finalidad | Parámetros clave | Restricciones / Notas |
|---|---|---|---|
| `PzTopBar` | Barra superior coherente con Hatchable | `title`, `showBrand`, `showBackButton`, `actions`, `useGlass` | `useGlass` opcional |
| `PzFloatingBottomNav` | Barra inferior flotante Liquid Glass | `destinations`, `selectedIndex`, `onDestinationSelected`, `useGlass` | En Fase 01 solo con selección simulada en catálogo |
| `PzDialog` / `showPzConfirmDialog` | Diálogos modales Liquid Glass | `title`, `message`, `primaryLabel`, `secondaryLabel`, `isDestructive` | Soporta alto contraste y botón atrás |
| `PzBottomSheet` / `showPzBottomSheet` | Panel inferior adaptable al teclado | `title`, `subtitle`, `builder`, `useGlass` | Respeta `SafeArea` y `viewInsets` |
| `PzContextMenuButton<T>` | Menú contextual `48×48 dp` | `items`, `onSelected`, `tooltip` | — |
| `PzOverlayBanner` / `showPzOverlayNotice` | Aviso flotante superior Liquid Glass | `title`, `message`, `tag`, `onDismiss` | No imita controles del sistema iOS |
| `PzLoadingIndicator` / `PzSkeleton` / `PzSkeletonCard` | Carga accesible | `message`, `width`, `height` | Se detiene bajo movimiento reducido |
| `PzStatusView` / `PzErrorState` / `PzBanner` / `showPzSnackBar` | Estados alternativos (`E01`) | `kind` (`empty`, `error`, `success`, `warning`, `info`, `offline`, `unauthorized`, `pending`) | Icono + texto + color |
| `PzNotificationBadge` / `PzLinearProgress` | Contadores y progreso determinista | `count`, `value`, `label` | Semántica explícita |
| `PzThemeSelector` | Selector `Sistema / Claro / Oscuro` | `selectedMode`, `onChanged` | Persistido con `shared_preferences` |
| `PzAnimatedVisibility` / `PzAnimatedStateSwitcher` | Transiciones accesibles `180–220 ms` | `visible`, `duration`, `child` | Respeta `disableAnimations` |

### 5.6 Estado de avance y diferencias frente a Hatchable

- **Terminados (Fases 01–02):** Todos los componentes listados en 5.1–5.5, el catálogo interactivo **PowerZone Design System** (`/design-preview` solo en `DEV`), las pantallas `A01`–`A04` adaptadas y los flujos visuales de onboarding.
- **Adaptaciones para Android:** Los botones y controles de Hatchable que en el simulador web imitan el centro de control o bloqueo de iOS **no** se incorporaron como funciones de PowerZone; la barra inferior `PzFloatingBottomNav` incorpora `SafeArea` y margen inferior compatible con la navegación gestual de Android, y `AppTypography` utiliza `Manrope` y `DM Sans` reales en lugar de simular fuentes propietarias.
- **Pendientes (Fases 03+):** Inicio y navegación funcional (`S01`), QR dinámico (`S02`–`S04`), geolocalización, horarios/reservas (`S05`–`S07`), rutinas (`S08`–`S10`), comunicados (`S11`, `T01`–`T03`), perfil operativo (`S12`) y dashboard web.
