# Changelog

# 0.2.0

## Dependencies

Implemented `Plumbum::Dependencies`, standard dependencies that wrap side effects such as the current time, the file system, and the standard IO streams.

- Implemented `Plumbum::Dependencies::Clock`.
- Implemented `Plumbum::Dependencies::FileSystem`.
- Implemented `Plumbum::Dependencies::ShellCommand`.
- Implemented `Plumbum::Dependencies::StandardIo`.

## Providers

- Implemented `Plumbum::Providers::Delegate`.

# 0.1.0

Initial development version.

## Consumers

Implemented `Plumbum::Consumer` to manage providers and dependencies.

- Implemented `Plumbum::Parameters` to receive dependencies as constructor parameters.

## Providers

Implemented `Plumbum::Provider` to define dependencies.

- Implemented `Plumbum::ManyProvider`.
- Implemented `Plumbum::OneProvider`.
