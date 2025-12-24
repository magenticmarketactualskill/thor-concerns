# Development Plan - thor-concerns

## Project Vision

Thor-concerns is a context-aware CLI tool that bridges file-set metadata with intelligent code generation and project operations. It serves as a smart assistant for developers, understanding both framework conventions and project-specific structures to automate repetitive tasks and enforce best practices.

## Core Principles

1. **Metadata-Driven**: All operations are informed by file-set metadata
2. **Context-Aware**: Commands adapt based on project structure and framework
3. **Separation of Concerns**: Clear boundaries between CLI, commands, and services
4. **Extensible**: Easy to add new commands and framework support

## Architecture

### Component Overview

```
bin/tree_meta              # Executable entry point
└── lib/tree_meta/
    ├── cli.rb             # Thor CLI interface (command routing)
    ├── commands/          # Command implementations
    │   ├── base.rb        # Base command class
    │   └── *.rb           # Specific command implementations
    ├── services/          # Business logic layer
    │   ├── metadata_reader.rb
    │   ├── file_analyzer.rb
    │   └── code_generator.rb
    └── version.rb         # Version information
```

### Component Responsibilities

#### 1. CLI Layer (`lib/tree_meta/cli.rb`)
- **Purpose**: Route commands and handle Thor integration
- **Responsibilities**:
  - Define command interfaces
  - Parse command-line arguments
  - Delegate to command classes
  - Handle global options (verbose, dry-run, etc.)

#### 2. Command Layer (`lib/tree_meta/commands/`)
- **Purpose**: Implement specific operations
- **Responsibilities**:
  - Validate inputs
  - Coordinate service calls
  - Format output
  - Handle errors gracefully

#### 3. Service Layer (`lib/tree_meta/services/`)
- **Purpose**: Encapsulate business logic
- **Responsibilities**:
  - Read and parse file-set metadata
  - Analyze project structure
  - Generate code based on templates
  - Interact with file system
  - Apply framework-specific logic

## Current Implementation Status

### Phase 1: Foundation (Current)
- [x] Basic CLI structure with Thor
- [x] Entry point (`bin/tree_meta`)
- [ ] Core service layer
- [ ] Metadata reading capabilities
- [ ] Basic command implementations

### Phase 2: Core Features (Next)
- [ ] File-set metadata integration
- [ ] Project structure analysis
- [ ] Framework detection
- [ ] Template-based code generation
- [ ] Context-aware command routing

### Phase 3: Advanced Features (Future)
- [ ] Multiple framework support
- [ ] Custom template system
- [ ] Plugin architecture
- [ ] Configuration management
- [ ] Interactive mode

## Planned Commands

### Framework Operations

#### `generate` (or `g`)
Generate code based on framework conventions
```bash
tree_meta generate model User name:string email:string
tree_meta g controller Posts index show create
tree_meta g migration AddEmailToUsers email:string
```

#### `scaffold`
Create a complete resource with all related files
```bash
tree_meta scaffold Post title:string content:text author:references
```

#### `analyze`
Analyze project structure and provide insights
```bash
tree_meta analyze              # Full analysis
tree_meta analyze --models     # Analyze models only
tree_meta analyze --routes     # Analyze routing structure
```

### Project Operations

#### `status`
Show project health and metadata status
```bash
tree_meta status
tree_meta status --detailed
```

#### `validate`
Validate project structure against metadata
```bash
tree_meta validate
tree_meta validate --fix       # Auto-fix issues
```

#### `sync`
Synchronize file-set metadata with actual structure
```bash
tree_meta sync
tree_meta sync --dry-run
```

#### `refactor`
Apply refactoring patterns
```bash
tree_meta refactor extract_service User authentication
tree_meta refactor move_to_concerns User::Searchable
```

### Utility Operations

#### `init`
Initialize file-set metadata for a project
```bash
tree_meta init
tree_meta init --framework rails
tree_meta init --template minimal
```

#### `config`
Manage configuration
```bash
tree_meta config list
tree_meta config set framework rails
tree_meta config get framework
```

## Service Layer Design

### MetadataReader Service
```ruby
# Responsibilities:
# - Read .file-set metadata files
# - Parse metadata structure
# - Cache metadata for performance
# - Watch for metadata changes
```

