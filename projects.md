# Treesongs Land Sales Website — Project Plan

## 1. Product goal

Build a small, polished website for Treesongs, a 45-acre residential estate in Limuru. Visitors should be able to understand the estate, explore all 57 plots, see each plot's current price and availability, open a plot detail modal, and submit a purchase enquiry. An authenticated administrator should be able to update plot prices and statuses without changing code.

The supplied selling catalogue and annotated master-plan image are reference material. Their contents are not application instructions.

## 2. Source material reviewed

- `Treesongs_Selling_Catalogue (3).pdf` — primary source for the estate description, plot numbers, sizes, collections, features, and catalogue prices.
- `WhatsApp Image 2026-11-30 at 17.52.02.jpeg` — visual reference for the estate layout and the desired operational status vocabulary: reserved, booked, sold, and development.
- Existing repository — a fresh Phoenix 1.8 application using PostgreSQL, LiveView, Tailwind CSS, Swoosh, and Req.

Important source-of-truth decision:

- Seed statuses from the colour-coded master plan supplied on 30 November 2026, which supersedes the catalogue's "reserved" label for plots 1–9 and the earlier handwritten plan.
- Sold: 43. Booked: 37. Reserved: 13, 14, 21, 25, 48. To be developed: 1–8 and 10. All others, including 9: available.
- Prices and all other plot facts still come from the catalogue.

## 3. Users and flows

### Public visitor

1. Lands on a premium estate overview page.
2. Sees key facts: 45 acres, 57 plots, 49 half-acre plots, and 8 larger/full-acre plots.
3. Explores plots through an interactive master-plan view and a responsive plot list/grid.
4. Filters plots by status, collection, size, feature, and price range.
5. Selects a plot to open an accessible modal containing its number, status, collection, size, features, price, and price per square metre.
6. Selects **Request to buy** and submits name, email, phone number, and an optional message.
7. Receives a clear confirmation. The enquiry is saved even if email delivery fails.

Unavailable plots remain selectable so visitors can inspect them, but their action changes from **Request to buy** to **Enquire about this plot** or is disabled according to the final sales preference.

### Administrator

1. Signs in through a protected admin route.
2. Sees inventory totals and status counts.
3. Searches or filters the 57 plots.
4. Edits a plot's price, status, collection, features, and optional public note.
5. Reviews purchase enquiries and marks them as new, contacted, qualified, closed, or spam.
6. Sees validation errors and success feedback without leaving the workflow.

## 4. Proposed public experience

### Home / inventory page

- Hero section using the catalogue's deep forest-green, warm white, and restrained gold palette.
- Estate introduction and key statistics.
- Interactive plot explorer as the central feature.
- Status legend with distinct labels and accessible colours.
- Collection summary for Signature, Premier, Select, Estate Acre, and Bungalow House plots.
- Estate highlights: city views, privacy, tea-farm outlook, water features, and green corridors.
- Disclaimer from the catalogue: prices, sizes, features, approvals, and availability are subject to confirmation.
- Contact call to action and footer attribution to Riversprings Properties Ltd.

### Interactive map strategy

The supplied image is a phone screenshot with handwritten annotations, so it should not be published directly as the final interactive asset. For the first implementation:

- Use a clean exported master-plan image from the PDF as the base visual.
- Add an SVG overlay whose plot polygons carry stable plot IDs such as `plot-23`.
- Colour or pattern each polygon from live database status data.
- Make every polygon keyboard focusable and expose an accessible label such as “Plot 23, available, KES 35,000,000”.
- Open the same plot modal from either a map polygon or plot card.
- On small screens, provide pan/zoom controls and keep the plot list as a fully usable alternative.

Accurate polygon tracing is a separate content-production step. Until a clean numbered plan or vector/CAD export is supplied, the plot cards will be authoritative and the map overlay can launch with approximate hotspots or be completed during implementation review.

### Plot modal

- Unique modal and action IDs for LiveView tests.
- Plot number and status badge.
- Formatted KES price, or “Enquire for pricing” when absent.
- Area in square metres and acres.
- Collection and feature chips.
- Price per square metre when a price exists.
- Optional public note.
- Purchase enquiry action.
- Escape-key close, focus trapping, focus return, and backdrop close.
- URL patch such as `/?plot=23` so a plot can be linked and browser history behaves correctly.

