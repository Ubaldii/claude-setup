# Code comments

Always loaded. A project's own rules win over these defaults.

- Comment the **why**, not the *what*: the code already says what it does. A comment earns its place
  when it explains a constraint, a trade-off, a workaround or a non-obvious domain rule.
- Short: one or two lines. No comment blocks that restate the method name.
- **Never the history of the code** ("changed from X", "fixed bug of 12/03", "old version"):
  that is what Git and the PR are for. No commented-out code.
- Identifiers follow the language of the stack (usually English); comments and docs follow the
  project: Italian unless the project says otherwise.
- Public APIs get a doc comment (`///`, JSDoc) only when the name and signature are not enough.
- A `TODO` carries the ticket it waits for (`TODO(#123): ...`), otherwise it does not go in.
