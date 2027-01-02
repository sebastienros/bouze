# Benchmarks

`bench` builds the same sites with two versions of Bouze and writes a report in Markdown. The workflow [`benchmarks.yml`](../.github/workflows/benchmarks.yml) compares each pull request with its base and writes the report in one comment. The report does not block the pull request.

## Compare two versions

A version is a folder with the source of Bouze and its program `bouze`. These commands compare your branch with `main`:

```sh
git worktree add --detach ../base origin/main
(cd ../base && blood pkg fetch && blood build -o bouze)
blood pkg fetch
blood build -o bouze
blood run --release bench.main -- --base ../base --head .
```

`--only pages,blog` builds only these sites. Without `--base`, the report has only the numbers of one version. `--help` shows all options. `git worktree remove ../base` deletes the folder of the base.

The program runs on Linux and macOS.

On Linux, install `valgrind` to count the instructions. Without it, `blood profile` reads the hardware counters of the processor. On macOS, the instructions include the work of the system for the files, and the number can change by 10% from one run to the next.

Linux does not report less memory for a build than for `bench`. If a build needs less, the report shows "at most" and does not show the change.

If a tool cannot measure a version, or if the head cannot build a site, the report shows the error and the program ends with the exit code 1.

## Add a site

Each new step, and each new feature that takes time, needs a site that uses it. The sites are in [`src/sites.blood`](src/sites.blood). Add files to one of them, or write a function that returns the files of a new site and add a row to `sites()`.

- The function must return the same files each time. Use `std.rand.seeded` for random text.
- One build must take 10 to 200 ms with all threads.
- If the base cannot build the site, the report shows only the numbers of the head.

The benchmarks for functions of the Liquid package are in [`bench_tests.blood`](../pkg/liquid/src/bench_tests.blood). `blood bench pkg/liquid` runs them.
