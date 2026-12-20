# UTS POWER ZONE — Premium Fitness Liquid Glass v1.0

**Versión:** 1.0 · 20 de diciembre de 2026  
**Estado:** referencia de diseño aprobada; evolución incremental del producto.  
**Alcance:** aplicación móvil Flutter y, cuando se implemente, dashboard web institucional.

## 1. Decisión y fuente de verdad

- Login: aprobado expresamente. Se conserva su composición; solo corregir defectos de seguridad, funcionamiento, accesibilidad o adaptación sin alterar su propuesta visual.
- Dashboard S01: aprobado **por el momento** como base visual y de navegación, no como diseño funcional inmutable. Evoluciona con los datos y acciones de cada fase.
- Prototipo Hatchable: https://uts-power-zone-uxui.hatchable.site/ . Referencia normativa v1.0: https://uts-power-zone-uxui.hatchable.site/design-v1/index.html . Los prototipos previos son históricos donde contradigan esta versión.
- Evidencia del repositorio: `docs/evidence/visual_refinement/final_login/` (17-12-2026) y `docs/evidence/visual_refinement/dashboard_contrast/` (20-12-2026).
- La aprobación es visual. No acredita OAuth, persistencia, QR, reservas ni operaciones de servidor reales. Bloque 02-B pendiente.
- Prioridad en discrepancias: restricciones funcionales, de seguridad y accesibilidad → decisiones expresas del responsable → capturas aprobadas y esta guía → componentes compartidos actuales → prototipo histórico. No sustituir con una estética genérica.

## 2. Principios de diseño

1. Deportivo, institucional, premium; editorial, sobrio, sin saturación decorativa.
2. Una acción dominante por contexto. Información secundaria con menor énfasis. No repetir títulos ni explicar fases a estudiantes.
3. Liquid Glass selectivo: profundidad real, bordes y luz sutiles donde haya contenido detrás; no cubrir todo con cristal ni disminuir la lectura.
4. Producto único e incremental: cada módulo sustituye su vista provisional y actualiza coherentemente Inicio. Los catálogos, simulaciones y diagnósticos se mantienen fuera de navegación normal.
5. Legibilidad, accesibilidad, rendimiento y veracidad por encima de ornamentación. Funciones pendientes tienen un estado honesto; no mostrar una reserva, asistencia, acceso o cuenta como real sin confirmación.

## 3. Identidad y tokens

### Paleta de marca (existente)

| Token de referencia | HEX | Uso semántico |
|---|---|---|
| forest | #173F35 | Marca, botón principal sobre superficie clara |
| forest2 | #24584A | Selección, acento secundario |
| wine | #6B2438 | Acento institucional, avisos puntuales |
| cream | #F1E7D2 | Luz cálida, énfasis sobre superficies oscuras |
| night | #0D2230 | Fondo fotográfico, sombra fría |
| blue | #4EA6D8 | Información, progreso; validar contraste al combinar |
| paper/smoke | #F7F8F4 | Fondo claro |
| ink | #152720 | Texto oscuro principal |
| muted | #66756E | Texto secundario claro |
| line/border | #DCE4DC | Separadores claros |
| success | #23845D | Éxito confirmado, no simple decoración |
| error | #B54736 | Error y acciones destructivas |

En Flutter, mapear esta referencia a la paleta y temas existentes; en Hatchable, usar las variables de `public/theme.css`. No introducir nuevas paletas ni copiar HEX por pantalla. Usar los tokens reales para superficies, texto, iconos, bordes, selección, estados y cristal en ambos temas. Los valores exactos vigentes de los tokens de Flutter (incluido night, opacidades, tipografía, espaciado y radios) deben verificarse contra el código; documentar los nombres y valores efectivos al consolidar, no inventarlos ni cambiar la captura aprobada para ajustarla a números nuevos.

### Tipografía y ritmo

- Manrope: encabezados, números destacados y títulos de tarjeta. DM Sans: lectura, formularios, botones y metadatos. Mantener la escala efectiva del proyecto.
- Jerarquía: título de pantalla → título principal → sección → tarjeta → descripción → metadatos. Evitar mayúsculas salvo etiquetas cortas justificadas.
- Reutilizar escala de espaciado, radios e iconografía existentes. Como pauta para nuevas interfaces: ritmo base 4/8 dp, separación entre bloques 16–24 dp y márgenes adaptables; ajustes ópticos sujetos a pantalla y tokens. No cambiar valores existentes en masa.
- Controles táctiles de al menos 48 × 48 dp como objetivo Flutter. Texto escalable hasta 1.6x sin pérdida de contenido y con soporte de lectura por tecnología asistiva.

