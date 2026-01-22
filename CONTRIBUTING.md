# Insight Engine - Project Contribution Guidelines

## Code Standards

### JavaScript/Node.js

- Use ES6+ syntax
- Follow ESLint configuration
- Use async/await over callbacks
- Add JSDoc comments for functions
- Keep functions under 50 lines

### Python

- Follow PEP 8 style guide
- Use type hints
- Add docstrings to functions
- Use virtual environments
- Keep functions focused and modular

### Dart/Flutter

- Follow Dart conventions
- Use meaningful variable names
- Comment complex logic
- Use const for immutable values
- Follow Material Design guidelines

## Git Workflow

1. Create feature branch: `git checkout -b feature/feature-name`
2. Commit with clear messages: `git commit -m "Add feature description"`
3. Push to branch: `git push origin feature/feature-name`
4. Create Pull Request with description

## Commit Message Format

```
[TYPE] Brief description (max 50 chars)

Detailed explanation if needed (max 72 chars per line)

Fixes #issue-number (if applicable)
```

Types: feat, fix, docs, style, refactor, test, chore

## Pull Request Process

1. Update documentation
2. Add/update tests
3. Ensure all CI/CD checks pass
4. Request code review
5. Address review comments
6. Squash commits if requested
7. Merge to develop

## Documentation

- Update README.md for user-facing changes
- Update DEVELOPMENT.md for setup changes
- Add code comments for complex logic
- Create ADR (Architecture Decision Record) for major changes

## Testing Requirements

- Backend: 80%+ code coverage
- Frontend: Critical user paths tested
- AI Engine: Validation tests for models

## Code Review Checklist

- [ ] Code follows project standards
- [ ] Tests are included
- [ ] Documentation is updated
- [ ] No hardcoded values
- [ ] Error handling implemented
- [ ] Performance considered
- [ ] Security reviewed
