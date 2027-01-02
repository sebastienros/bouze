# Benchmarks

`bench` builds the same sites with two versions of Bouze and writes a report in Markdown. The workflow [`benchmarks.yml`](../.github/workflows/benchmarks.yml) compares each pull request with its base and writes the report in one comment. The report does not block the pull request.

## Compare two versions

A version is a folder with the source of Bouze and its program `bouze`. These commands compare your branch with `main`:

```sh
git worktree add --detach ../base origin/main
(cd ../base && blood build -o bouze)
blood build -o bouze
blood run --release bench.main -- --base ../base --head .
```

`--only pages,blog` builds only these sites. Without `--base`, the report has only the numbers of one version. `--help` shows all options.

On Linux, install `valgrind` to count the instructions. Without it, `blood profile` reads the hardware counters of the processor. On macOS, the instructions include the work of the system for the files, and the number can change by 10% from one run to the next.

## Add a site

Each new step, and each new feature that takes time, needs a site that uses it. The sites are in [`src/sites.blood`](src/sites.blood). Add files to one of them, or write a function that returns the files of a new site and add a row to `sites()`.

- The function must return the same files each time. Use `std.rand.seeded` for random text.
- One build must take 10 to 200 ms with all threads.
- If the base cannot build the site, the report shows only the numbers of the head.

The benchmarks for functions of the Liquid package are in [`bench_tests.blood`](../pkg/liquid/src/bench_tests.blood). `blood bench pkg/liquid` runs them.
