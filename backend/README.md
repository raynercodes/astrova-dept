# ASTROVA API

```bash
cd backend
source .venv/bin/activate          # Git Bash on Windows: source .venv/Scripts/activate
uvicorn app.main:app --reload      # http://127.0.0.1:8000/health
pytest
```

Newsletter signups are saved to `backend/subscribers.db` in development (not committed).
Signups are switched off in production until a real database is added.

## Admin page

Open http://localhost:5173/admin. For now, any password signs you in on your own computer.
To require a specific one, set it before starting the server:

```bash
export ASTROVA_ADMIN_PASSWORD='choose-something'
```

Outside local development the admin stays closed unless a password of 32 or more
characters is set. Replace this with real accounts before going online.

## Catalog

Add products at http://localhost:5173/admin under **Manage Catalog**. In development they are
saved to `backend/catalog.db` and photos to `backend/uploads/` (neither is committed).
**Photos by color:** upload photos under each color, when adding a product or later under Edit
Catalog and Inventory. The first photo of a color is what shoppers see when they pick it.

**Collections:** create them under Manage Catalog; rename them and add or remove products under
Edit Catalog and Inventory. A product is in one collection at a time, and only collections with
products appear on the shop's Collections page.

The catalog is switched off in production until a real database and S3 are added.

## Checkout

Payments use Stripe Checkout. Copy your **test** secret key from the Stripe dashboard, then in
the server's terminal:

```bash
export STRIPE_SECRET_KEY=sk_test_...   # never commit it
```

Test card: 4242 4242 4242 4242, any future date, any CVC. Paid orders appear in the Stripe
dashboard; the site does not keep its own order records yet (that needs a Stripe webhook).

See app/config.py for the email settings; by default emails go to backend/outbox/ and nothing is sent.

## Customer accounts

Sign up and log in from the person icon next to the bag (`/signup`). In development
accounts are saved to `backend/accounts.db` (not committed). Passwords are stored only as
scrypt hashes, need 8+ characters, and five tries on one address lock it for 15 minutes.

Not built yet: password reset and email verification (both need real email sending), and
a production database. Accounts stay switched off in production until there is one.

**Orders** (`/orders`) shows what a customer bought while logged in, once Stripe
confirms the payment. Guest checkouts don't appear, and there is no shipping status yet.
Checkout needs your Stripe test key (see above). Each payment in Stripe is labelled with
the same order number the customer sees.

## Design rule

Anything important (order numbers, amounts, emails, policy terms) uses the plain font
(`--sans`). The serif is only for page titles and decoration.

## Name, birthday and age

After signing up, customers give a name and birthday. Under 13: the account is deleted and
a 24 hour cookie blocks a retry (COPPA). The privacy policy and terms are plain text in
`frontend/src/pages/Privacy.tsx` and `Terms.tsx`. Keep them matching what the code does,
and have a lawyer read them before launch.
