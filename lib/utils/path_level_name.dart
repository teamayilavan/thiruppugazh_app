import '../l10n/app_localizations.dart';
import '../services/learning_path_service.dart';

/// The name of a level of the Learning path, with "Part n" only when its
/// group has more than one level.
String pathLevelName(AppLocalizations l10n, PathLevel level) {
  final name = switch (level.group) {
    PathGroup.vinayagar => l10n.learnGroupVinayagar,
    PathGroup.fourLines => l10n.learnGroupFourLines,
    PathGroup.arupadai => l10n.learnGroupArupadai,
    PathGroup.panchaBootha => l10n.learnGroupPanchaBootha,
    PathGroup.sthalam => l10n.learnGroupSthalam,
    PathGroup.pothu => l10n.learnGroupPothu,
  };
  return level.parts > 1 ? l10n.learnGroupPart(name, level.part) : name;
}
