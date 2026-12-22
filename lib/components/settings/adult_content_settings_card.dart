import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../services/app_settings_service.dart';
import '../../theme/theme.dart';
import 'settings_card.dart';
import 'settings_controls.dart';
import 'settings_tree.dart';

/// Card displaying the 18+ adult content toggle and optional granular sub-settings.
class AdultContentSettingsCard extends StatelessWidget {
  /// Whether to show the expandable tree of granular 18+ sub-options.
  final bool showSubOptions;

  /// Creates an adult content settings card.
  const AdultContentSettingsCard({super.key, this.showSubOptions = true});

  static final Listenable _adultSettingsListenable = Listenable.merge([
    AppSettingsService.displayAdultContent,
    AppSettingsService.includeAdultContentInSearch,
    AppSettingsService.displayAdultActivities,
    AppSettingsService.includeAdultContentInDiscover,
  ]);

  /// Builds the adult content settings card.
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: showSubOptions
          ? _adultSettingsListenable
          : AppSettingsService.displayAdultContent,
      builder: (context, _) {
        final displayAdult = AppSettingsService.displayAdultContent.value;
        return SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsSwitchRow(
                title: 'Show 18+ Content',
                subtitle: 'Enable adult anime and manga across the app',
                syncsWithAnilist: true,
                value: displayAdult,
                onChanged: (value) =>
                    unawaited(AppSettingsService.setDisplayAdultContent(value)),
              ),
              if (showSubOptions)
                AnimatedSize(
                  duration: kAnimFast,
                  curve: kCurveSymmetric,
                  alignment: Alignment.topCenter,
                  child: displayAdult
                      ? Column(
                          children: [
                            const SettingsTreeGap(height: 20.0, topInset: 4.0),
                            SettingsTreeSubSwitchRow(
                              title: 'Include in Search by Default',
                              subtitle:
                                  'Show 18+ results without toggling the Adult filter',
                              syncsWithAnilist: true,
                              value: AppSettingsService
                                  .includeAdultContentInSearch
                                  .value,
                              onChanged: (value) => unawaited(
                                AppSettingsService.setIncludeAdultContentInSearch(
                                  value,
                                ),
                              ),
                              isLast: false,
                            ),
                            const SettingsTreeGap(height: 12.0),
                            SettingsTreeSubSwitchRow(
                              title: "Show Others' 18+ Activities",
                              subtitle:
                                  "Show other users' adult updates in feeds and stories",
                              syncsWithAnilist: true,
                              value: AppSettingsService
                                  .displayAdultActivities
                                  .value,
                              onChanged: (value) => unawaited(
                                AppSettingsService.setDisplayAdultActivities(
                                  value,
                                ),
                              ),
                              isLast: false,
                            ),
                            const SettingsTreeGap(height: 12.0),
                            SettingsTreeSubSwitchRow(
                              title: 'Include in Discover & Top Charts',
                              subtitle:
                                  'Allow 18+ media in Home Discover and Top Charts',
                              value: AppSettingsService
                                  .includeAdultContentInDiscover
                                  .value,
                              onChanged: (value) => unawaited(
                                AppSettingsService.setIncludeAdultContentInDiscover(
                                  value,
                                ),
                              ),
                              isLast: true,
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        );
      },
    );
  }
}