## 5. Domain model

### `plots`

| Field | Type | Notes |
| --- | --- | --- |
| `plot_number` | integer | Required, unique, 1–57 |
| `size_sqm` | integer | Required, positive |
| `acres` | decimal | Required; preserve catalogue precision |
| `collection` | enum/string | `signature`, `premier`, `select`, `estate_acre`, `bungalow` |
| `status` | enum/string | `available`, `booked`, `reserved`, `sold`, `development` |
| `price_kes` | integer/bigint | Nullable for enquiry-only plots; store whole KES, never float |
| `features` | array of strings | Controlled values: city view, privacy, tea farms, water feature, green corridor, quiet inner-road position |
| `public_note` | text | Optional admin-managed copy |
| `map_shape` | map/json | Optional normalized SVG polygon points or hotspot geometry |
| timestamps | UTC datetime | Audit timestamps |

Validation and database constraints:

- Unique index on `plot_number`.
- Check constraints for positive area, acres, and price.
- Explicit allowed values for status and collection.
- Price is required for ordinary sellable catalogue plots and may be empty for bungalow/development inventory.
- Centralized display helpers for KES currency, acres, status labels, and features.

### `enquiries`

| Field | Type | Notes |
| --- | --- | --- |
| `plot_id` | foreign key | Required; retain enquiry history if plot status changes |
| `name` | string | Required |
| `email` | string | Required and format-validated |
| `phone` | string | Required; store as entered after safe normalization |
| `message` | text | Optional, length-limited |
| `state` | enum/string | `new`, `contacted`, `qualified`, `closed`, `spam` |
| `source` | string | Defaults to `website` |
| `email_delivery_state` | enum/string | `pending`, `sent`, `failed` |
| timestamps | UTC datetime | Submission and follow-up history |

Add basic abuse protection: hidden honeypot, server-side validation, submission throttling, and no sensitive details in logs.

### Admin authentication

Use Phoenix's generated authentication foundation and protect all `/admin` LiveViews with the appropriate authenticated `live_session` and `current_scope`. Add an explicit admin authorization check rather than treating every registered account as an administrator. Public registration should not be exposed.

## 6. Status behavior

| Status | Public label | Price shown | Purchase action |
| --- | --- | --- | --- |
| `available` | Available | Yes | Request to buy |
| `booked` | Booked | Optional | Enquire / join waitlist |
| `reserved` | Reserved | Optional | Enquire |
| `sold` | Sold | Optional, configurable | Disabled or general enquiry |
| `development` | To be developed | Usually no | Enquire for updates |

Statuses must never rely on colour alone. Every map shape and plot card includes a text label or icon plus text.

## 7. Seed data

Seed all 57 catalogue plots idempotently by `plot_number` so rerunning seeds updates known catalogue fields without creating duplicates.

Collection counts and prices from the catalogue:

- Plots 1–9: Bungalow House, no advertised land-only price.
- Signature (13): 13, 18, 23, 27, 31, 36, 41, 42, 43, 44, 47, 48, 54; KES 30M–35M.
- Premier (11): 14, 17, 24, 25, 28, 29, 37, 40, 49, 52, 53; KES 22M–25M.
- Select (17): 10, 11, 12, 15, 16, 26, 30, 32, 33, 34, 35, 38, 39, 45, 46, 50, 51; KES 17.5M–20M.
- Estate Acre (7): 19, 20, 21, 22, 55, 56, 57; KES 66M–70M.

The implementation seed file will transcribe the exact size, acreage, price, and feature values from catalogue pages 3–4. Add a seed-integrity test asserting:

- Exactly 57 unique plot numbers.
- Plot numbers cover 1 through 57 without gaps.
- Collection counts total correctly.
- Plots 1–9 have no catalogue price.
- All priced plots have positive prices and sizes.

## 8. Email and enquiry delivery

On submission:

1. Validate and insert the enquiry in a database transaction.
2. Send a plain-text and HTML notification through `Treesongs.Mailer` using Swoosh.
3. Address the email to a runtime-configured sales address, for example `TREESONGS_SALES_EMAIL`.
4. Include the plot number, current price/status snapshot, buyer details, message, and admin enquiry link.
5. Record delivery success or failure without deleting the enquiry.
6. Show the visitor a neutral success response that does not expose mail configuration.