### Liquid Glass

- `PzGlassTheme`, `PzGlassSurface` y tokens compartidos determinan blur, degradado, relleno, borde, luces y sombra. El informe previo registra blurSigma 20 base; comprobar valor real antes de documentarlo como vigente.
- Cristal en navegación flotante, cápsulas, panel de autentificación, menús y capas contextuales. Tarjetas extensas de contenido pueden ser superficies tonales sólidas.
- Limitar desenfoques al área necesaria; evitar filtros anidados a pantalla completa, especialmente sobre listas. Usar alternativas sólidas con transparencia reducida o limitación de rendimiento.
- Sobre fotografía usar texto claro contrastado y degradado localizado forest/night. La píldora de acceso sobre foto permanece oscura en los dos temas: referencia del informe forest 68%, night 54%, con alternativa forest sólida al reducir transparencia.
- No usar cristal sobre el patrón QR, ni afectar su zona libre, contraste o tamaño.
- Los estados funcionales usan icono + texto, nunca solo color. Probar contraste (objetivo 4.5:1 en texto normal, 3:1 en texto grande y elementos gráficos esenciales); no afirmar cumplimiento solo por una captura.

## 4. Pantallas y componentes

| Patrón | Reglas |
|---|---|
| Login | Fotografía a toda pantalla detrás de barra de estado y zona inferior; gradiente continuo, marca compacta arriba, título y acción abajo, panel translúcido y CTA blanco «Continuar con Microsoft». Sin bienvenida, formulario de contraseña, tema, selector de rol ni bloque blanco inferior. Ayuda y privacidad en fila; primer acceso en la hoja de ayuda. Estado de integración compacto y honesto solo si corresponde. |
| Onboarding | Primer acceso autenticado: consentimiento expreso sin preselección → perfil institucional (solo teléfono editable) → encuesta de cinco preguntas, medidas incluidas → confirmación → Inicio. Sesión recurrente con onboarding completado no lo repite. Respetar validaciones ya aprobadas; no diagnósticos por IMC. |
| Dashboard S01 | Saludo, tema sol/luna, campana, hero fotográfico Acceso al gimnasio, próxima reserva según datos disponibles, Rutinas, Progreso y novedades. Evolucionar el contenido real según fases. No mostrar textos de implementación en el recorrido final. |
| Navegación principal | Barra flotante Liquid Glass común con Inicio, Acceso, Horarios, Avisos, Perfil. Icono y etiqueta, estado seleccionado claro, insignias solo si informan. Conservar destinos; rutas secundarias no duplican pestañas. |
| Acceso | Acción prioritaria contextual, verificación de requisitos y estados comprensibles, QR legible sobre superficie sólida, tiempo de validez y resultado. Sin códigos reales fabricados por el cliente. |
| Horarios | Disponibilidad, estado de reserva y acciones cuando existan; jerarquía consistente. |
| Avisos | Filtros Todos / No leídos, título, resumen y fecha; estados leídos reconocibles. |
| Perfil | Datos institucionales, teléfono según permiso, Sistema/Claro/Oscuro, Reducir transparencia, privacidad y cierre de sesión confirmado. |
| UI web futura | Misma identidad y semántica, navegación adecuada a escritorio y rol, densidad óptima en tablas, foco visible y teclado. No copiar composición móvil literalmente. |

Reutilizar `PzScaffold`, `PzGlassSurface`, `PzFloatingBottomNav`, `PzBadge`, `PzBottomActionDock`, componentes de botones/formularios y `PzInstitutionalProfileHeader` donde existan. Ampliar primitivas compartidas si aparece un patrón realmente nuevo; no duplicarlas por módulo.

## 5. Estados, interacción y seguridad UX

