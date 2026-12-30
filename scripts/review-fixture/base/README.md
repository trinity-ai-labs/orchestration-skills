# Loan desk

Lends a workshop's tools to its members. Python 3.9 or later, standard library only.

```sh
python3 -m loandesk seed     # fill an empty database with sample members, tools and loans
python3 -m loandesk serve    # answer HTTP on the configured port
python3 -m loandesk archive  # send returned loans to the long-term archive
```

## Settings

`settings.json` holds the defaults. An environment variable, or a line in `.env`, wins over it.

| Variable | Setting |
|---|---|
| `LOANDESK_DATABASE_URL` | `sqlite:///<absolute path>`, or the address the shared database file is served from |
| `LOANDESK_PORT` | the port `serve` listens on |
| `LOANDESK_PAYMENT_KEY` | the key deposits are taken with |

## Rules

- A request names its member in the `X-Member-Token` header.
- Every tool has a required level from 1 to 12, and a member borrows only tools at or below their own level.
- A loan lasts seven days. Staff see every loan; a member sees their own.

## Requests

| Request | Who | Does |
|---|---|---|
| `GET /tools` | anyone signed in | lists the tools and how many are on the shelf |
| `GET /loans` | anyone signed in | lists loans |
| `POST /tools/<id>/borrow` | anyone signed in | borrows one |
| `POST /loans/<id>/return` | the borrower, or staff | puts it back |

Sample tokens after `seed`: `ada-token` (level 2), `ben-token` (level 9), `cam-token` (level 12, staff).
