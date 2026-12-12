# Contributing

Keep changes focused on a user-visible improvement, a demonstrated defect or a concrete maintenance need. Explain the problem, changed behavior and how it was checked.

## Code

- Production code is Kotlin; the UI uses Jetpack Compose and immutable state.
- Keep sockets, files and Android services out of composables. Preserve explicit ownership and cancellation of sessions and players.
- Use direct dependencies where possible. Add an interface or module when a real second implementation or platform needs it.
- Do not introduce a DI framework, generic repository hierarchy or one-use-case-per-method structure just to add layers.
- Format with `./gradlew spotlessApply`. Keep comments for constraints and non-obvious decisions, rather than a narration of each statement.
- Preserve protocol validation, bounded reads, route binding, atomic downloads and same-recorder credential matching.

## Validation

Run the affected tests while developing. Before submitting a change:

```sh
./gradlew spotlessCheck :app:testDebugUnitTest :app:lintDebug :app:lintRelease :app:assembleDebug :app:assembleRelease
```

Run `./gradlew :app:connectedDebugAndroidTest` on an emulator for changes to UI, lifecycle, permissions, FileProvider or playback. These tests use loopback sockets and synthetic media; they do not connect to a car.

Keep the MVP suite small: authentication, live playback, archive download, file integrity, offline playback/sharing and cancellation. Add a test for a reproduced bug or a new user-visible behavior with a meaningful failure risk; prefer extending an existing scenario when it covers the same behavior. Do not add tests solely for getters, text changes, layout details or every combination of helper flags. Remove duplicates, obsolete fixtures and tests when the behavior they protect is removed.

Hardware results should identify the recorder model, firmware and tested function. Never infer support for a family from one unit. A simulated response or successful build does not replace a hardware check.

## Issues and private data

Include the MazLens version, Android version, recorder model/firmware, steps and visible error. Raw diagnostic reports may contain passwords, tokens, device identifiers and recording names. Do not attach them to public issues. Remove private values before sharing a minimal example.

Keep signing keys, APKs, build outputs, personal recordings, device reports and third-party app binaries out of Git. Test fixtures must be synthetic or redistributable with a documented origin. The checked-in video fixture is synthetic; its regeneration command is documented in `THIRD_PARTY_NOTICES.md`.

## Releases

Use stable semantic versions for public MazLens releases. Increase Android's `versionCode` for every distributed update, even if the visible version numbering changes. Never commit signing credentials.

1. Update `versionName`, `versionCode` and the README version. Write the public release body in `.github/release-notes/<version>.md`; distinguish software validation from hardware results.
2. Push the changes to `main`, wait for Android CI, then push a `v<version>` tag at that commit. The Release workflow checks that the tag belongs to `main`, validates APK metadata and runs the same checks as CI.
3. Review the tagged commit and successful build, then approve the `release` environment deployment in GitHub Actions. A fresh job signs the unsigned artifact without checking out or running project code, verifies the existing signing certificate and increasing version code, and publishes the APK and checksum after checking uploaded assets.

Repository administrators must configure the `release` environment with an owner reviewer, admin bypass disabled and deployment restricted to `v*` tags. Self-approval is allowed for a solo maintainer. Store the existing PKCS12 key as `ANDROID_KEYSTORE_BASE64` and its password as `ANDROID_KEYSTORE_PASSWORD` in that environment, not repository-wide secrets. Base64 is transport encoding, not encryption. Keep an independently recoverable key/password backup outside GitHub. Restrict version-tag creation and changes to administrators; pin Actions to reviewed commit hashes.

To retry a failed run, use **Run workflow** on the existing version tag. Published releases and assets are never overwritten. If a failed upload leaves an incomplete draft, inspect and remove that draft explicitly before retrying; do not move a released tag or generate a replacement signing key.
