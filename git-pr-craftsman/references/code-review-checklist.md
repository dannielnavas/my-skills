# Risk-Based Code Review Checklist

Review in priority order—high-risk defects first, style last (or automated by linters):

## 1. Correctness & Contracts
- [ ] Does the implementation satisfy all Acceptance Criteria and edge cases?
- [ ] Are NestJS DTOs and Angular models/signals 100% aligned?
- [ ] Are async errors handled gracefully (no swallowed promises, clear user feedback)?

## 2. Security & Multi-Tenancy
- [ ] Are endpoints protected by appropriate auth & role guards?
- [ ] Does every query scope data by `organizationId` / `userId` where required?
- [ ] Zero hardcoded secrets, tokens, or unvalidated user input?

## 3. Data & Migrations
- [ ] Are database migrations additive and backward-compatible?
- [ ] Are list endpoints paginated and free of N+1 query loops?

## 4. Tests & Maintainability
- [ ] Do Vitest / Playwright / Cypress tests cover happy path + key failure case?
- [ ] No `.only`, arbitrary sleeps, or brittle CSS selectors?
- [ ] Are responsibilities cleanly separated (thin controllers, dumb UI components, native Signal Stores)?

## Comment Prefix Convention
- `[blocker]` Must be resolved before merge (bug, security, broken contract).
- `[question]` Clarification needed.
- `[nit]` Optional minor polish; do not block approval.
