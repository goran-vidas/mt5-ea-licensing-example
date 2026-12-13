# MT5 EA licence check: a free, minimal example

How an MT5 Expert Advisor can check a licence key online before it trades, in about
100 lines: a small MQL5 include, an example EA, and a tiny Python server with no
dependencies. Use it to learn the idea or as a starting point.

**Not for selling an EA as it is.** Read "What this example does not do" below.

## Try it in 10 minutes (Windows)

1. Install Python 3.10+ from python.org. In the `server` folder run:

   ```
   py simple_server.py
   ```

   It listens on `http://127.0.0.1` (port 80: MetaTrader's WebRequest only uses ports 80 and
   443) and creates `keys.json` from `keys.example.json`.
2. In MetaTrader 5: **Tools → Options → Expert Advisors**, tick *Allow WebRequest for listed
   URL* and add `http://127.0.0.1`.
3. Copy the folder `mql5/Experts/SimpleLicensedEA` into your data folder
   (**File → Open Data Folder → MQL5 → Experts**), compile `SimpleLicensedEA.mq5` in MetaEditor
   and attach it to a chart on a demo account. The chart shows `Licence: VALID`.
4. In `server/keys.json` set `"active": false` for `DEMO-1111-2222`, set *RecheckMinutes* to 1
   and watch the EA stop: `Licence: INVALID:revoked`.

Test keys in `keys.example.json`: any account, bound to account 12345678, expired, revoked.
Without MetaTrader you can test the server in a browser on another port:
`py simple_server.py 8080`, then open `http://127.0.0.1:8080/check?key=DEMO-1111-2222&account=1`.

## How it works

1. The EA sends the key and the account number: `GET /check?key=...&account=...`
2. The server looks the key up in `keys.json`: exists, active, not expired, right account.
3. It answers `OK` or `INVALID:<reason>`. The EA trades only after `OK`, and checks again
   every *RecheckMinutes* (after 1 minute if the server could not be reached).

## What this example does not do

It is deliberately short, so it is **easy to defeat**. Before you sell an EA you need at least:

| Problem | This example | What a real licensing system needs |
|---|---|---|
| Anyone can run a fake server that always says `OK` | not protected | answers signed with a secret (HMAC) and a fresh nonce per request |
| Server down = all your buyers stop trading | stops at once | a grace period that also survives a terminal restart |
| One key shared by ten people | only if you bind the account by hand | automatic binding of the first N accounts, alerts for sharing |
| Cracked EA works without your server | works | values the EA needs sent only from the server |
| Plain HTTP | yes | HTTPS on your own domain |
| Selling on Gumroad or Payhip | you copy keys by hand | buyers' receipt keys activate by themselves, refunds switch them off |
| Managing buyers | edit a JSON file | admin page, search, expiry, CSV export, notifications |
| Trials and tiers | no | demo-only trials, real-only, broker lock, Basic/Pro parameters |

## The full version

**EA License Kit** does everything in the right-hand column for MetaTrader 5: a licence
server with an admin page (Python, FastAPI, SQLite, one-command VPS install with HTTPS),
an MQL5 client with signed answers and a grace period, automatic Gumroad and Payhip key
activation, full source code, one payment of 149 USD, no monthly fee.
Companies can order installation or integration into their EA as a separate service (info@majstoraj.hr).

→ [EA License Kit on Gumroad](https://majstoraj.gumroad.com/l/ea-license-kit)

The example in this repository is independent, much simpler code, written for learning.

## Licence

MIT, see [LICENSE](LICENSE). Questions: info@majstoraj.hr
