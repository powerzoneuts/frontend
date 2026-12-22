# ADR-ARQ02: Dashboard web independiente en Flutter Web

- **Estado:** Aceptado (Fase 08-A Frontend)
- **Fecha:** 21 de diciembre de 2026
- **Contexto:** El sistema UTS POWER ZONE requiere un dashboard operativo para entrenadores y administradores separado de la app móvil del estudiante (`D:\power_zone_frontend\frontend`, commit de referencia `0039c30`).

## Decisión

Implementar el dashboard web como un proyecto independiente en `D:\power_zone_frontend\dashboard-web` (`uts_powerzone_dashboard`) utilizando **Flutter Web + Dart + Riverpod + GoRouter**, compartiendo el estándar visual **Premium Fitness Liquid Glass v1.0** y manteniendo la misma arquitectura **Feature-First + Clean Architecture + MVVM**.

## Razones

1. Consistencia total de lenguaje (`Dart`), arquitectura (`Riverpod` / `GoRouter`) y tokens de diseño entre móvil y web.
2. Independencia de despliegue, targets y ciclo de vida (el repo móvil permanece intacto y de solo lectura durante Fase 08).
3. Capacidad de migrar DTOs y enums a un paquete Dart compartido en una iteración posterior sin acoplar rutas locales de Windows.

## Tradeoffs y mitigaciones

- **Carga inicial web:** se evita añadir librerías pesadas innecesarias y se usan `CustomPainter`/widgets nativos.
- **Almacenamiento de sesión web:** distinto a `FlutterSecureStorage` en Android; en `F08-B` se integrará `supabase_flutter` con PKCE y revisión de riesgos XSS/expiración.
- **Tablas y accesibilidad:** todas las tablas emplean `SingleChildScrollView(scrollDirection: Axis.horizontal)` y navegación lateral colapsable en `< 920 px`.