- Carga: indicador contextual y bloqueo de dobles solicitudes; conservar la estructura de pantalla cuando sea posible.
- Vacío: explicar qué falta y ofrecer acción pertinente; no inventar datos.
- Éxito: confirmado por el origen autorizado; informar siguiente paso; demo claramente ficticio.
- Error, sin red, permisos denegados o expiración: explicación en español y recuperación concreta.
- Deshabilitado: motivo perceptible. No exponer excepciones, secretos, identificadores internos ni textos de fase.
- Animación discreta y funcional, respetar movimiento reducido; vibración moderada cuando proceda.
- Permisos de ubicación/cámara solo en la función que los necesita y con explicación. Denegación no bloquea el resto de la app.
- En DEV Demo, identificar datos ficticios de forma discreta y equivalente a las capturas. PROD no habilita simulación, datos inventados ni rutas internas. No simular autorización del servidor.
- En todas las pantallas, SafeArea, barras del sistema con iconos contrastados, docks fijos sin recortes y scroll con espacio inferior para que el último contenido se pueda desplazar completamente por encima de navegación flotante/gestos. El Dashboard actual requiere comprobar el final de novedades al hacer scroll; corregir solo si falla.
- Texto en español colombiano natural, conciso, acciones con verbos. No mostrar «próximo módulo», «fase», claves ni mensajes dirigidos a desarrolladores en el producto.

## 6. Control de cambios y revisión

La v1.0 fija el lenguaje; no congela el Dashboard. Cambios funcionales y mejoras locales pueden avanzar dentro de estos principios. Cambio de identidad, paleta, tipografía, distribución del login, destinos principales o nueva familia de patrones requiere revisión del responsable y registro de versión/decisión.

Checklist de cada fase: continuidad de flujo, reutilización de tokens, claro/oscuro, espacio seguro, escala 1.6x y pantalla compacta, movimiento/transparencia reducida, permisos/estados, no fuga de datos demo a PROD, ausencia de desbordamientos, pruebas automatizadas y capturas reales tras el último cambio. La aprobación visual y el cierre de la integración real son verificaciones distintas.

---

## 7. Referencia técnica verificada en Flutter (`lib/`)

> Valores verificados directamente contra el código fuente vigente en `lib/core/theme/`, `lib/core/constants/app_assets.dart` y `lib/shared/widgets/design_system.dart`.

### 7.1 Tokens de color vigentes (`AppPalette` y `PzColorTheme`)

#### Base (`AppPalette`, `lib/core/theme/app_colors.dart`)

| Token Dart | Valor HEX | Rol |
|---|---|---|
| `AppPalette.forest` | `#173F35` | Marca principal, botón primario claro |
| `AppPalette.forestSecondary` | `#24584A` | Marca secundaria, marca activa oscura |
| `AppPalette.wine` | `#6B2438` | Acento institucional, insignias |
| `AppPalette.cream` | `#F1E7D2` | Acento cálido y luz sobre hero oscuro |
| `AppPalette.night` | `#0D2230` | Fondo fotográfico, scrim y superficie nocturna |
| `AppPalette.digitalBlue` | `#4EA6D8` | Foco (`focusRing`), información y progreso |
| `AppPalette.smokeWhite` | `#F7F8F4` | Fondo base claro, texto sobre hero |
| `AppPalette.success` / `AppPalette.darkSuccess` | `#23845D` / `#5BC496` | Estado confirmado (claro / oscuro) |
| `AppPalette.error` / `AppPalette.darkError` | `#B54736` / `#E5806E` | Error / destructivo (claro / oscuro) |
| `AppPalette.ink` / `AppPalette.darkInk` | `#152720` / `#EDF5ED` | Texto principal (claro / oscuro) |
| `AppPalette.muted` / `AppPalette.darkMuted` | `#66756E` / `#B5C6BA` | Texto secundario (claro / oscuro) |
| `AppPalette.border` / `AppPalette.darkBorder` | `#DCE4DC` / `#2A3E35` | Bordes y separadores (claro / oscuro) |

#### Mapeo semántico (`PzColorTheme.light` / `PzColorTheme.dark`)

