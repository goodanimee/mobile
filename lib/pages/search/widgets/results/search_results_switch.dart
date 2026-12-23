import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import 'character_results_list.dart';
import 'search_results_list.dart';
import 'staff_results_list.dart';
import 'studio_results_list.dart';
import 'user_results_list.dart';

/// Selects and renders the search results list for the active [searchType].
class SearchResultsSwitch extends StatelessWidget {
  /// Active search category identifier.
  final String searchType;

  /// Studio search results.
  final List<Studio> studioResults;

  /// Character search results.
  final List<Character> characterResults;

  /// Staff search results.
  final List<Staff> staffResults;

  /// User search results.
  final List<SocialUser> userResults;

  /// Media search results.
  final List<MediaMin> mediaResults;

  /// Whether a primary search request is in progress.
  final bool isSearching;

  /// Whether a paginated load-more request is in progress.
  final bool isSearchingMore;

  /// Optional error message displayed for failed searches.
  final String? searchError;

  /// Retry callback invoked from error views.
  final VoidCallback onRetry;

  /// Authenticated viewer ID used by [UserResultsList].
  final int? viewerId;

  /// Optional entity selection callback used by embedded pickers.
  final ValueChanged<String>? onSelectEntityUrl;

  /// Creates a [SearchResultsSwitch].
  const SearchResultsSwitch({
    super.key,
    required this.searchType,
    required this.studioResults,
    required this.characterResults,
    required this.staffResults,
    required this.userResults,
    required this.mediaResults,
    required this.isSearching,
    required this.isSearchingMore,
    required this.searchError,
    required this.onRetry,
    required this.viewerId,
    this.onSelectEntityUrl,
  });

  /// Builds the results list matching [searchType].
  @override
  Widget build(BuildContext context) {
    return switch (searchType) {
      'STUDIO' => StudioResultsList(
        studioResults: studioResults,
        isSearching: isSearching,
        isSearchingMore: isSearchingMore,
        searchError: searchError,
        onRetry: onRetry,
        onSelectEntityUrl: onSelectEntityUrl,
      ),
      'CHARACTER' => CharacterResultsList(
        characterResults: characterResults,
        isSearching: isSearching,
        isSearchingMore: isSearchingMore,
        searchError: searchError,
        onRetry: onRetry,
        onSelectEntityUrl: onSelectEntityUrl,
      ),
      'STAFF' => StaffResultsList(
        staffResults: staffResults,
        isSearching: isSearching,
        isSearchingMore: isSearchingMore,
        searchError: searchError,
        onRetry: onRetry,
        onSelectEntityUrl: onSelectEntityUrl,
      ),
      'USER' => UserResultsList(
        userResults: userResults,
        isSearching: isSearching,
        isSearchingMore: isSearchingMore,
        searchError: searchError,
        onRetry: onRetry,
        viewerId: viewerId,
        onUserTap: onSelectEntityUrl != null
            ? (user) {
                final slug = user.name.isNotEmpty
                    ? Uri.encodeComponent(user.name)
                    : '${user.id}';
                onSelectEntityUrl!('https://anilist.co/user/$slug');
              }
            : null,
      ),
      _ => SearchResultsList(
        mediaResults: mediaResults,
        isSearching: isSearching,
        isSearchingMore: isSearchingMore,
        searchError: searchError,
        onRetry: onRetry,
        onSelectEntityUrl: onSelectEntityUrl,
      ),
    };
  }
}
