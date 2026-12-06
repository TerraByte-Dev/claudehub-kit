# Finance  ·  CONTEXT

> **Are we making money?** Income, expenses, invoices, receipts, profit and loss, break-even, runway.

## What goes here
- An expenses file (CSV is fine), invoices sent, receipts or where they're kept.
- An invoice template with `{placeholders}`.
- Monthly numbers: in, out, what's left.

## Routing table
| Folder | Enter when… | Read first |
|--------|-------------|------------|
| _example:_ `invoices/` | an invoice to draft, what's owed | the invoice's own file |

Add a row when a folder is made. Remove the example row once the first real one lands.

## How Claude works here
1. **Numbers come from a record** (a receipt, a bank export, an invoice), never from memory. Each line names its source.
2. **One place per number.** Revenue is read from `../CRM/`; it's never typed twice.
3. **No account, card or tax ID numbers** in any file. Say where the real document lives.
4. **Claude drafts invoices; you send them and you pay the bills.**
5. Tax questions get a sourced answer through research, dated, for your country or state.

## Links
Back office → `../CONTEXT.md`
