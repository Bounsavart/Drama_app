# Dharma App — Point Collection System Progress

## Completed Items ✅

### Feature: Point Collection System
- **Dharma Reading**: 1 chapter (+20) and 100% completion (+50) awarded when the reader scrolls to end of a chapter (`Read_sgreen.dart`).
- **Chanting**: 108 cycles (+30) and daily chanting (+10) awarded on 108-multiple mala count (`ChantPage.dart`).
- **Dharma Listening**: 1 track (+15) and 100% completion (+30) awarded when an audio track completes (`ListenDharma.dart`).
- **Quiz**: Level 1 (+50), Level 2 (+100), Level 3 (+150) awarded on correct answer (`Quiz_Page.dart`).
- **Daily Login Streak**: +5 per day; +50 bonus at 7-day streak; +200 bonus at 30-day streak. Fires once per session at app entry (`MeditationScreen.dart`).

### Feature: Level Unlock & Rank
- Levels 1/2/3/4/5 unlock at 0 / 500 / 1000 / 2000 / 3500 points respectively.
- Ranks: Bronze (0–500), Silver (501–1500), Gold (1501–3000), Diamond (3001–5000), Master (5001+).
- Rank string and unlocked level are recomputed transactionally on every point-earning action.

### Feature: Popups & Widgets
- Points popup: SnackBar with `+N pts` shown for every awarded activity.
- Level unlock popup: AlertDialog "New Level Unlocked!" now fires **in addition to** streak bonus (previously they masked each other).
- Streak bonus popup: AlertDialog "7-Day Streak Bonus!" / "30-Day Streak Bonus!" with fire icon.
- **New**: `RankBadge` widget — reusable, color-coded chip (Bronze/Silver/Gold/Diamond/Master) with rank-specific icon.

### Feature: Profile Page
- Displays: total_pts, RankBadge, streak count, current_unlocked_level, and a progress bar to next level.
- Uses `StreamBuilder` on `user_profile/{uid}` so values update live after every reward.

### Feature: Leaderboard Page
- Real-time leaderboard using `StreamBuilder` on `user_profile.orderBy('total_pts', descending: true).snapshots()` — updates automatically when any user's points change (no manual refresh needed).
- **Top 3 podium**: #1 in center (larger card, gold, crown icon), #2 on left (silver), #3 on right (bronze).
- **Scrollable list** for rank #4 and below with avatar, name, tier label, rank number, and points.
- **Current user highlight**: row is light purple (`Color(0xFFB39DDB)`) with a `YOU` badge next to the name.
- **Always-visible "Your rank" card**: if the current user is outside the top 3, a pinned purple card at the bottom shows their live rank number, name, RankBadge, and points — no matter how far down they are.
- **Rank calculation**: computed from the sorted list index (`index + 1`) — the stored `rank` field is deliberately ignored so ranks never go stale between transactions.
- **Missing-field safety**: `photoUrl` empty → `Icons.person`; `name` missing → `Unknown User`; `total_pts` missing → treated as `0`; `uid` falls back to the Firestore document id.
- **Dark theme**: background `Color(0xFF24113F)`, cards `Color(0xFF321852)`, gold/silver/bronze accents.
- **RankBadge reused** — no duplicate widget created.
- Added as the 6th `BottomNavigationBarItem` ("Rank", `Icons.leaderboard_outlined`) in `MeditationScreen`.

### Bug Fixes
- `rank` field type mismatch: `UserProfileService.createProfile` was initialising `rank: 0` (int) while `ScoreService` writes rank as a String ("Bronze", etc.). Now initialises as `'Bronze'`; `UserProfileModel.rank` also switched to `String`.
- Daily login was only triggered when the Quiz tab was tapped. Now runs once per session at `MeditationScreen.initState` via a `_bootstrap()` sequence that also calls `ensureProfile` so the doc always exists before any transaction touches it.
- `ScoreNotifications` used `else` between streak bonus and level unlock — one masked the other when both fired on the same call. Now both dialogs fire.

## Created/Modified Files

### Created
- `lib/widgets/rank_badge.dart` → Reusable `RankBadge` widget with color-coded styling for each rank tier (Bronze, Silver, Gold, Diamond, Master). Supports a `compact` mode.
- `lib/pages/leaderboard_page.dart` → Full leaderboard screen with real-time podium, list, and pinned current-user row.
- `PROGRESS.md` → This file.

