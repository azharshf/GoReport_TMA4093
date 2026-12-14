# GoReport

This is the GitHub repository of the GoReport app that our group maintains for the course
**TMA4093 Software Maintenance and Configuration Management**. It is a fork of the original
TMA3084 project [naimaws830/GoReport](https://github.com/naimaws830/GoReport).

| Version | Tag | Description |
|---------|-----|-------------|
| Baseline | `v1.0-baseline` | Original GoReport at commit `d549762`, unchanged |
| Maintained | `v1.1` | Created after CR-01 to CR-04 are merged and audited |

## Running the app

To run the application, pass the OpenRouter API key at run time:

<!-- SIMULATED CR-04: run command for the key -->
```bash
flutter run --dart-define=OPENROUTER_API_KEY=<your key>
```

Replace `<your key>` with your own OpenRouter API key. Never write the key in a source file,
`.vscode/launch.json` or a commit.

## Traceability

Each change request (CR) is traced from its Issue to the verified, merged change:
**Issue → branch → commits → pull request → merge commit → evidence → tag `v1.1`**.

### Change requests

| CR    | Category   | Issue    | Pull request         | Merge commit             | Evidence          |
|-------|------------|----------|----------------------|--------------------------|-------------------|
| CR-01 | Corrective | [#3][i3] | [#14][p14]           | [`b8218d3`][m01]         | [CR-01][e01]      |
| CR-02 | Adaptive   | [#4][i4] | [#6][p6]             | [`57f5c7d`][m02]         | [CR-02][e02]      |
| CR-03 | Perfective | [#5][i5] | [#8][p8]             | [`b6d36e2`][m03]         | [CR-03][e03]      |
| CR-04 | Preventive | [#1][i1] | [#7][p7], [#12][p12] | [`d34b5f3`][m04a], [`b9bd7f0`][m04b] | [CR-04][e04] |

PR #12 adds the CR-04 evidence and the README run command.

### Branches and commits

| CR    | Branch                               | Commits |
|-------|--------------------------------------|---------|
| CR-01 | `change/CR-01-null-safe-timestamps`  | `d050461`, `a650222`, `d1600c8`, `6772527`, `5ac61d9` |
| CR-02 | `change/CR-02-replace-caption-model` | `5564478`, `fdee79f` |
| CR-03 | `change/CR-03-pdf-header-details`    | `a0914e1`, `660db6d`, `a89d0dd` |
| CR-04 | `change/CR-04-key-from-define`       | `e0c63ff`, `6c94576` |

## Related documents

- Status of each CR: [docs/status.md](docs/status.md)
- Version history: [CHANGELOG.md](CHANGELOG.md)
- CM rules: [docs/cm-plan.md](docs/cm-plan.md)

[i1]: https://github.com/azharshf/GoReport_TMA4093/issues/1
[i3]: https://github.com/azharshf/GoReport_TMA4093/issues/3
[i4]: https://github.com/azharshf/GoReport_TMA4093/issues/4
[i5]: https://github.com/azharshf/GoReport_TMA4093/issues/5
[p6]: https://github.com/azharshf/GoReport_TMA4093/pull/6
[p7]: https://github.com/azharshf/GoReport_TMA4093/pull/7
[p8]: https://github.com/azharshf/GoReport_TMA4093/pull/8
[p12]: https://github.com/azharshf/GoReport_TMA4093/pull/12
[p14]: https://github.com/azharshf/GoReport_TMA4093/pull/14
[m01]: https://github.com/azharshf/GoReport_TMA4093/commit/b8218d3
[m02]: https://github.com/azharshf/GoReport_TMA4093/commit/57f5c7d
[m03]: https://github.com/azharshf/GoReport_TMA4093/commit/b6d36e2
[m04a]: https://github.com/azharshf/GoReport_TMA4093/commit/d34b5f3
[m04b]: https://github.com/azharshf/GoReport_TMA4093/commit/b9bd7f0
[e01]: evidence/CR-01/
[e02]: evidence/CR-02/
[e03]: evidence/CR-03/
[e04]: evidence/CR-04/
