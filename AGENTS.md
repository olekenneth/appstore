# AGENTS.md

Guidance for AI agents and maintainers working on this repository.

## What this repo is

[appstore.no](https://appstore.no) is a Jekyll static site that lists Norwegian
App Store apps. Each app is a page generated from the `_apps/` collection and
enriched with data in `_data/apps/<slug>.json`.

## How apps are added (automated)

`.github/workflows/jekyll.yml` runs daily (cron) and on push to `master`:

1. `_scripts/get-top-list.rb` — fetches the Norwegian top-100 free and top-50
   paid lists and calls `lookup(id)` for each app.
2. `_scripts/search.rb` — `lookup(id)` queries the iTunes Lookup API and writes
   `_apps/<slug>.md` (front matter: `slug`, `title`, `store`, `app_id`, `date`,
   `published`). An app that is already stored keeps its slug (matched on
   `app_id`); new slugs transliterate æ/ø/å to ae/o/a. `search(term, force)` is
   the free-text variant for manual use (`ruby _scripts/search.rb <term>`).
   `get-top-list.rb` also saves the current lists to `_data/toplist.json`
   (used by `/populaere-apper/` and the front page).
3. `_scripts/update.rb` — looks up full data via the iTunes Lookup API and writes
   `_data/apps/<slug>.json`.
4. `_scripts/categories.rb` — groups apps by `primaryGenreName` into
   `_data/categories.json` and writes one page per category under `kategori/`
   (removing pages for empty categories). Norwegian names and slugs come from
   `_data/genres.yml`; when the script warns about an unknown genre, add a line
   there.

The site is then built from the `_apps` collection using `_layouts/apps.html`.
Page titles and meta descriptions for app pages come from
`_includes/app-seo.html` (not jekyll-seo-tag). The live site is built by the
GitHub Pages legacy builder (Jekyll 3.10, safe mode): no custom plugins.

## Denylist — prevent apps from being added

The denylist lives in `_data/denylist.yml` and has three lists:

```yaml
bundle_ids:   []   # matched against app "bundleId"   (exact, case-insensitive)
artist_ids:   []   # matched against app "artistId"   (exact)
artist_names: []   # matched against app "artistName" (exact, case-insensitive)
```

Enforcement is in `_scripts/search.rb` via `denied?(app)` from
`_scripts/denylist.rb`: a matching app is skipped and no files are written.
Adding a single matching entry (any one of the three) is enough to block an app.

**IMPORTANT: the denylist only prevents NEW additions. It does not remove apps
that are already in the repository.**

### Test

`_scripts/test/denylist_test.rb` is a plain-Ruby (no gems) test for the helper:

```sh
ruby _scripts/test/denylist_test.rb
```

## Remove an app that is already listed

Because the denylist does not delete existing files, removing an app is a manual
step:

1. **Find the slug.** It is both the filename and the `slug:` field in
   `_apps/<slug>.md`. If you only know a bundle id, artist id, artist name, or
   title, search the data files:

   ```sh
   grep -rl "com.spotify.client" _data/apps/   # -> _data/apps/<slug>.json
   ```

2. **Delete both files:**

   ```sh
   rm _apps/<slug>.md _data/apps/<slug>.json
   ruby _scripts/categories.rb   # so categories.json no longer lists the slug
   ```

3. **Prevent re-adding.** If the app could come back (e.g. it is on the top-free
   list that the weekly job ingests), also add its bundle id / artist id /
   artist name to `_data/denylist.yml`.

Deleting the files **without** updating the denylist means the app can be
re-added automatically on the next run.