### Modified
- `lib/widgets/score_notifications.dart` → Streak bonus and level unlock dialogs are now independent (both fire when both trigger). Snackbar hardened with `hideCurrentSnackBar` and includes a star icon. Level-unlock and streak dialogs use themed icons.
- `lib/pages/ProfilePage.dart` → Refactored from a dense one-line layout into a readable widget tree; swaps the plain `Chip` for the new `RankBadge`; adds an icon and better copy to the level-progress card.
- `lib/Sgreen/MeditationScreen.dart` → New `_bootstrap()` runs on entry: ensures the profile document exists (via `UserProfileService.ensureProfile`), fetches current level, then triggers the daily-login streak check. Quiz tab no longer re-triggers `checkStreak`. Adds 6th BottomNavigationBar item "Rank" wired to `LeaderboardPage` (case 5 in `_buildBodyPage`).
- `lib/service/user_profile_service.dart` → `createProfile` now initialises `rank` as the String `'Bronze'` instead of int `0` so the field type matches what `ScoreService` writes on subsequent updates.
- `lib/Models/quiz_model.dart` → `UserProfileModel.rank` changed from `int` to `String` with default `'Bronze'`, matching the Firestore field type.

### Already In Place (untouched, verified working)
- `lib/service/score_service.dart` → `addPoints`, `checkStreak`, `awardDailyChant`, `checkLevelUnlock`, `getRank`, `_levelForPoints`; all transactional against `user_profile/{uid}`. All point rules already match the spec.
- `lib/pages/Read_Page.dart` → List page, opens `DharmaReadScreen`.
- `lib/Sgreen/Read_sgreen.dart` → Awards +70 (20 chapter + 50 completion) on scroll to end.
- `lib/pages/ChantPage.dart` → Awards +30 per 108 cycles and calls `awardDailyChant` (+10).
- `lib/pages/ListenDharma.dart` → Awards +45 (15 + 30) when audio completes.
- `lib/pages/Quiz_Page.dart` → Awards +50/+100/+150 per correct answer based on selected level.

## Remaining Tasks ⏳
- **Manual QA on device/emulator**: verify each reward triggers, snackbar appears, and dialogs stack correctly when both streak-bonus + level-unlock fire on the same day.
- **Firestore rules**: leaderboard requires authenticated users to **read all** documents in `user_profile` (not just their own). Recommended rule below — adjust if you need stricter privacy.
- **Accuracy tracking**: `accuracy` field on the profile is initialised to `0` but never updated. If needed, extend `Quiz_Page._finishQuizSession` to write the session accuracy to Firestore.
- **Migration for existing accounts**: any profile created before this change still has `rank: 0` (int). Consider a one-time migration or defensive coercion (the current `UserProfileModel.rank` reader uses `?.toString()`, which handles both types, so this is not urgent).
- **Optional: chapter-only reward path** — right now full chapters must be scrolled to end to award both +20 and +50 together. If the product wants "reading a chapter at all" to award +20 immediately and the +50 only on completion, split the call in `Read_sgreen.dart`.
- **Optional: rank change popup** — no dialog fires when the user crosses a rank boundary (e.g. Bronze → Silver). Add if desired.
- **Optional: leaderboard pagination** — currently fetches all users. For >~200 active users, add `.limit(100)` on the base query and merge the current user's document separately if not in the top 100.
- **Optional: privacy toggle** — let a user opt out of appearing on the leaderboard (`show_on_leaderboard: false`) and filter in the client (or via a rule).

## How the real-time listener works
`LeaderboardPage` opens a `StreamBuilder` on `FirebaseFirestore.instance.collection('user_profile').orderBy('total_pts', descending: true).snapshots()`. Firestore keeps a persistent listener open; whenever any user's `total_pts` changes (which happens transactionally inside `ScoreService.addPoints` / `checkStreak` / `awardDailyChant`), the server pushes a new `QuerySnapshot` to every open client, `StreamBuilder` rebuilds, `_LeaderEntry.fromDoc` re-numbers the list from the new sort order, and the podium + list + pinned "your rank" row all update in place — no pull-to-refresh, no navigation cycle needed.

