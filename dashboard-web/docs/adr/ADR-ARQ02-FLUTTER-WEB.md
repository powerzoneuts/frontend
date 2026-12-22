# ADR-ARQ02: Dashboard web en Flutter Web dentro del monorepo frontend

- **Estado:** Actualizado y consolidado (Fase 08-A Frontend)
- **Fecha:** 21 de diciembre de 2026
- **Contexto:** Inicialmente el dashboard web se creó en un repositorio independiente (`D:\power_zone_frontend\dashboard-web`, commits `214db4f` y `3e88e24`). Por decisión arquitectónica posterior, se consolidó dentro del repositorio oficial `https://github.com/powerzoneuts/frontend.git` bajo la carpeta `dashboard-web/` preservando íntegramente el historial Git de ambos proyectos mediante `git subtree` sin `--squash`.

## Decisión

Mantener la **app móvil del estudiante** en la raíz (`./`) y el **dashboard web de entrenadores y administradores** en `./dashboard-web/` dentro del mismo repositorio Git, conservando:

- `pubspec.yaml`, `pubspec.lock`, dependencias, pruebas y builds **totalmente independientes**.
- Cero repositorios `.git` anidados.
- Historial completo preservado (`0039c30` móvil + `3e88e24` web).

## Razones

1. Consistencia total de lenguaje (`Dart`), arquitectura (`Riverpod` / `GoRouter`) y tokens de diseño entre móvil y web.
2. Independencia de despliegue, targets y ciclo de vida (el repo móvil permanece intacto y de solo lectura durante Fase 08).
3. Capacidad de migrar DTOs y enums a un paquete Dart compartido en una iteración posterior sin acoplar rutas locales de Windows.

## Tradeoffs y mitigaciones

- **Carga inicial web:** se evita añadir librerías pesadas innecesarias y se usan `CustomPainter`/widgets nativos.
- **Almacenamiento de sesión web:** distinto a `FlutterSecureStorage` en Android; en `F08-B` se integrará `supabase_flutter` con PKCE y revisión de riesgos XSS/expiración.
- **Tablas y accesibilidad:** todas las tablas emplean `SingleChildScrollView(scrollDirection: Axis.horizontal)` y navegación lateral colapsable en `< 920 px`.
