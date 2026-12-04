# Image collections and compact settings

Section:ImageGrid supports searchable, paginated image cards. Existing callers retain the default behavior.

Additional options:

- Favorites: a caller-owned map of item ID to boolean.
- OnFavorite(id, enabled): persist a star toggle.
- OnFocus(id): inspect the clicked item before changing its equipped selection.
- ActionText and OnAction(id): a per-card action such as Color or Preview.
- RenderImage(image, fallback, id, title): use game-provided artwork, sprite regions or a caller-owned viewport fallback.

Selected image cards sort first. Favorites filtering, selection and search remain independent. The page renders at most 24 reusable cells.

Section:Segmented(title, values, initial, onChanged) creates native mode buttons. Get() returns the mode. Set(value, silent) updates it; an empty value deselects the modes for custom-color state.

Dropdowns place selected values before unchecked values while preserving their input order. Enter selects the first visible option in that displayed order.

CreateWindow options ConfigurationControls=false and DisplayControls=false hide configuration-management/account-autoload sections and merge Display controls into UI settings. They preserve ordinary automatic settings persistence. The default options retain the existing Graphite interface.

window.sessionSection exposes the native Session section so a game can add its own session controls.

Source and distributions are regenerated with build.py. Runtime interaction coverage is in Quantium-Portal/tests/graphite-collections.test.cjs, using the same vendored library shipped to VBL.