## How the current user's ranking is calculated
Ranks are **derived from position in the sorted result**, never read from the `rank` field:
```dart
final entries = <_LeaderEntry>[];
for (var i = 0; i < docs.length; i++) {
  entries.add(_LeaderEntry.fromDoc(docs[i], i + 1));   // rank = i + 1
}
final myIndex = entries.indexWhere((e) => e.uid == myUid);
final myRank  = myIndex >= 0 ? entries[myIndex].rank : null;
```
Because the query is ordered by `total_pts desc`, index 0 is rank #1, and the current user's rank is always in sync with their live points — no stale `rank` field.

## How to test with multiple Firebase users
1. Sign in as User A on device/emulator 1, complete a few reward activities so `total_pts` climbs.
2. Sign in as User B on device/emulator 2 (or the web build), complete different activities.
3. Open the Rank tab on both devices — you should see both users, sorted by points.
4. Have User B earn more points; **both** devices should re-order live within ~1 second (the stream update).
5. Sign in as a brand-new user (User C, 0 pts) — the pinned "YOUR RANK" card should appear at the bottom.
6. Sign out and sign in as a top-3 user — the pinned card should NOT appear (they are already visible on the podium), and their podium avatar should still show the "YOU" indicator via the highlighted podium border (implicit — highlighting on podium is currently minimal; if you want a stronger "you" cue on the podium, add a `YOU` chip in `_podiumCard`).

## Firestore security rules (add or verify)
The leaderboard needs authenticated read access to the whole `user_profile` collection. Add to `firestore.rules`:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /user_profile/{uid} {
      // Anyone signed in can read the leaderboard.
      allow read: if request.auth != null;
      // Only the owner can create or modify their own profile.
      allow create, update: if request.auth != null && request.auth.uid == uid;
      allow delete: if false;
    }
  }
}
```
Deploy with `firebase deploy --only firestore:rules`.

## Firestore indexes
`orderBy('total_pts', descending: true)` on a single field uses Firestore's automatic single-field index — **no composite index required**. If you later add `.where(...)` filters combined with this order, Firestore will prompt you with a direct link to create the composite index.

## Resume Prompt (If context window runs out)

```
I'm continuing work on a Flutter Dharma app (Firebase Auth + Firestore) at C:\flutter_dharma.

The point collection system is already wired end-to-end:
- ScoreService (lib/service/score_service.dart) handles addPoints / checkStreak / awardDailyChant / checkLevelUnlock / getRank via Firestore transactions on collection user_profile, doc {uid}.
- Pages that award points: Read_sgreen.dart (+70 on scroll-to-end), ChantPage.dart (+30 per 108 cycles + awardDailyChant), ListenDharma.dart (+45 on audio complete), Quiz_Page.dart (+50/100/150 per level on correct answer).
- Streak: MeditationScreen._bootstrap() runs checkStreak once per session at entry after ensureProfile.
- Popups: lib/widgets/score_notifications.dart (SnackBar for pts, AlertDialog for streak bonus AND for level unlock — both can fire).
- RankBadge widget: lib/widgets/rank_badge.dart (Bronze/Silver/Gold/Diamond/Master, color-coded).
- ProfilePage displays total_pts, RankBadge, streak, unlocked level, progress bar to next level.

Leaderboard is also live: lib/pages/leaderboard_page.dart uses StreamBuilder on user_profile.orderBy('total_pts', descending: true).snapshots(), shows a top-3 podium (gold/silver/bronze), scrollable list for #4+, highlights the current user with Color(0xFFB39DDB) + a "YOU" badge, and always pins a "YOUR RANK" card at the bottom when the user is outside the podium. Reachable via the 6th BottomNavigationBar tab "Rank" (case 5 in MeditationScreen._buildBodyPage). Ranks are computed from sorted index, not the stored rank field.

Please continue with the "Remaining Tasks" section of PROGRESS.md:
1. Deploy Firestore security rules that allow authenticated read on user_profile (rule text is in PROGRESS.md).
2. Add rank-change popup when getRank crosses a boundary (compare oldRank vs newRank in ScoreService.addPoints and surface via ScoreUpdate).
3. Wire quiz accuracy into Firestore user_profile.accuracy at the end of Quiz_Page._finishQuizSession.
4. If active user count grows above ~200, add .limit(100) to the leaderboard query and merge the current user's doc when they're outside the top 100.

Start by reading PROGRESS.md, then lib/pages/leaderboard_page.dart, lib/service/score_service.dart, and lib/widgets/score_notifications.dart to see the current shape.
```
