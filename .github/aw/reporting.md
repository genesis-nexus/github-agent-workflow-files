# Shared Reporting Standards

When creating reports, follow these formatting standards:

## Report Structure
- Use clear markdown headers for sections
- Include a summary at the top with key findings count
- Group findings by severity (critical > high > medium > low)
- Include actionable recommendations, not just observations

## Footer
Always end reports with the workflow attribution footer (handled by safe-outputs messages config).

## Code References
When referencing code:
- Include file path and line number
- Show the relevant code snippet
- Explain why it's a problem
- Suggest the fix with a code block

## Priority Labels
- `critical` - Security vulnerabilities, data loss risks, production blockers
- `high` - Performance regressions, accessibility violations, breaking patterns
- `medium` - Code quality issues, missing tests, documentation drift
- `low` - Style improvements, minor optimizations, nice-to-haves
