import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/shared/widgets/feedback/pz_feedback.dart';

/// Categorias navegables del catalogo PowerZone Design System.
enum DesignCatalogCategory {
  all('Todo'),
  foundations('Fundamentos'),
  glass('Liquid Glass'),
  buttons('Botones'),
  forms('Formularios'),
  cards('Tarjetas'),
  feedback('Feedback'),
  navigation('Navegación');

  const DesignCatalogCategory(this.label);
  final String label;
}

/// Descriptor de un token cromatico de Hatchable para visualizacion tecnica.
@immutable
class PaletteSwatchItem {
  const PaletteSwatchItem({
    required this.name,
    required this.hex,
    required this.color,
    required this.useLightText,
  });

  final String name;
  final String hex;
  final Color color;
  final bool useLightText;
}

/// Estado interactivo del catalogo PowerZone Design System (Fase 01).
@immutable
class DesignPreviewState {
  const DesignPreviewState({
    this.selectedCategory = DesignCatalogCategory.all,
    this.isSimulatingLoading = false,
    this.showDemoError = false,
    this.highContrastGlass = false,
    this.selectedNavIndex = 0,
    this.selectedSegment = 'mañana',
    this.selectedDropdown = 'general',
    this.checkboxValue = true,
    this.switchValue = true,
    this.radioValue = 'opcion_a',
    this.sliderValue = 65,
    this.selectedDate,
    this.selectedChips = const <String>{'Fuerza'},
    this.showFieldValidationError = false,
    this.controlsDisabled = false,
    this.showAnimatedBanner = true,
    this.activeStatusKind = PzStatusKind.info,
  });

  final DesignCatalogCategory selectedCategory;
  final bool isSimulatingLoading;
  final bool showDemoError;
  final bool highContrastGlass;
  final int selectedNavIndex;
  final String selectedSegment;
  final String selectedDropdown;
  final bool checkboxValue;
  final bool switchValue;
  final String radioValue;
  final double sliderValue;
  final DateTime? selectedDate;
  final Set<String> selectedChips;
  final bool showFieldValidationError;
  final bool controlsDisabled;
  final bool showAnimatedBanner;
  final PzStatusKind activeStatusKind;

  DesignPreviewState copyWith({
    DesignCatalogCategory? selectedCategory,
    bool? isSimulatingLoading,
    bool? showDemoError,
    bool? highContrastGlass,
    int? selectedNavIndex,
    String? selectedSegment,
    String? selectedDropdown,
    bool? checkboxValue,
    bool? switchValue,
    String? radioValue,
    double? sliderValue,
    DateTime? selectedDate,
    Set<String>? selectedChips,
    bool? showFieldValidationError,
    bool? controlsDisabled,
    bool? showAnimatedBanner,
    PzStatusKind? activeStatusKind,
  }) {
    return DesignPreviewState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isSimulatingLoading: isSimulatingLoading ?? this.isSimulatingLoading,
      showDemoError: showDemoError ?? this.showDemoError,
      highContrastGlass: highContrastGlass ?? this.highContrastGlass,
      selectedNavIndex: selectedNavIndex ?? this.selectedNavIndex,
      selectedSegment: selectedSegment ?? this.selectedSegment,
      selectedDropdown: selectedDropdown ?? this.selectedDropdown,
      checkboxValue: checkboxValue ?? this.checkboxValue,
      switchValue: switchValue ?? this.switchValue,
      radioValue: radioValue ?? this.radioValue,
      sliderValue: sliderValue ?? this.sliderValue,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedChips: selectedChips ?? this.selectedChips,
      showFieldValidationError:
          showFieldValidationError ?? this.showFieldValidationError,
      controlsDisabled: controlsDisabled ?? this.controlsDisabled,
      showAnimatedBanner: showAnimatedBanner ?? this.showAnimatedBanner,
      activeStatusKind: activeStatusKind ?? this.activeStatusKind,
    );
  }
}

/// ViewModel del catalogo interactivo PowerZone Design System.
class DesignPreviewViewModel extends Notifier<DesignPreviewState> {
  @override
  DesignPreviewState build() => const DesignPreviewState();

  void selectCategory(DesignCatalogCategory category) {
    state = state.copyWith(selectedCategory: category);
  }

