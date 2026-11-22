# Contributing

Thanks for helping with Vaidya.

1. Fork and create a branch from `main` (`feat/...`, `fix/...`, `docs/...`).
2. Run the app against the emulators, see [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).
3. Before you push:
   ```bash
   dart format lib test
   flutter analyze
   flutter test
   ```
4. Use short conventional commit messages: `feat:`, `fix:`, `docs:`, `test:`, `chore:`, `refactor:`, `ci:`.
5. Open a pull request using the template. Add or update tests when behaviour changes.

Never commit API keys, keystores, `key.properties` or real patient data. Report security problems privately, see [SECURITY.md](SECURITY.md).
