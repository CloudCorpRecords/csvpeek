# csvpeek

A CSV inspector: header row, row and column counts, per-column
empty-cell counts, ragged-row count, and a sample of the first rows.
One bash script with an awk state machine, no build step. Reads a file
or stdin, fully local, read-only, deterministic output (LC_ALL=C).

## CLI

```
$ csvpeek people.csv
rows: 4
columns: 3
header: name, city, note
empty_cells:
  name: 1
  city: 2
  note: 2
ragged_rows: 1
sample:
  1: Ada | London, UK | said "hi"
  2: Bob |  | plain
  3: Cid | Paris
```

Documented dialect: comma separator, double-quote quoting at field
start, `""` is a literal quote, quoted fields may contain commas and
newlines, CRLF or LF endings, blank lines skipped, first record is the
header. Missing trailing fields count as empty and the row counts as
ragged. `--sample N` sets the sample size (default 3). Newlines and
tabs inside sample fields print escaped, so one row stays one line.

## MCP

`csvpeek mcp` serves one tool over stdio: `csv_peek`, taking `text` or
`path`, plus an optional `sample`. MCP mode requires jq; CLI mode needs
only bash and awk.

Part of the CloudCorpRecords fleet: the same script works as a CLI and
as an MCP server, over the same logic.

## Tests

```
bash test/run_tests.sh
```

Fixture-driven with asserted exact output, 18 checks, including a
full MCP round-trip (initialize, tools/list, tools/call).

## License

MIT
