# thor-concerns

A context-sensitive CLI tool built with Thor that reads file-set metadata and provides intelligent code generation and project operations.

## Overview

**thor-concerns** is a Ruby-based command-line interface that:
- Reads and interprets file-set metadata to understand project structure
- Channels framework-specific knowledge for intelligent code generation
- Provides context-aware commands for both framework and project operations
- Automates common development workflows

## Related Projects

- [file-set](https://github.com/magenticmarketactualskill/file-set.git) - File metadata and project structure definitions

## Features

- **Context-Sensitive Operations**: Commands adapt based on project structure and framework
- **Metadata-Driven**: Leverages file-set metadata for intelligent decision making
- **Framework Knowledge**: Built-in understanding of common frameworks and patterns
- **Project Operations**: Automated tasks specific to your project structure

## Installation

```bash
gem install bundler
bundle install
```

## Usage

```bash
# Run the CLI
./bin/tree_meta [command] [options]
```

## Commands

Commands are purpose-built to implement both framework and project-specific operations:
- Framework operations: Standard operations based on framework conventions
- Project operations: Custom operations tailored to your project structure

For detailed command documentation, see the `lib/tree_meta/commands` directory.

## Architecture

- `bin/tree_meta` - CLI entry point
- `lib/tree_meta/cli.rb` - Thor CLI interface
- `lib/tree_meta/commands/` - Command implementations
- `lib/tree_meta/services/` - Service layer for business logic

## Development

See [PLAN.md](PLAN.md) for development roadmap and implementation details.

## License

[Your License Here]
