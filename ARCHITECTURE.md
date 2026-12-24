# BloodDoc architecture

## Constraints and strategy

Blood 0.0.20 owns syntax, visibility, types and effect declarations. The CLI
invokes it in the target directory with argument vectors. The parser needs
neither a store nor a process, so other tools can use it independently.

## Components and runtime

```text
package → blood map/show → main.blood → parser.blood → contract.blood
                                    ↘ HTML (html.blood + markdown.blood)
                                    ↘ JSON (compiler symbol + parsed doc)
```

1. `main.blood` reads public symbols from `map --docs`, excluding `impl`
   records. The map contains abbreviated summaries. `show --docs` returns
   complete comments and members in batches of 64, unwrapping singletons.
   Trait and service declarations supply extra operation names.
2. `parser.blood` preserves tag order and protects fenced code. `contract.blood`
   scans signature groups, tracking nesting so callback arguments and their
   failure rows stay separate from the enclosing function.
3. `html.blood` renders the compiler signature and enriches declared effects
   with descriptions. `markdown.blood` escapes input and resolves links against
   the complete name list. All package modes walk the same renderer so link
   diagnostics agree. Check mode skips the output write.
4. The CLI writes after collection and rendering. A failed compiler query
   aborts generation. See the [CLI contract](README.md#cli-and-integration)
   for exit codes and outputs.

## Compatibility boundaries

The compiler's JSON lacks per-field visibility. `public_item` checks the
formatted `priv` markers; `operations` uses compiler-rendered `fn` lines
to recover undocumented operations. Recheck both against `fixtures/contracts`
when upgrading Blood. Signature validation compares spelling, not semantic
type equivalence. Blood 0.0.20 requires a `where` rule for `type` declarations;
the fixture exercises a refined type. Each run holds the package in memory.

`blood test` exercises parser boundaries, nested signatures, HTML escaping,
Markdown, live compiler discovery and strict diagnostics. Keep the two
intentional warnings in the contract fixture synchronized with its tests.