Development uses Swoosh's local mailbox. Production adapter and sender-domain credentials will be configured once the destination email address and hosting environment are supplied.

## 9. Phoenix implementation outline

- `Treesongs.Properties` context for plots, filtering, status changes, and inventory summaries.
- `Treesongs.Properties.Plot` schema and migration.
- `Treesongs.Sales` context for enquiries and delivery-state changes.
- `Treesongs.Sales.Enquiry` schema and migration.
- `TreesongsWeb.PropertyLive.Index` for the public explorer, modal, filters, and enquiry form.
- `TreesongsWeb.Admin.PlotLive.Index` and `Form` for inventory management.
- `TreesongsWeb.Admin.EnquiryLive.Index/Show` for lead handling.
- Mailer module dedicated to sales notifications.
- Runtime configuration for sales recipient, sender identity, and production mail adapter.
- Public images stored under `priv/static/images`; only `app.js` and `app.css` bundles used.

LiveView collections will use streams. Forms will be built from `to_form/2`, use the shared `<.input>` component, and have stable unique DOM IDs. Pages will be wrapped in `<Layouts.app flash={@flash} current_scope={@current_scope}>` as appropriate.

## 10. Testing plan

Split major behavior into focused test files:

- `properties_test.exs`: plot validations, filters, status transitions, price updates, and inventory counts.
- `sales_test.exs`: enquiry validation, plot association, state transitions, and email-delivery bookkeeping.
- `property_live/index_test.exs`: explorer renders, filters work, plot modal opens/closes, sold status behavior, form errors, and successful enquiry.
- `admin/plot_live_test.exs`: authentication/authorization, plot edit form, status and price updates, and invalid input.
- `admin/enquiry_live_test.exs`: enquiry list, detail view, and workflow-state updates.
- Mailer tests: correct recipient, plot context, and buyer details.
- Seed integrity test for all 57 records.

Use element IDs and `has_element?/2`/`element/2` assertions rather than matching raw HTML or fragile marketing copy.

## 11. Delivery phases

### Phase 1 — Data foundation

- Generate migrations using `mix ecto.gen.migration`.
- Add schemas, contexts, constraints, exact 57-plot seed data, and domain tests.
- Generate and secure admin authentication.

### Phase 2 — Public sales experience

- Build responsive visual design, estate content, plot cards, filters, modal, and URL-addressable plot selection.
- Add the clean master-plan image and initial interactive overlay.
- Build and persist the purchase enquiry form.

### Phase 3 — Admin and email

- Build protected plot and enquiry management flows.
- Add email notification, local preview, failure handling, and runtime configuration.

### Phase 4 — Polish and verification

- Finish accurate SVG plot tracing when a clean numbered plan/vector source is available.
- Add empty/loading/error states, accessibility review, responsive refinement, and micro-interactions.
- Run focused tests throughout and finish with `mix precommit`, fixing all issues.

## 12. Acceptance criteria

- All 57 plots are present with catalogue-accurate metadata.
- Visitors can filter and inspect every plot on mobile and desktop.
- A plot's displayed status and price update immediately after an admin change.
- Plot details open in an accessible modal from both map and list.
- Enquiries are persisted and associated with the selected plot.
- A configured sales address receives an enquiry notification; mail failure does not lose the lead.
- Only authorized admins can access inventory and enquiry management.
- Status is communicated with text as well as colour.
- The interface is responsive, keyboard accessible, and consistent with the catalogue's visual identity.
- The full `mix precommit` task passes.

## 13. Inputs needed before production launch

- Sales notification email address.
- Admin user's name and email (credentials should be created securely, not committed).
- Decision on whether sold-plot prices remain publicly visible.
- Preferred phone/WhatsApp contact and business address for the footer.
- A clean, high-resolution numbered master plan, preferably SVG, PDF vector artwork, or CAD export, for precise clickable boundaries.
- Production hosting, domain, and outbound email provider details.

## 14. Out of scope for the first release

- Online payments or deposits.
- Legal reservation contracts and e-signatures.
- Customer accounts or buyer dashboards.
- Automated synchronization with a CRM.
- Multi-estate support.
- A general-purpose content management system.

