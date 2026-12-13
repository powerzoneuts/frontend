import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/features/design_preview/presentation/design_preview_view_model.dart';
import 'package:uts_powerzone/features/design_preview/presentation/widgets/catalog_feedback_nav_section.dart';
import 'package:uts_powerzone/features/design_preview/presentation/widgets/catalog_forms_and_cards_section.dart';
import 'package:uts_powerzone/features/design_preview/presentation/widgets/catalog_foundations_section.dart';
import 'package:uts_powerzone/features/design_preview/presentation/widgets/catalog_glass_and_buttons_section.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Catalogo interactivo del sistema de diseno PowerZone Design System (Fase 01).
///
/// Herramienta interna de desarrollo restringida en el flavor PROD cuando
/// `enableDesignPreview` esta deshabilitado.
class DesignPreviewScreen extends ConsumerWidget {
  const DesignPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignPreviewState state = ref.watch(designPreviewViewModelProvider);
    final DesignPreviewViewModel vm = ref.read(
      designPreviewViewModelProvider.notifier,
    );

    final DesignCatalogCategory category = state.selectedCategory;
    final bool showAll = category == DesignCatalogCategory.all;
    final bool showFoundations =
        showAll || category == DesignCatalogCategory.foundations;
    final bool showGlass = showAll || category == DesignCatalogCategory.glass;
    final bool showButtons =
        showAll || category == DesignCatalogCategory.buttons;
    final bool showForms = showAll || category == DesignCatalogCategory.forms;
    final bool showCards = showAll || category == DesignCatalogCategory.cards;
    final bool showFeedback =
        showAll || category == DesignCatalogCategory.feedback;
    final bool showNavigation =
        showAll || category == DesignCatalogCategory.navigation;

    return PzScaffold(
      scrollable: true,
      extendBody: true,
      appBar: PzTopBar(
        title: l10n.previewScreenTitle,
        useGlass: true,
        actions: <Widget>[
          PzContextMenuButton<DesignCatalogCategory>(
            tooltip: 'Saltar a sección',
            onSelected: vm.selectCategory,
            items: DesignCatalogCategory.values
                .map(
                  (DesignCatalogCategory item) =>
                      PzContextMenuItem<DesignCatalogCategory>(
                        value: item,
                        label: item.label,
                        icon: Icons.layers_outlined,
                      ),
                )
                .toList(growable: false),
          ),
        ],
      ),
      bottomNavigationBar: PzFloatingBottomNav(
        destinations: PzFloatingBottomNav.studentDestinations(noticesBadge: 3),
        selectedIndex: state.selectedNavIndex,
        onDestinationSelected: (int index) {
          vm.setNavIndex(index);
          final String tabName =
              PzFloatingBottomNav.studentDestinations()[index].label;
          showPzSnackBar(
            context,
            message: 'Pestaña "$tabName" seleccionada (simulación visual).',
          );
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PzBanner(
            kind: PzStatusKind.info,
            title: l10n.previewTechnicalBannerTitle,
            message: l10n.previewTechnicalBannerBody,
          ),
          const SizedBox(height: AppSpacing.s16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: DesignCatalogCategory.values
                  .map(
                    (DesignCatalogCategory item) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.s8),
                      child: PzFilterChip(
                        label: item.label,
                        selected: state.selectedCategory == item,
                        onSelected: () => vm.selectCategory(item),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          if (showFoundations) ...<Widget>[
            const CatalogFoundationsSection(),
            const SizedBox(height: AppSpacing.sectionGap),
          ],
          if (showGlass || showButtons) ...<Widget>[
            CatalogGlassAndButtonsSection(
              showGlass: showGlass,
              showButtons: showButtons,
            ),
            const SizedBox(height: AppSpacing.sectionGap),
          ],
          if (showForms || showCards) ...<Widget>[
            CatalogFormsAndCardsSection(
              showForms: showForms,
              showCards: showCards,
            ),
            const SizedBox(height: AppSpacing.sectionGap),
          ],
          if (showFeedback || showNavigation) ...<Widget>[
            CatalogFeedbackAndNavSection(
              showFeedback: showFeedback,
              showNavigation: showNavigation,
            ),
            const SizedBox(height: AppSpacing.s24),
          ],
          // Espacio extra inferior para evitar que la barra flotante cubra el ultimo boton.
          const SizedBox(height: 84),
        ],
      ),
    );
  }
}
