# Vibe Coding Notes — Expense & Bill Tracker

How to extend this project screen by screen with an AI coding assistant,
while keeping full manual control of quality.

## Workflow

1. Write the feature list first, in plain words, before asking for code.
2. Generate **one screen or one feature at a time** — never the whole app again.
3. Run the app after every change (`flutter run`) and test the flow yourself.
4. If an error appears, paste the exact error message back and ask for a fix.
5. Commit small, working steps to Git with a clear message.
6. Update the README and add screenshots whenever a feature is finished.

## Extension Prompts (copy, adapt, one at a time)

1. Add a due-date field and overdue highlighting for bills
2. Add recurring monthly bills
3. Add a savings-goal tracker
4. Add category icons and colours chosen by the user

Example prompt shape:

> In this Flutter app, add [one feature]. Keep Material 3, keep the existing
> sample data and state approach, use no new packages unless I approve them,
> and show me only the changed code with a short explanation.

## Manual Test Checklist

- [ ] Add an expense with amount 0 and confirm validation blocks saving
- [ ] Mark an unpaid bill paid and check paid/unpaid totals change
- [ ] Filter Bills and confirm only electricity, gas and internet entries show
- [ ] Check category bars add up to the monthly total
- [ ] Delete an expense and confirm the confirmation dialog appears
- [ ] Toggle dark mode and check text remains readable
- [ ] Rotate / resize the window and confirm nothing overflows
- [ ] Restart the app and confirm sample data reloads (in-memory state)

## Rules I Follow

- No feature is "done" until I have tapped through it myself.
- No backend, database or login is claimed until it really exists.
- Sample data stays clearly labelled as sample data.
