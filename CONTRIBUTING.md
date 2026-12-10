# Contributing to Vigil

Thanks for helping.

## Before you start

- Open an issue for anything larger than a small fix, so we can agree on the approach first.
- Keep the hexagonal layout: domain types and ports in `VigilDomain`, decisions in `VigilApplication`, system APIs in `VigilInfrastructure`, UI in `Vigil`.
- UI follows Apple's Human Interface Guidelines and uses Liquid Glass only for controls, never for content.

## Workflow

1. Fork and create a branch from `main`.
2. Make your change with tests where it touches `VigilApplication` or `VigilDomain`.
3. Run `swift test` and `./scripts/bundle.sh`.
4. Open a pull request that explains what changed and why, with a screenshot for UI changes.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/), for example `feat(presence): add idle threshold of 5 minutes`.

## Code of conduct

Be kind and assume good intent. Harassment of any kind is not tolerated.
