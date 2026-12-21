# Busvanta

Open project.godot with Godot 4.5.1 stable. The default language is English. Select Settings and the current language to change it. Play opens the five games. Each game begins at level one and unlocks its next level on completion. Level opens a ten-island page for the most recently selected mode in the session.

* Bus Jam releases the bus indicated by the player when its arrow points towards a clear lane. Use the three bays to serve the queue from the left.
* Passenger Match lets either of the two front groups board.
* City Traffic closes a different row on each move.
* Passenger Sort moves the last passenger of one ferry onto an empty deck or behind a passenger of the same colour. Fill four ferries. Undo is free.
* Bus Pairs reveals two garages at a time. Match eight pairs.

Daily rotates through the 300 dispatch puzzles. Station spends coins on 40 individual placements in four sets. Shop changes the side stripe. All rewards are local. No network SDK or music.

## Reproduce

Use Linux, the official Godot 4.5.1 Android templates, OpenJDK 21, Android SDK platform 35, build-tools 35.0.0 and platform-tools. Configure the Android and Java paths and your own debug key via editor settings. Put aapt, zipalign and apksigner on PATH. Run bash build.sh with an absolute APK destination. The validation runner writes /tmp/validation.json. Tests use temporary data. Do not point the synthetic test runner at a live profile.

 
## Scope of this build

Developer evaluation only. The signed debug template uses min API 24 and target API 35. Launch, hardware frame rate, safe areas, page-size behaviour at runtime, app updates and Huawei-specific behaviour need physical tests. Profiling is important on the detailed map. Do not use this key to publish. The project does not contain a production key, Huawei Ads, production consent flows, analytics or final store listings.

Five games use shared code and procedural models. The 300 main levels are variations of a four-row puzzle, with different lane populations, queues, traffic rules and repeating landmarks. The other 40 are 20 sorting and 20 memory layouts. There are not 340 individual city models. Ten plaza motifs include the fountain. The 40 placements are not 40 different functional building types. No complete eight-city campaign, full fleet of 25 distinct vehicles, premium shop economy or professional audio pass. Manual review of all six languages, full RTL behaviour, difficulty and player testing remain open.

For commercial release, verify package and trademark availability, current AppGallery and other store rules, age and regional disclosures, API targets, and current Huawei Ads Kit support. Register the app and release certificate, configure approved banner and interstitial IDs outside source, integrate the official SDK with lifecycle and consent handling, configure category restrictions, and test offline failures and frequency limits. No production IDs have been supplied. No listing or ad placement was published.

## 0.5.0
From level 2 in the three dispatch modes, consecutive moves that board at least one group earn a first-clear bonus. The longest streak pays 15 coins per extra move up to 75. Undo restores both counters. Replays cannot collect another payout. From level 5 the small roof dots show capacity. The two boarding frames in Passenger Match follow the eligible groups.

## Source of record
Use https://github.com/mhmmad444410aa-ai/Busvanta on branch main for future updates. Keep signing keys and local export credentials outside the repository.

## 0.6.0
The three dispatch modes use horizontal lanes, angled bays and independent rear exits. Rear buses leave towards the bottom of the screen, then follow the small yellow turn marker. The active red row still overrides dispatch in City Traffic. Saved wins and purchases retain their keys. Deterministic puzzle sequences can differ from 0.5.0 because the rear row has new legal moves.

Run Godot with --headless --script clearance.gd to check bus footprints. The editor-only arguments -- inspect yard capture all three layouts. The arguments -- inspect demo play the first two solution moves.

## 0.7.0
Passenger Sort supports two taps or a drag between ferries. A gold ring marks the rider to move, mint chevrons mark legal destinations, and Undo restores the previous manifest. Bus Pairs uses numbered shutters and green match plates. The numbers identify locations rather than hidden colours. In the editor, use -- inspect allseven to capture all five modes and -- inspect testplay to run the ferry and garage animation sequence.

## 0.8.0
During an active dispatch, tap another available bus to queue it. Tap it again to cancel or tap a different available bus to replace it. The turquoise outline shows the pending move. The queue lasts one move and resets before deadlock or victory. Garage shutters have position numbers, and revealed buses have matching route letters. The three-star attempt target in Pairs is 14. Use the editor argument -- inspect review8 in a fresh isolated user data directory to exercise the real-time queue and reward sequence.

## 0.9.0
All five modes use the gold five-point reward shader. The map tracks stars per page. Dispatch yards mix six vehicle bodies independently of paint, including a compact retro shuttle and a panoramic coach. Pair identifiers remain deterministic. Passenger accessories and idle gestures are keyed by style. Use -- inspect reel9 with a clean, isolated editor profile to record a transfer, the last dispatch of the first puzzle, its reward and the next unlocked island.

## Signed Android updates

[Signed APK and matching source for 0.9.0](https://github.com/mhmmad444410aa-ai/Busvanta/releases/tag/v0.9.0)

Develop on main. Keep com.mhmmad.busvanta and increment version/code beyond 9 in export_presets.cfg before distributing an update. Keep a secure offline backup of the original PKCS12 and store its password separately. Keep both outside the project. Supply GODOT_ANDROID_KEYSTORE_RELEASE_PATH and GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD via the build environment, then run:

    bash build.sh /tmp/Busvanta-release.apk release

The release check verifies the signing certificate against 0.9.0. Do not distribute output if any check fails. Test an upgrade over the signed APK on Android and check saved progress before publishing.