| Propiedad (`PzColorTheme`) | Claro (`light`) | Oscuro (`dark`) |
|---|---|---|
| `background` | `smokeWhite` (`#F7F8F4`) | `darkBackground` (`#101A16`) |
| `surface` / `surfaceSubtle` | `white` (`#FFFFFF`) / `lightSurfaceAlt` (`#EEF2EB`) | `darkSurface` (`#15231D`) / `darkSurfaceElevated` (`#1D2E27`) |
| `surfaceWarm` / `onSurfaceWarm` | `cream` (`#F1E7D2`) / `ink` (`#152720`) | `night` (`#0D2230`) / `cream` (`#F1E7D2`) |
| `brandPrimary` / `brandHighlight` | `forest` (`#173F35`) / `forest` (`#173F35`) | `forestSecondary` (`#24584A`) / `darkBrandHighlight` (`#8CD2B3`) |
| `accentWine` / `onAccentWine` | `wine` (`#6B2438`) / `white` (`#FFFFFF`) | `darkAccentWine` (`#D88A9E`) / `darkOnAccentWine` (`#2A0B14`) |
| `infoContainer` / `onInfoContainer` | `lightInfoContainer` (`#E5F3FA`) / `night` (`#0D2230`) | `darkInfoContainer` (`#133447`) / `darkOnInfoContainer` (`#CBE9F9`) |
| `successContainer` / `onSuccessContainer` | `lightSuccessContainer` (`#E1F2E8`) / `lightOnSuccessContainer` (`#174E38`) | `darkSuccessContainer` (`#173B2D`) / `darkOnSuccessContainer` (`#C9EEDB`) |
| `warning` / `warningContainer` | `lightWarning` (`#9C6615`) / `lightWarningContainer` (`#F7EEDB`) | `darkWarning` (`#E3B15B`) / `darkWarningContainer` (`#3E2D12`) |
| `errorContainer` / `onErrorContainer` | `lightErrorContainer` (`#F7E6E3`) / `lightOnErrorContainer` (`#7A291D`) | `darkErrorContainer` (`#441C16`) / `darkOnErrorContainer` (`#FAD5CE`) |
| `disabledSurface` / `disabledText` | `lightDisabledSurface` (`#E7ECE7`) / `lightDisabledText` (`#7C8A83`) | `darkDisabledSurface` (`#1A2822`) / `darkDisabledText` (`#73847A`) |

### 7.2 Tipografía, espaciado, radios y movimiento (`AppTypography`, `AppSpacing`, `AppMotion`)

- **Familias (`AppTypography`, `lib/core/theme/app_typography.dart`):** `Manrope` (`400`, `500`, `600`, `700`, `800`) y `DM Sans` (`400`, `500`, `600`, `700`).
- **Escala verificada:** `displaySmall: 31 sp / w700`, `headlineLarge: 30 sp / w700`, `headlineMedium: 23 sp / w700`, `headlineSmall: 20 sp / w700`, `titleLarge: 22 sp / w700`, `titleMedium: 17 sp / w700`, `titleSmall: 15 sp / w600`, `bodyLarge: 16 sp / w400`, `bodyMedium: 14 sp / w400`, `bodySmall: 13 sp / w500`, `labelLarge: 15 sp / w700`, `labelMedium: 13 sp / w600`, `labelSmall: 12 sp / w700`.
- **Espaciado y dimensiones (`AppSpacing`, `lib/core/theme/app_spacing.dart`):** `base: 4 dp`, escala `s4 (4)`, `s8 (8)`, `s12 (12)`, `s16 (16)`, `s20 (20)`, `s24 (24)`, `s32 (32)`, `s40 (40)`, `s48 (48)`; `screenHorizontal: 20 dp`, `screenVertical: 24 dp`, `cardPadding: 20 dp`, `primaryButtonHeight: 52 dp`, `minTouchTarget: 48 dp`.
- **Radios (`AppSpacing`):** `radiusSm: 12 dp`, `radiusMd: 16 dp`, `radiusLg: 20 dp`, `radiusXl: 24 dp`, `radiusPill: 999 dp`.
- **Movimiento (`AppMotion`, `lib/core/theme/app_motion.dart`):** `fast: 180 ms`, `medium: 220 ms`, `slow: 260 ms` (`Curves.easeOutCubic`); retorna `Duration.zero` con `MediaQuery.disableAnimationsOf(context)`.

### 7.3 Liquid Glass vigente (`PzGlassTheme`, `lib/core/theme/app_glass_tokens.dart`)

| Parámetro | `PzGlassTheme.light` | `PzGlassTheme.dark` |
|---|---|---|
| `blurSigma` | `20` | `20` |
| `surfaceOpacity` | `0.68` | `0.22` |
| `fillStart` | `Color(0xB8FFFFFF)` | `Color(0x3DFFFFFF)` |
| `fillEnd` | `Color(0x7AEAF2EC)` | `Color(0x1E173F35)` |
| `borderColor` | `Color(0xFAFFFFFF)` | `Color(0x52EDF5ED)` |
| `specularColor` | `Color(0xE6FFFFFF)` | `Color(0x66FFFFFF)` |
| `shadowColor` | `Color(0x220D2230)` | `Color(0x66000000)` |
| `shadowBlurRadius` / `shadowOffsetY` | `26` / `10` | `28` / `10` |
| `borderRadius` / `borderWidth` | `20` (`radiusLg`) / `1.2` | `20` (`radiusLg`) / `1.2` |

