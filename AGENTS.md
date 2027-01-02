# AGENTS.md

This file provides guidance to AI coding agents working on the TrentoAModo frontend.

## Project overview

TrentoAModo is an application that helps users find walking routes in Trento based on their personal preferences.

The frontend is built with Flutter and Dart and supports Android, iOS and web. It will communicate with the backend through a REST API.

## Project state

The frontend foundation has been created, including a shared theme, reusable UI components and a temporary test screen.

The application has been tested on Android and Chrome. iOS has not been tested yet.

## Project structure

- `lib/components/` - Reusable UI components
- `lib/screens/` - Application screens
- `lib/theme/` - Shared colors, typography and spacing
- `lib/models/` - Data models
- `lib/services/` - API communication and services
- `lib/utils/` - Shared helper functions
- `test/` - Automated tests

## Development guidelines

- Use English for code, comments and documentation
- Keep the code simple, readable and maintainable
- Reuse existing components whenever possible
- Use the shared theme instead of hardcoded colors and spacing
- Keep UI and application logic separated
- Follow the requirements and mockups from D1
- Consider responsive design and accessibility from the start
- Do not add unnecessary dependencies
- Do not invent API endpoints or response formats

## Development process

Follow Specification-Driven Development for each user story.

1. Review the user story and acceptance criteria
2. Create or review the specification
3. Prepare an implementation plan
4. Implement the functionality in small steps
5. Test the implementation
6. Create a pull request for team review
7. Document the results and relevant AI prompts for D2

Ask for clarification when requirements are unclear.

## Commands

- Install dependencies: `flutter pub get`
- Check code: `flutter analyze`
- Run tests: `flutter test`
- Run on Android: `flutter run`
- Run on web: `flutter run -d chrome`
- List available devices: `flutter devices`

## Git workflow

- Use `dev` as the development branch
- Create a separate feature branch for each user story
- Use clear commit messages in English
- Follow Conventional Commits, such as feat, fix, docs and test
- Use Conventional Branch names, such as `feature/...` and `fix/...`
- Jira traceability: link every change to the code to a Jira issue in project `TA` (https://t55trentoamodo.atlassian.net), either in the branch name (e.g. `feature/TA-22-route-search`) or in the commit message (e.g. a `Refs: TA-22` footer)
- If no Jira issue exists for the work, create or ask for one before starting
- Before committing or opening a pull request, check that the `TA` reference is present
- Write branch names, commit messages, pull requests and Jira content in English
- Create pull requests towards `dev`
- Request a review from another team member before merging a completed user story
- Never commit, push or merge without explicit permission

## Testing

- Run flutter analyze and flutter test before completing a user story
- Write tests based on the acceptance criteria
- Check the UI on mobile and web
- Report any failed tests or untested platforms
- Review AI-generated code before accepting changes