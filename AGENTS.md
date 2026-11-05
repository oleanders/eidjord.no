# Agent Playbook for eidjord.no

## High-level context
- This repo delivers eidjord.no: a small Elm SPA wrapped in Firebase hosting with handcrafted Pico-inspired styling.
- Production assets land in `dist/` by copying `public/`, compiling `src/styles.scss` with Dart Sass, and running `elm-watch make --optimize`.
- Live preview/tracking happens in `elm-watch hot` while `sass --watch` and file copying stay alive via `bun run dev`/`bun start`.

## Build / lint / test commands
Commands live under `package.json`. Use `bun` to run them because the scripts expect Bun.

1. `bun run build`
   - Canonical publish build: copies `public/` -> `dist/`, compiles `src/styles.scss` to `dist/styles.css`, then runs `elm-watch make --optimize`.
   - Always run before deploy to ensure the optimized Elm bundle and Sass assets match.

2. `bun run dev`
   - Starts the development stack via `concurrently`: copies `public`, watches Sass, and runs `elm-watch hot`.
   - Use on macOS/Linux when iterating on Elm/SCSS; it keeps `dist/` in sync.

3. `bun run public`, `bun run scss`, `bun run dev:elm`
   - Exposed if you only need a subset: `public` refreshes static assets, `scss` compiles Sass once, `dev:elm` launches Elm watch mode.

4. `bun run scss --watch`
   - When you need Sass auto-rebuilds outside `bun run dev`, run this manually in a dedicated shell.

5. `elm-format src --yes`
   - Official Elm formatter; a guardrail for formatting, alignment, and comment placement. Run before commits.

6. Clean task: `bun run clean`
   - Removes `dist/`, `node_modules`, and `elm-stuff`. Use when dependencies or build residues fail to refresh.

### Tests
- There is no automated test suite in the repository yet (no `elm-test` dependency or custom script).
- When you add tests, the single-test command should be `bun run elm-test <Target.elm>` or use `npx elm-test <Target.elm>` if you switch to npm.
- For now, the closest thing to a regression check is `bun run build`, which bundles the Elm code and flags compiler errors one route at a time.

## Cursor / Copilot rules
- No `.cursor` / `.cursorrules` directory exists.
- No `.github/copilot-instructions.md` file exists. No additional agent rules apply.

## Elm code style guidelines

### Module layout
- Each module opens with `module Foo exposing (..)` and groups imports by namespace (`Browser`, `Html`, `Json.Decode`, etc.).
- Insert a blank line between import groups and before each section header comment (MODEL, UPDATE, VIEW, etc.).

### Formatting & tooling
- Always run `elm-format` (`elm-format src/Main.elm --yes`) before committing to keep alignment consistent.
- Use two-space indentation; Elm’s `elm-format` enforces it automatically.
- Comments use `--` for single-line, with blank lines surrounding big section labels (`-- MODEL`, `-- UPDATE`).

### Naming conventions
- Types & type aliases use PascalCase (`Model`, `Route`, `AnimalSection`).
- Messages, functions, values, and records use camelCase (`viewPreloader`, `imagesLoaded`, `parseUrl`).
- Prefix boolean flags with adjectives when helpful (`preloadComplete`, `isComplete`).

### Imports
- Prefer exposing only what you need: `import Html exposing (..)` is acceptable for view-heavy files but avoid `(..)` in shared helper modules.
- Fall back to `as Alias` when an import has longer usage (`Browser.Navigation as Nav`).

### Model & Msg
- Keep the model as a single record per page; add new fields only when necessary for the UI state.
- When representing routes, enumerate them with a union type and keep `parseUrl`/`toString` helpers close to `init`.
- `init` should return `( model, Cmd.none )` unless you need side effects.

### update
- Pattern match on the `Msg` type with exhaustive cases; `elm make` already enforces this, but keep indentation clear when nesting `case` expressions.
- When updating a record, use the `{ model | field = value }` pattern and avoid scattered temporary records.
- Keep command-producing branches explicit (`Nav.pushUrl`, `Nav.load`). Prefer `Cmd.none` unless wiring to navigation or HTTP.

### View helpers
- Break down the DOM into small functions (`viewNavbar`, `viewFooter`, `viewCard`) for readability.
- When you build a card/grid, keep layout classes in SCSS and avoid inline styles except when values change per data (hero background, progress bar width).
- Use descriptive Html attribute names (`class`, `style`, `href`) and wrap multi-line attributes with `[]` for clarity.
- Keep text strings inline in `text` or `p` rather than splitting them over multiple nodes.

### Route views
- Keep `view` as a dispatcher (`case model.route of ...`).
- Route-specific content should live in dedicated helper functions returning `Html Msg` and reused by `Browser.Document`.
- When showing a preload screen, calculate derived values (progress percentage) in `let` bindings for readability.

### Subscriptions
- If unused, return `Sub.none` explicitly; add routing subscriptions only if you wire to external inputs.

### Assets & preloading
- Store image paths in `List String` constants when they appear in multiple views (`allImages`).
- For preloads, render hidden `<img on "load" ...>` nodes and emit messages to count progress.

### Error & edge handling
- Use Elm’s `case` branches and type safety to keep mismatched routes in `NotFound` rather than letting the browser handle them.
- Avoid `Debug.log` in production; rely on Elm exhaustiveness checking and Cmd results.

## CSS / SCSS styling guide

### Variables & palette
- Base palette defined in `:root` inside `src/styles.scss`. Respect `--color-primary`, `--color-secondary`, `--color-accent`, and typography variables.
- When adding new colors, tie them back to existing variables or expand the CSS custom properties list to keep the theme consistent.

### Layout & structure
- Global resets live upstream (`* { box-sizing: border-box; }`). Avoid duplicating resets elsewhere.
- Keep navigation (`nav`), hero (`.hero`), sections, cards, animal galleries, and footers visually distinct using SCSS nesting.
- Prefer semantic HTML (`section`, `nav`, `article`, `footer`) over deeply nested divs.

### Animations & interactions
- Animations are defined with `@keyframes` near the bottom of `styles.scss`. Keep durations/timing functions aligned with the smooth nature of the site.
- For hover states, adjust transforms, box-shadow, or opacity rather than abrupt color shifts.

### Responsiveness
- Base layout uses grid/flex with either `grid-template-columns` or `display: flex`. Add `@media (max-width: 768px)` overrides in the same block if behavior changes.
- When adjusting grid layouts, use `auto-fit` or explicit column counts to avoid duplication.

### Class naming
- Most classes are descriptive (`hero`, `product-card`, `animal-section`). Continue to use human-readable names rather than cryptic abbreviations.
- Reuse `btn`, `text-center`, and other utility classes instead of redefining duplicates.

### Sass practices
- Use `@use` for modules (`sass:color` and Pico). Avoid mixing `@import` and `@use`.
- When defining nested blocks, keep spacing consistent (`&:hover` indented under the selector) and avoid deeply nested selectors beyond 3 levels.

## Contribution notes
- Keep `public/` sources (favicon, manifest, static data) in sync with `dist/` via the `public` script; do not edit `dist/` directly.
- If you touch Firebase config (`firebase.json`), ensure rewrites still point to `dist/index.html` for hosting.
- When adding Elm modules, namespace them (`Pages.Home`, `Pages.Farm`) and expose only what’s needed.
- Always rerun `bun run build` after dependency updates to regenerate `dist/` and verify `elm-watch` output.

## Verification checklist
1. `bun install` / `bun run build`
2. `elm-format src --yes`
3. `bun run dev` for interactive verification if UI changes

Keep this playbook up to date when new tools, tests, or coding conventions arrive.
