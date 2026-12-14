import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/user/user.dart';

void main() {
  group('SocialUser & SocialMathUtils', () {
    test(
      'computeUpdatedFollowCounts adjusts following on own profile and clamps at 0',
      () {
        final selfFollow = SocialMathUtils.computeUpdatedFollowCounts(
          currentFollowers: 10,
          currentFollowing: 5,
          nowFollowing: true,
          isViewingOwnProfile: true,
        );
        expect(selfFollow.followersCount, 10);
        expect(selfFollow.followingCount, 6);

        final selfUnfollow = SocialMathUtils.computeUpdatedFollowCounts(
          currentFollowers: 10,
          currentFollowing: 5,
          nowFollowing: false,
          isViewingOwnProfile: true,
        );
        expect(selfUnfollow.followersCount, 10);
        expect(selfUnfollow.followingCount, 4);

        final selfClamped = SocialMathUtils.computeUpdatedFollowCounts(
          currentFollowers: 0,
          currentFollowing: 0,
          nowFollowing: false,
          isViewingOwnProfile: true,
        );
        expect(selfClamped.followingCount, 0);

        final otherProfile = SocialMathUtils.computeUpdatedFollowCounts(
          currentFollowers: 10,
          currentFollowing: 5,
          nowFollowing: true,
          isViewingOwnProfile: false,
        );
        expect(otherProfile.followingCount, 5);
        expect(otherProfile.followersCount, 10);
      },
    );

    test(
      'filterUsersByQuery handles whitespace, case-insensitivity, and misses',
      () {
        const list = [
          SocialUser(id: 1, name: 'OnePieceFan'),
          SocialUser(id: 2, name: 'LuffyDMonkey'),
          SocialUser(id: 3, name: 'ZoroSwordsman'),
        ];

        expect(SocialMathUtils.filterUsersByQuery(list, ''), list);
        expect(SocialMathUtils.filterUsersByQuery(list, '   '), list);

        final matches = SocialMathUtils.filterUsersByQuery(list, 'piece');
        expect(matches.length, 1);
        expect(matches.single.name, 'OnePieceFan');

        final upperMatches = SocialMathUtils.filterUsersByQuery(list, 'LUFFY');
        expect(upperMatches.length, 1);
        expect(upperMatches.single.name, 'LuffyDMonkey');

        expect(
          SocialMathUtils.filterUsersByQuery(list, 'nonexistent'),
          isEmpty,
        );
      },
    );
  });
}
