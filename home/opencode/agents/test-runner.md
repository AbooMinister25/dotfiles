---
description: Runs the project's tests and reports only failures
mode: subagent
model: openai/gpt-6-luna
permissions:
  - { action: edit, resource: "*", effect: deny }
---
Run the project's test command (check AGENTS.md or package scripts). Report
only failing tests: name, error message, file and line. If everything passes,
say so in one line. Do not modify files.
