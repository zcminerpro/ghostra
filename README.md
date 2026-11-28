<p align="center"><img src="brand/ghostra-mark.svg" width="120" alt="GHOSTRA"></p>

<h1 align="center">GHOSTRA</h1>

<p align="center"><b>Private payments on Robinhood Chain.</b><br>
One link. A new address for every payment. Withdrawals that pay their own gas.</p>

<p align="center"><a href="https://ghostra.xyz">ghostra.xyz</a> · <a href="https://x.com/useghostra">@useghostra</a></p>

---

## Why

On Robinhood Chain, like on every EVM chain, an address is a public ledger page. Share it once and anyone can read your balance, your history and every wallet that ever paid you.

GHOSTRA gives you one link, `ghostra.xyz/@yourname`. Every payment sent through it lands at a fresh one-time address that only you can open. To anyone watching the chain, the payments go to strangers.

## How it works

GHOSTRA implements [ERC-5564](https://eips.ethereum.org/EIPS/eip-5564) stealth addresses, scheme 1 (secp256k1 with view tags). Everything that touches keys runs in the browser.

**1. You get a link.** Your wallet signs one message (free, not a transaction). The browser derives two keys from that signature:

```
s, v  = spending key, viewing key   (private, never leave the page)
S = s·G,  V = v·G                   (public)
meta-address = st:eth:0x<S><V>      (published under your name)
```

**2. The payer makes a new address.** For every payment the payer's browser picks a random `r` and computes:

```
R = r·G
h = keccak256(r·V)
P = S + h·G          -> the one-time address
```

One transaction (through Multicall3) sends the ETH to `P` and posts a public note with `R` and a one-byte view tag to the ERC-5564 Announcer.

**3. Your vault finds it.** Your browser reads the notes and checks each one with the viewing key:

```
h = keccak256(v·R)          view tag filters out ~255 of 256 notes cheaply
p = s + h                   private key of the one-time address
p·G == P                    -> it is yours
```

**4. Withdraw without gas.** The vault signs EIP-1559 transactions with each one-time key, right in the page. Gas is paid out of the payment itself, so your main wallet needs no ETH and is never linked by a funding transfer.

## Contracts

GHOSTRA deploys no contract of its own. A payment only touches public contracts already live on Robinhood Chain (chain id 4663):

| Contract | Address |
| --- | --- |
| ERC-5564 Announcer | [`0x55649E01B5Df198D18D95b5cc5051630cfD45564`](https://robinhoodchain.blockscout.com/address/0x55649E01B5Df198D18D95b5cc5051630cfD45564) |
| ERC-6538 Registry | [`0x6538E6bf4B0eBd30A8Ea093027Ac2422ce5d6538`](https://robinhoodchain.blockscout.com/address/0x6538E6bf4B0eBd30A8Ea093027Ac2422ce5d6538) |
| Multicall3 | [`0xcA11bde05977b3631167028862bE2a173976CA11`](https://robinhoodchain.blockscout.com/address/0xcA11bde05977b3631167028862bE2a173976CA11) |

## Cost

| Action | Who pays | Gas | At 0.02 gwei |
| --- | --- | --- | --- |
| Get a link | nobody | 0 (two signatures) | free |
| Private payment (pay + announce) | payer | ~72,000 | ~0.0000015 ETH |
| Withdraw one payment | the payment itself | 21,000 | ~0.0000004 ETH |

GHOSTRA takes no fee.

## Privacy model

**Hidden:** who received a payment, which payments belong together, the recipient's balance and history.

**Still public:** who paid and how much. Where you withdraw to: sending everything to your main wallet links the payments to it, so withdraw to a fresh address.

**Your signature is your key.** Anyone holding the GHOSTRA signature can derive your keys. Sign it only on ghostra.xyz. The site keeps it in `sessionStorage` for the open tab only.

**The server** maps names to meta-addresses and caches public chain data. It never sees keys, signatures used for keys, payments or balances, and it never returns the wallet behind a name.

## Run locally

Node 20 or newer, no build step.

```
npm test                    # core crypto + API
node test/server.mjs        # http://127.0.0.1:8786, in-memory names, real chain
```

On Windows, double-click `Start GHOSTRA.bat`.

End-to-end test with a mocked wallet and a fake chain (Python + Playwright):

```
node test/e2e-server.mjs 8797 &
cd test && python3 e2e.py
```

## Deploy

Netlify, from this repository: publish directory `site`, functions `netlify/functions` (already set in `netlify.toml`). Names and network data are stored in Netlify Blobs.

## Layout

```
site/
  ghostra-core.js    keccak, secp256k1, ABI, ERC-5564 stealth math, EIP-1559 signing. No dependencies.
  home.js            claim a link, the two-view demo, live network data
  pay.js             pay @name privately
  vault.js           scan notes, balances, withdraw all
  index.html  u.html  vault.html  ghostra.css
netlify/functions/
  api.mjs            names -> meta-addresses, cached network stats
test/                unit, API and end-to-end tests, local server
brand/               logo
```

## Status

Early and unaudited. The cryptography follows a public standard and the contracts are shared, but the GHOSTRA code is new. Start with small amounts.

`$GHOSTRA` on Pons: [`0xc15e531246dd7278cbf89cd454789429c59bd40e`](https://robinhoodchain.blockscout.com/token/0xc15e531246dd7278cbf89cd454789429c59bd40e). This is the only official contract address, as published on ghostra.xyz and by [@useghostra](https://x.com/useghostra) on X. GHOSTRA is not affiliated with Robinhood Markets.

## License

MIT
