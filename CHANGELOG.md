# Changelog

All notable changes are listed here. Format: [Keep a Changelog](https://keepachangelog.com/),
versions: [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0] - 2026-12-04

### Added
- Repository structure: runner, libraries, configuration, profiles, scripts, documentation.
- Test catalog of 39 tests in 9 areas imported from `LPDDR4_System_Validation_Suite.xlsx`,
  with a specification README and a placeholder script for each.
- `lpddr4-test` runner: list, info, check, run (ids, profiles, areas, tags), report;
  results in Markdown, CSV and JSON; FSP-01 gate.
- `emctool` read-only kernel module for EMC registers and DRAM mode registers.
- Reference automations: FSP-01 (speeds and speed readout) and ID-01 (manufacturer and revision).
- CI: shellcheck and runner checks.
