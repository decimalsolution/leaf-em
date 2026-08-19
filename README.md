# Leaf Em

<!-- repo-hygiene: reposhuttle-standard -->

**Flutter mobile client for the Leafem platform.**

## Overview

Flutter mobile client for the Leafem platform.

This README records the repository's purpose, verified local workflow, major technology choices, and maintenance status so the project can be understood without first reverse-engineering the source tree.

## Highlights

- Implementation centered on Dart
- Source and supporting project assets kept together for reproducibility

## Tech stack

Dart, Flutter/Dart

## Quick start

```bash
flutter pub get
flutter run
```

## Configuration

No repository-specific configuration file is required for the basic workflow documented above.

## Project structure

```text
lib/  # shared library code
assets/  # images, fonts, and other project assets
test/  # automated tests
android/  # Android platform project
ios/  # iOS platform project
```

## Repository status

This repository is maintained as a project reference and portfolio artifact.

## Development

Before submitting a change, run the project's available build or execution workflow and verify the affected behavior manually.
Keep changes focused, avoid committing generated artifacts unless the project already tracks them, and update this README whenever setup or behavior changes.

## Security and configuration hygiene

Keep secrets in local environment variables or an ignored `.env` file. Never commit API keys, access tokens, private keys, production database URLs, or customer data. If a credential is committed, revoke and rotate it; deleting the file in a later commit does not remove it from Git history.

## Contributing

Open an issue or provide context before making a large change. Prefer small pull requests with a clear purpose, verification notes, and screenshots for visible UI changes.

## License

No license file is currently included. Unless the repository owner states otherwise, the source is not offered under an open-source license.
