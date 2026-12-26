# Changelog

All notable changes to this project are documented here.

## v2.0.2 - 2026-12-26

- Check active APT sources in both legacy and Deb822 files before installing packages or changing release settings. Abort on unreadable sources. Require explicit permission for third-party repositories.
- Respect confirmation and reboot settings in unattended mode. Reject contradictory or invalid settings before changes.
- Preserve existing APT and needrestart configuration files. Remove only temporary files created during the run.
- Handle failed offer checks and accept matching point releases such as `26.04.1 LTS` for `26.04`. Cover these cases in `tests/upgrade-safety.sh`.

## v2.0.1 - 2026-05-24

- Added an explicit script version constant and included it in the runtime summary.
- Added a dedicated changelog for release tracking.
- Updated README download examples to use the real repository and script name.

## v2.0

- Provides a safe unattended Ubuntu LTS release upgrade workflow.
- Adds preflight checks, backup creation, release availability verification, optional AdGuard DNS handling, and controlled reboot behavior.
