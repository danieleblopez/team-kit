# Change outline

How to show what a PR changes so the reader sees its shape without opening the diff.
Adapted from HumanLayer's `show-me` and `visual-pr` skills (MIT).

Pick the smallest set of views that explains this change, and order them so the story is
easiest to follow (often the data or the contract first, then the behaviour). Each view gets
one short line above it saying what to look at. Leave out every view that did not change.

- **Data and contracts**: changed tables, columns, relations, and endpoint request/response.

  ```diff
   loans
     id, customer_id, amount
  +  status: 'draft' | 'active' | 'closed'
   POST /loans → 201 { id }
  +POST /loans/:id/close → 200 { id, status }
  ```

- **Key types**: a new or changed data structure the implementation hangs on.
- **Behaviour**: pseudocode of the changed logic, as a `diff` when the logic existed.

  ```diff
   on(save)
  -  write content
  +  if content is unchanged
  +    return cached result
  +  write new content
  ```

- **Files**: a shallow tree with each changed file's responsibility.

  ```diff
   src/
   ├── commands/
  +│   └── close-loan.ts      # validates and closes a loan
  -└── transport.ts
  +└── transport/
  +    ├── client.ts
  +    └── stream.ts
  ```

- **UI**: the component tree with the hooks, state and package boundaries that matter.
- **Flow**: the call tree, call stack or data flow that changed.

  ```diff
   submitForm
     createSession
  +    expandSkillMention
       launchAgent
  ```

Use `diff` for a focused change to an existing shape. Show the whole target shape in a plain
block when it is new or clearer without diff marks. Keep only the calls, files, props and
states the reader needs; a view that lists everything is a changelog, not an outline.
