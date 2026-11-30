<div align="center">
  <img src="priv/static/images/logo.svg" alt="Treesongs" width="360">
  <br><br>
  <p><strong>Live among the trees. Wake up to the tea hills.</strong></p>
  <p>A visual land-sales experience for the Treesongs residential estate in Limuru, Kenya.</p>
</div>

![Treesongs estate among Limuru's tea hills](priv/static/images/estate/hero-1600.webp)

## About Treesongs

Treesongs is a 45-acre, master-planned residential estate set among Limuru's tea farms. This Phoenix LiveView application gives prospective buyers a clear way to explore the estate's 57 plots, compare their features and prices, check live availability, and send a purchase enquiry.

The application also provides a secure administrative workspace for managing plot prices, availability, and incoming enquiries without editing code.

| Estate | Inventory | Plot sizes | Setting |
| --- | ---: | --- | --- |
| Limuru, Kenya | 57 plots | Half-acre and full-acre | Tea farms, water features, green corridors, and city views |

> Prices, sizes, features, approvals, and availability are subject to final confirmation. The public website is a sales catalogue and does not constitute an offer.

## Experience

### For buyers

- Explore every plot through a responsive visual master plan and inventory view.
- Filter by availability, collection, size, features, and price.
- Open a plot to see its area, collection, features, price, and price per square metre.
- Share a direct link to a selected plot.
- Submit a purchase enquiry without creating an account.
- Browse comfortably on desktop, tablet, and mobile with keyboard-accessible controls.

### For the sales team

- Passwordless, email-based admin sign-in.
- Protected plot and enquiry management routes.
- Dynamic price, status, collection, feature, and public-note updates.
- Inventory totals and status filtering.
- Enquiry workflow from new lead through contacted, qualified, closed, or spam.
- Email notifications with the selected plot and buyer details.

<table>
  <tr>
    <td width="50%"><img src="priv/static/images/estate/arrival-800.webp" alt="Landscaped arrival at Treesongs"></td>
    <td width="50%"><img src="priv/static/images/estate/pond-800.webp" alt="Treesongs homes beside a water feature"></td>
  </tr>
  <tr>
    <td align="center"><em>A landscaped arrival</em></td>
    <td align="center"><em>Homes shaped around water and greenery</em></td>
  </tr>
</table>

## Plot catalogue

The database is seeded from the Treesongs selling catalogue. Seeds are idempotent: rerunning them fills missing catalogue records without overwriting later admin changes.

| Collection | Plots | Catalogue pricing |
| --- | ---: | ---: |
| Signature | 13 | KES 30M–35M |
| Premier | 11 | KES 22M–25M |
| Select | 17 | KES 17.5M–20M |
| Estate Acre | 7 | KES 66M–70M |
| Bungalow House | 9 | Enquire for package pricing |

Each plot can be assigned one of five public statuses:

- **Available** — open for purchase enquiries.
- **Booked** — currently held, with enquiries still accepted.
- **Reserved** — allocated or reserved.
- **Sold** — no longer available.
- **In development** — not yet offered as ordinary land inventory.

## Technology

- [Elixir](https://elixir-lang.org/) 1.17+
- [Phoenix](https://www.phoenixframework.org/) 1.8
- [Phoenix LiveView](https://hexdocs.pm/phoenix_live_view/) for real-time public and admin interfaces
- PostgreSQL with Ecto
- Tailwind CSS 4 and esbuild
- Swoosh with Req-backed Mailgun delivery
- Bandit web server
- ExUnit, Phoenix.LiveViewTest, and LazyHTML

```mermaid
flowchart LR
  Visitor[Buyer] --> Public[Public plot explorer]
  Admin[Sales administrator] --> Auth[Passwordless sign-in]
  Auth --> Backoffice[Admin workspace]
  Public --> Properties[Properties context]
  Backoffice --> Properties
  Public --> Sales[Sales context]
  Backoffice --> Sales
  Properties --> DB[(PostgreSQL)]
  Sales --> DB
  Sales --> Mailer[Swoosh mailer]
  Mailer --> Inbox[Sales inbox]
```

## Local development

### Requirements

- Elixir `~> 1.17`
- Erlang/OTP compatible with the installed Elixir version
- PostgreSQL running locally
- A browser; Node.js is not required for the default Phoenix-managed asset tooling

The default development database credentials are `postgres` / `postgres` on `localhost`. Adjust [config/dev.exs](config/dev.exs) if your local PostgreSQL setup differs.

### Install and run

```bash
mix setup
mix treesongs.admin you@example.com
mix phx.server
```

Open [http://localhost:8790](http://localhost:8790).

`mix setup` installs dependencies, creates and migrates the database, seeds all 57 plots, and builds the assets. The admin command creates or promotes the supplied email address. In development, its passwordless sign-in email appears in the local mailbox at [http://localhost:8790/dev/mailbox](http://localhost:8790/dev/mailbox).

### Useful routes

| Route | Purpose | Access |
| --- | --- | --- |
| `/` | Public estate and plot explorer | Public |
| `/users/log-in` | Passwordless admin sign-in | Public |
| `/admin/plots` | Plot inventory and editing | Admin |
| `/admin/enquiries` | Buyer enquiry management | Admin |
| `/dev/mailbox` | Local email previews | Development only |
| `/dev/dashboard` | Phoenix LiveDashboard | Development only |

### Useful commands

```bash
mix test                         # run the test suite
mix test --failed                # rerun previously failing tests
mix format                       # format Elixir and HEEx files
mix assets.build                 # rebuild CSS and JavaScript
mix precommit                    # compile, check deps, format, and test
mix treesongs.admin EMAIL        # create or promote an administrator
```

Run `mix precommit` before committing changes.

## Configuration

### Development

Development uses Swoosh's local adapter. No external mail account is necessary. Optional contact and display configuration can be supplied through the same environment variables used in production.

### Production

The deployed site defaults to `treesongslimuru.com`; override it with `PHX_HOST`. Keep the host aligned with `priv/static/robots.txt` and `priv/static/sitemap.xml`.

| Variable | Required | Purpose |
| --- | :---: | --- |
| `DATABASE_URL` | Yes | PostgreSQL connection URL |
| `SECRET_KEY_BASE` | Yes | Session and token signing secret |
| `PHX_HOST` | Recommended | Canonical public hostname |
| `PHX_SERVER` | For releases | Set to `true` to start the web server |
| `PORT` | No | HTTP port; defaults to `8790` |
| `TREESONGS_SALES_EMAIL` | Yes | Receives purchase-enquiry notifications |
| `TREESONGS_MAIL_FROM` | Yes | Verified sender email address |
| `MAILGUN_API_KEY` | Yes | Mailgun API credential |
| `MAILGUN_DOMAIN` | Yes | Verified Mailgun sending domain |
| `MAILGUN_BASE_URL` | No | Override for regions such as Mailgun EU |
| `TREESONGS_CONTACT_PHONE` | No | Public sales phone or WhatsApp number |
| `TREESONGS_CONTACT_ADDRESS` | No | Public business address; used with the phone setting |
| `TREESONGS_SHOW_SOLD_PRICES` | No | Set to `false` to hide sold-plot prices |
| `TREESONGS_TRUST_PROXY` | No | Set to `true` only behind a trusted proxy that manages `x-forwarded-for` |
| `TREESONGS_ADMIN_EMAIL` | No | Creates or promotes an admin while running seeds |

Generate a production secret with:

```bash
mix phx.gen.secret
```

Release-time migration and seed helpers live in `Treesongs.Release`. Outbound mail uses Mailgun by default and can be changed in [config/runtime.exs](config/runtime.exs).

## Project structure

```text
assets/                         Tailwind CSS and JavaScript
lib/treesongs/                  Accounts, properties, sales, and mailer domains
lib/treesongs_web/              LiveViews, components, routing, auth, and SEO
priv/repo/migrations/           Database migrations
priv/repo/seeds.exs             Idempotent 57-plot catalogue seed
priv/static/images/             Logos, social artwork, and estate imagery
test/                           Context, LiveView, auth, mailer, and SEO tests
projects.md                     Product scope and implementation decisions
```

The longer product and implementation brief is available in [projects.md](projects.md).

## Quality and safety

- Database constraints protect plot numbers, prices, sizes, and controlled status values.
- Enquiries are persisted before mail delivery, preventing a mail outage from losing leads.
- Public enquiry submissions include validation, a honeypot, and throttling.
- Admin routes require both authentication and explicit admin authorization.
- Plot states use text as well as colour for accessibility.
- Tests cover the catalogue, properties, enquiries, mail delivery, public LiveView, admin workflows, authentication, and SEO.

## Brand assets

The repository includes horizontal and stacked logos, light-background and dark-background variants, application icons, social artwork, and responsive estate images under `priv/static/images`.

<p align="center">
  <img src="priv/static/images/mark.svg" alt="Treesongs tree-line mark" width="96">
</p>

The visual system uses forest green, warm white, and restrained gold to reflect the estate's landscape and the supplied selling catalogue.
