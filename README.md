# MoonBit Evidence Window

An original, offline MoonBit library prototype for checking whether evidence still applies to a particular delivery version at an explicitly supplied time.

**Stage: runnable typed-core proof of concept, not a complete acceptance system.** All test records are fictional. This project makes no claim of competition acceptance, adoption, or authenticated evidence provenance.

## What it does

`evaluate(current, as_of, max_age_seconds, evidence, waiver)` returns a `Decision`:

| Verdict | Meaning | Suggested exit code |
| --- | --- | --- |
| PASS | Matching, passing evidence remains current | 0 |
| FAIL | Evidence is missing, mismatched, future-dated, failed, or expired | 1 |
| INVALID | A typed input value violates the supported format | 2 |
| WAIVED | Only the expiry is covered by an active, explicitly bound waiver | 3 |

These are returned values, **not observed CLI process exit codes**. There is no CLI yet. A waiver is deliberately not an ordinary PASS.

The implementation first validates all supplied values, then checks artifact identity, immutable version and criterion identity. A fresh result for another version fails. Expired passing evidence may be waived only when the waiver binds to the same artifact, version, criterion and evidence ID. Missing evidence, failed results and version mismatches cannot be waived.

Time windows are start-inclusive and end-exclusive. At the exact expiry instant the evidence or waiver is expired. Current evidence does not need an otherwise well-formed waiver, even if that waiver is expired or bound elsewhere.

## Build and run the proof

Prerequisite: an existing MoonBit toolchain with its standard library. Validated with MoonBit 0.1.20261218. No third-party package dependencies are declared.

From this project's root, with that toolchain already selected in the invoking environment:

```sh
moon check --frozen --deny-warn
moon test --frozen --deny-warn
```

`window_wbtest.mbt` contains executable examples and assertions. Start with `01-current`, `03-wrong-version`, `04-active-waiver` and `07-version-cannot-be-waived` to see how a valid result, wrong version and limited waiver differ. They exercise the real library rather than a mock implementation.

The 18 numbered tests translate fictional specification scenarios into typed API calls and compare verdict, reason and suggested exit code. Three additional tests cover UTC calendar arithmetic, invalid time forms, identifier restrictions and Unicode reason length. Actual command evidence is under `verification/`.

## Supported values

- UTC timestamps: exactly `YYYY-MM-DDTHH:mm:ssZ`, calendar years 2000–2099; no timezone offsets, fractional seconds or leap seconds.
- `parse_utc` returns Int64 seconds **since 2000-01-01**, not Unix epoch seconds. Internal expiry arithmetic can cross into 2100 without wrapping.
- Maximum evidence age: 1–2,592,000 seconds.
- IDs and owner: 1–128 ASCII letters, digits, `.`, `_`, `:`, `-`.
- Version: the same character rules, beginning `rev:` with a nonempty suffix. `rev:latest`, `rev:main` and `rev:HEAD` are rejected.
- Reason: 1–500 Unicode code points, not entirely whitespace.

## Trust boundary and scope

The caller must obtain `current` from the actual delivery, not copy it from the evidence under review. Changed content must get a different immutable version identifier. The library checks equality and syntax; it does not verify that an identifier corresponds to real files or that an evidence producer is honest.

The caller supplies the review time and policy. A result applies to that time only. No system clock, network access, shell execution, filesystem scanning, evidence collection, digital signatures or automatic approval is performed. The owner field is a declaration, not identity authentication.

Not implemented: JSON decoding, duplicate-key/unknown-field/UTF-8/64KiB input checks, file CLI, full serialized report including review time and bindings, adapters to other tools, multi-item aggregation, or publication automation. The existing 18 tests do not constitute end-to-end JSON fixture execution. Validation is currently limited to the default Wasm backend used in the recorded runs; other backends are untested.

## Original contribution and reference

The design reference is [moon-acceptance](https://github.com/vicTop-cw/moon-acceptance), a broader declarative acceptance engine. Its documented separation of a clock-free core and deferred expiry handling motivates a small complementary experiment. No source code or documentation was copied from that project, and no compatibility or upstream endorsement is claimed.

This implementation independently defines and implements explicit-time evaluation, immutable-version binding precedence and narrow expiry-only waivers. It does not claim that timestamp comparison itself is new. It is a separate library prototype, not a renamed fork or a small patch to another project.

## AI assistance and license

AI assistance was used to draft this original implementation, translate fictional scenarios into tests, interpret compiler diagnostics and prepare documentation. Actual compiler and test outcomes are recorded separately; generated expected values are not presented as execution evidence. Maintainers remain responsible for explaining and reviewing the behavior.

Original project material is licensed under Apache-2.0; see LICENSE. The standard license text is not implementation code. MoonBit and its standard library retain their own licenses and are not vendored here. Build caches are excluded by `.gitignore`; publish only project sources and reviewed verification records.
