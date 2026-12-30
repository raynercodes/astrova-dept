# ASTROVA DEPT.

**See beyond reality.** An art-driven fashion label: premium streetwear with surreal, cosmic artwork.

| Folder      | What it is                                   |
|-------------|----------------------------------------------|
| `frontend/` | React + Vite + TypeScript storefront          |
| `backend/`  | FastAPI API, ready to run on AWS Lambda       |

See each folder's README to run it.

## Your Privacy Choices (`/privacy-choices`)

Logged-in customers can see their email, name and birthday, fix the name, correct the birthday once,
stop list emails, and delete the account (password required). Deleting also removes their order history
rows and email list entry. Stripe keeps its own payment records. The routes are in `backend/app/privacy.py`
and only ever act on the account that owns the session.

## Admin: Accounts

The admin's Accounts screen lists customers, searches them, edits name and birthday, shows paid orders,
signs a customer out everywhere, and deletes an account with its order history and email list entry.
Passwords are one-way hashes and are never sent to the page. The routes are in
`backend/app/admin_accounts.py`. In local development with no `ASTROVA_ADMIN_PASSWORD` set, any
password signs in, so set one before showing the site to other devices on your network.