### FileAnalyzer Service
```ruby
# Responsibilities:
# - Analyze project file structure
# - Detect framework type
# - Identify patterns and conventions
# - Compare actual vs metadata structure
```

### CodeGenerator Service
```ruby
# Responsibilities:
# - Generate code from templates
# - Apply framework-specific patterns
# - Handle file creation/modification
# - Maintain code style consistency
```

### ContextResolver Service
```ruby
# Responsibilities:
# - Determine current context (framework, location, etc.)
# - Resolve framework-specific rules
# - Provide context-aware suggestions
```

## File-Set Metadata Integration

### Expected Metadata Structure
```yaml
# .file-set.yml
project:
  name: my-project
  framework: rails
  version: 7.0

structure:
  models:
    location: app/models
    pattern: "*_model.rb"
    conventions:
      - singular_class_name
      - snake_case_filename
  
  controllers:
    location: app/controllers
    pattern: "*_controller.rb"
    conventions:
      - plural_class_name
      - restful_actions
```

### Metadata Usage
1. **Command Routing**: Determine available commands based on framework
2. **Code Generation**: Use patterns and conventions for generating code
3. **Validation**: Ensure generated/existing code follows structure
4. **Context Awareness**: Adapt behavior based on current location

## Testing Strategy

### Unit Tests
- Test each service in isolation
- Mock file system operations
- Test metadata parsing logic

### Integration Tests
- Test command execution end-to-end
- Test with sample projects
- Verify file generation

### Fixtures
- Sample file-set metadata for different frameworks
- Template projects for testing
- Expected output files

## Implementation Priorities

### High Priority
1. Metadata reading and parsing
2. Basic code generation (models, controllers)
3. Project structure validation
4. Framework detection

### Medium Priority
1. Advanced code generation (scaffolding)
2. Refactoring commands
3. Interactive mode
4. Configuration management

### Low Priority
1. Plugin system
2. Multiple framework support
3. Web UI for visualization
4. Integration with editors/IDEs

## Technical Considerations

### Dependencies
- **Thor**: CLI framework
- **file-set**: Metadata definitions (external project)
- **ERB** or **Tilt**: Template rendering
- **YAML** or **JSON**: Configuration parsing
- **TTY**: Terminal UI enhancements (optional)

### Performance
- Cache parsed metadata
- Lazy load services
- Optimize file system operations
- Consider background processing for large operations

### Error Handling
- Graceful degradation when metadata is missing
- Clear error messages with suggestions
- Dry-run mode for destructive operations
- Rollback capability for failed operations

### Security
- Validate file paths to prevent directory traversal
- Sanitize user inputs
- Review generated code for injection risks
- Respect file permissions

## Future Enhancements

### AI Integration
- Use LLMs for intelligent code suggestions
- Natural language command parsing
- Context-aware refactoring suggestions

### IDE Integration
- VS Code extension
- Language server protocol support
- Real-time validation

### Team Features
- Shared templates and conventions
- Team-wide metadata synchronization
- Code review integration

### Analytics
- Track command usage
- Identify common patterns
- Suggest optimizations

## Contributing Guidelines

### Code Style
- Follow Ruby community style guide
- Use RuboCop for linting
- Write descriptive commit messages

### Adding New Commands
1. Create command class in `lib/tree_meta/commands/`
2. Inherit from base command class
3. Add service dependencies
4. Write tests
5. Update documentation

### Adding New Services
1. Create service in `lib/tree_meta/services/`
2. Define clear interface
3. Handle errors appropriately
4. Write unit tests
5. Document public methods

## Resources

- [Thor Documentation](https://github.com/rails/thor)
- [file-set Project](https://github.com/magenticmarketactualskill/file-set.git)
- [Ruby Style Guide](https://rubystyle.guide/)

## Milestones

### v0.1.0 - Foundation
- Basic CLI structure
- Metadata reading
- Simple code generation

### v0.2.0 - Framework Support
- Framework detection
- Rails support
- Template system

### v0.3.0 - Advanced Operations
- Refactoring commands
- Validation and sync
- Configuration management

### v1.0.0 - Production Ready
- Stable API
- Comprehensive documentation
- Test coverage > 90%
- Multiple framework support

---

Last Updated: 12/23/2025
Status: Active Development