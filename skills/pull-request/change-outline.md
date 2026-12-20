# Change outline

How to show what a PR changes so the reader sees its shape without opening the diff.
The idea of outlining a PR with views comes from HumanLayer's `show-me` and `visual-pr`;
the text and examples here are our own.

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
   charge(invoice)
  -  call provider
  +  if invoice.paid_at is set
  +    return invoice              # second click no longer charges twice
  +  call provider with idempotency key = invoice.id
  ```

- **Files**: a shallow tree with each changed file's responsibility.

  ```diff
   api/src/loans/
   ├── loans.controller.ts
  +├── close-loan.service.ts   # checks the balance is zero, then closes
  -└── loans.repository.ts
  +└── repository/
  +    ├── loans.read.ts       # queries used by reports
  +    └── loans.write.ts      # the only place that writes loans
  ```

- **UI**: the component tree with the hooks, state and package boundaries that matter.
- **Flow**: the call tree, call stack or data flow that changed.

  ```diff
   POST /loans/:id/close
     authorize(operator)
  +  CloseLoanService.run
  +    assertBalanceZero
       repository.write
  +  emit loan.closed           # the collections worker stops reminders
  ```

Use `diff` for a focused change to an existing shape. Show the whole target shape in a plain
block when it is new or clearer without diff marks. Keep only the calls, files, props and
states the reader needs; a view that lists everything is a changelog, not an outline.