- **Variantes (`PzGlassVariant`):** `light` (`0.72 × blurSigma`, radio `16`), `regular` (`1.0 × blurSigma`, radio `20`), `elevated` (`1.35 × blurSigma`, radio `24`).
- **Excepciones aprobadas en interfaz fotográfica:**
  - Panel de `LoginScreen`: `fillStart` `AppPalette.white` al `0.16`, `fillEnd` `AppPalette.forest` al `0.28`, borde `AppPalette.white` al `0.34`, sólido de respaldo `AppPalette.night` al `0.92`.
  - Píldora `INGRESO AL GIMNASIO` sobre `gymAccessHero`: `fillStart` `AppPalette.forest` al `0.68`, `fillEnd` `AppPalette.night` al `0.54`, borde `AppPalette.cream` al `0.42`, sólido de respaldo `AppPalette.forest`.

### 7.4 Primitivas compartidas (`package:uts_powerzone/shared/widgets/design_system.dart`)

- **Estructura y marca:** `PzScaffold`, `PzBottomActionDock`, `PzBrandMark`, `PzText` (`PzTextVariant`).
- **Superficies y tarjetas:** `PzSurface`, `PzGlassSurface`, `PzInfoCard`, `PzActionCard`, `PzMetricCard`, `PzStatusCard`, `PzListTile`, `PzSectionContainer`, `PzBadge` (`PzBadgeTone`), `PzFilterChip`, `PzAvatar`, `PzDivider`, `PzInstitutionalProfileHeader` (`PzHeroChipItem`).
- **Botones:** `PzPrimaryButton`, `PzSecondaryButton`, `PzTertiaryButton`, `PzDestructiveButton`, `PzIconButton`, `PzFloatingActionButton`, `PzGlassButton`, `PzMicrosoftLogo`, `PzExternalAuthButton`.
- **Formularios:** `PzTextField`, `PzNumericField`, `PzSearchField`, `PzDropdownField`, `PzSegmentedControl` (`PzSegmentOption`), `PzCheckboxTile`, `PzRadioTile`, `PzSwitchTile`, `PzDatePickerField`, `PzSliderField`.
- **Navegación y overlays:** `PzTopBar`, `PzFloatingBottomNav` (`PzNavDestination`), `PzDialog`, `showPzDialog`, `showPzConfirmDialog`, `PzBottomSheet`, `showPzBottomSheet`, `PzContextMenuButton` (`PzContextMenuItem`), `PzOverlayBanner`, `showPzOverlayNotice`.
- **Feedback y transición:** `PzLoadingIndicator`, `PzSkeleton`, `PzSkeletonCard`, `PzStatusView` (`PzStatusKind`), `PzErrorState`, `PzBanner`, `showPzSnackBar`, `PzNotificationBadge`, `PzLinearProgress`, `PzThemeSelector`, `PzAnimatedVisibility`, `PzAnimatedStateSwitcher`.

### 7.5 Assets y evidencias visuales registradas

- **Imágenes (`AppAssets`, `lib/core/constants/app_assets.dart`):** `assets/images/gym_login_hero.jpg`, `assets/images/gym_access_hero.jpg`.
- **Fuentes (`assets/fonts/`):** `Manrope-Regular.ttf`, `Manrope-Medium.ttf`, `Manrope-SemiBold.ttf`, `Manrope-Bold.ttf`, `Manrope-ExtraBold.ttf`, `DMSans-Regular.ttf`, `DMSans-Medium.ttf`, `DMSans-SemiBold.ttf`, `DMSans-Bold.ttf` (con `LICENSE-Manrope-OFL.txt` y `LICENSE-DMSans-OFL.txt`).
- **Capturas de referencia aprobadas (emulador `Pixel_8`):**
  - Login aprobado: `docs/evidence/visual_refinement/final_login/` (`01_login_light.png`, `02_login_dark.png`, `03_login_help_sheet.png`, `04_login_privacy.png`, `05_login_prod.png`, `06_login_compact.png`).
  - Dashboard y navegación en claro/oscuro: `docs/evidence/visual_refinement/dashboard_contrast/` (`01_dashboard_light.png`–`07_notices_light.png`).
