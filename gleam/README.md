Gleam version of the [Elm app](../elm), built with [Lustre](https://hexdocs.pm/lustre/).

Usage statistics collected with umami.js

---

## Basic tooling

Requires an installation of [Gleam](https://gleam.run/getting-started/installing/),
Erlang (the lustre dev tools run on the BEAM) and nodejs (the tests run on node,
like the app runs in the browser: this project only targets javascript).

    brew install gleam erlang node

The first compilation prints about a hundred warnings, all in dependencies
(mostly the dev server used by the lustre dev tools), none in this project.

## Start a live dev server

    gleam run -m lustre/dev start

## Running unit tests

    gleam test

## Formatting

    gleam format src test

## Building for production (builds into /dist)

    gleam run -m lustre/dev build

On GitHub Pages, `dist/index.html` must also be copied to `dist/404.html`,
so that urls like `/binary-converter` are served by the app.

## Finding outdated packages

    gleam deps outdated

---

## Layout

- `src/representation_information.gleam`: entry point, routing between pages
- `src/route.gleam`: urls of the pages
- `src/layout.gleam`: navigation bar
- `src/pages/`: one module per page
- `src/bin_hex_utils.gleam`: binary and hexadecimal conversions
- `src/binary_exercises_data.gleam`: random numbers for the exercises (with `prng`)
- `assets/`: static files, served at the root of the site
- `test/`: unit tests, and page tests that use Lustre's simulator
  (`lustre/dev/simulate`) to type into inputs and check what the page shows.
  `purity_test.gleam` checks that only the entry point has side effects
  (random numbers, effects, url handling, printing, FFI)
