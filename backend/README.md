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

In the same terminal, before starting the server:

```bash
export ASTROVA_ADMIN_TOKEN=$(python -c 'import secrets; print(secrets.token_urlsafe(32))')
echo $ASTROVA_ADMIN_TOKEN   # paste this into the sign-in box
uvicorn app.main:app --reload
```

Then open http://localhost:5173/admin. Never commit the token.

## Catalog

Add products at http://localhost:5173/admin under **Manage Catalog**. In development they are
saved to `backend/catalog.db` and photos to `backend/uploads/` (neither is committed).
The catalog is switched off in production until a real database and S3 are added.

## Checkout

Payments use Stripe Checkout. Copy your **test** secret key from the Stripe dashboard, then in
the server's terminal:

```bash
export STRIPE_SECRET_KEY=sk_test_...   # never commit it
```

Test card: 4242 4242 4242 4242, any future date, any CVC. Paid orders appear in the Stripe
dashboard; the site does not keep its own order records yet (that needs a Stripe webhook).