  void toggleLoading() {
    state = state.copyWith(isSimulatingLoading: !state.isSimulatingLoading);
  }

  void toggleError() {
    state = state.copyWith(showDemoError: !state.showDemoError);
  }

  void clearError() {
    state = state.copyWith(showDemoError: false);
  }

  void setHighContrastGlass(bool value) {
    state = state.copyWith(highContrastGlass: value);
  }

  void setNavIndex(int index) {
    state = state.copyWith(selectedNavIndex: index);
  }

  void setSegment(String value) {
    state = state.copyWith(selectedSegment: value);
  }

  void setDropdown(String value) {
    state = state.copyWith(selectedDropdown: value);
  }

  void setCheckbox(bool value) {
    state = state.copyWith(checkboxValue: value);
  }

  void setSwitch(bool value) {
    state = state.copyWith(switchValue: value);
  }

  void setRadio(String value) {
    state = state.copyWith(radioValue: value);
  }

  void setSlider(double value) {
    state = state.copyWith(sliderValue: value);
  }

  void setDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void toggleChip(String label) {
    final Set<String> updated = Set<String>.from(state.selectedChips);
    if (!updated.add(label)) {
      updated.remove(label);
    }
    state = state.copyWith(selectedChips: updated);
  }

  void setFieldValidationError(bool value) {
    state = state.copyWith(showFieldValidationError: value);
  }

  void setControlsDisabled(bool value) {
    state = state.copyWith(controlsDisabled: value);
  }

  void toggleAnimatedBanner() {
    state = state.copyWith(showAnimatedBanner: !state.showAnimatedBanner);
  }

  void setStatusKind(PzStatusKind kind) {
    state = state.copyWith(activeStatusKind: kind);
  }

  static List<PaletteSwatchItem> buildPaletteItems({
    required String forestLabel,
    required String forestSecondaryLabel,
    required String wineLabel,
    required String creamLabel,
    required String nightLabel,
    required String digitalBlueLabel,
    required String smokeWhiteLabel,
    required String successLabel,
    required String errorLabel,
    required String inkLabel,
    required String mutedLabel,
    required String borderLabel,
  }) {
    return <PaletteSwatchItem>[
      PaletteSwatchItem(
        name: forestLabel,
        hex: '#173F35',
        color: AppPalette.forest,
        useLightText: true,
      ),
      PaletteSwatchItem(
        name: forestSecondaryLabel,
        hex: '#24584A',
        color: AppPalette.forestSecondary,
        useLightText: true,
      ),
      PaletteSwatchItem(
        name: wineLabel,
        hex: '#6B2438',
        color: AppPalette.wine,
        useLightText: true,
      ),
      PaletteSwatchItem(
        name: creamLabel,
        hex: '#F1E7D2',
        color: AppPalette.cream,
        useLightText: false,
      ),
      PaletteSwatchItem(
        name: nightLabel,
        hex: '#0D2230',
        color: AppPalette.night,
        useLightText: true,
      ),
      PaletteSwatchItem(
        name: digitalBlueLabel,
        hex: '#4EA6D8',
        color: AppPalette.digitalBlue,
        useLightText: false,
      ),
      PaletteSwatchItem(
        name: smokeWhiteLabel,
        hex: '#F7F8F4',
        color: AppPalette.smokeWhite,
        useLightText: false,
      ),
      PaletteSwatchItem(
        name: successLabel,
        hex: '#23845D',
        color: AppPalette.success,
        useLightText: true,
      ),
      PaletteSwatchItem(
        name: errorLabel,
        hex: '#B54736',
        color: AppPalette.error,
        useLightText: true,
      ),
      PaletteSwatchItem(
        name: inkLabel,
        hex: '#152720',
        color: AppPalette.ink,
        useLightText: true,
      ),
      PaletteSwatchItem(
        name: mutedLabel,
        hex: '#66756E',
        color: AppPalette.muted,
        useLightText: true,
      ),
      PaletteSwatchItem(
        name: borderLabel,
        hex: '#DCE4DC',
        color: AppPalette.border,
        useLightText: false,
      ),
    ];
  }
}

final NotifierProvider<DesignPreviewViewModel, DesignPreviewState>
designPreviewViewModelProvider =
    NotifierProvider<DesignPreviewViewModel, DesignPreviewState>(
      DesignPreviewViewModel.new,
    );
