# TDD example workflow

## Example Workflow

**Starting a new feature:**

1. **Red Phase**:

```typescript
describe('UserService', () => {
  it('should create user with valid email', () => {
    const service = new UserService();
    const user = service.create('test@example.com');
    expect(user.email).toBe('test@example.com');
  });

  it('should throw error for invalid email', () => {
    const service = new UserService();
    expect(() => service.create('invalid')).toThrow('Invalid email');
  });
});
```

Run tests → they fail (UserService doesn't exist)

2. **Green Phase**:

```typescript
class UserService {
  create(email: string) {
    if (!email.includes('@')) throw new Error('Invalid email');
    return { email };
  }
}
```

Run tests → they pass

3. **Refactor Phase**:

```typescript
class UserService {
  create(email: string): User {
    this.validateEmail(email);
    return { email };
  }

  private validateEmail(email: string): void {
    if (!this.isValidEmail(email)) {
      throw new Error('Invalid email');
    }
  }

  private isValidEmail(email: string): boolean {
    return email.includes('@');
  }
}
```

Run tests → they still pass, code is cleaner

## Benefits

- **Comprehensive coverage** by design
- **Clear requirements** through failing tests
- **Regression prevention** with continuous validation
- **Maintainable codebase** through structured refactoring
- **Living documentation** via executable test specifications
- **Design feedback** - difficult tests reveal design issues early

## Summary

When using TDD:

1. Always write tests first (Red)
2. Implement minimal code to pass (Green)
3. Refactor while keeping tests green (Refactor)
4. Never skip or compromise on difficult tests
5. Halt the row with options when a challenge cannot be met with quality code
6. Run tests frequently to verify phase completion
