# CanWeTalk

Low-pressure communication app for couples: a Flutter web app (in `app/`) on a Supabase backend.

## Code style
- Declare private fields together at the top of the class.
- Make a value a field only if the object must remember it
  after the method ends.
- Use the smallest scope that lasts as long as the value is
  needed. Loop counters go in the loop; running totals go
  just outside it.
- Initialize with a real value at declaration or in the
  constructor. Avoid null placeholders; if unavoidable,
  comment why.
- Put blank lines between logical blocks and between methods.
- One statement per line. No dense one-liners or nested ternaries.
- Use descriptive variable and method names.
- Run the formatter and linter before calling a task done.

## Formatter and linter
Run from `app/`:

- `dart format .` (formatter)
- `flutter analyze` (lints from `app/analysis_options.yaml`)
- `flutter test`, once tests exist (there is no `app/test/` folder yet)
