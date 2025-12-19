## Frontend (Next.js) – Uniswap V2 on Base Sepolia

This `frontend` app is a modern Next.js (App Router) UI to interact with:

- `ERC20TokenA`
- `ERC20TokenB`
- `UniswapV2Swap`

deployed on **Base Sepolia**.

### Stack

- **Next.js 14** (App Router, TypeScript)
- **Tailwind CSS** for styling
- **wagmi + viem** for EVM RPC & React hooks

### 1. Install dependencies

From the repo root:

```bash
cd frontend
npm install
```

or

```bash
pnpm install
```

### 2. Configure environment variables

Create `frontend/.env.local`:

```bash
cd frontend
cp .env.local.example .env.local    # if you create that file, or just touch it
```

Add the addresses printed by `Deploy.s.sol`:

```env
NEXT_PUBLIC_TOKEN_A_ADDRESS=0x...   # ERC20TokenA
NEXT_PUBLIC_TOKEN_B_ADDRESS=0x...   # ERC20TokenB
NEXT_PUBLIC_SWAP_ADDRESS=0x...      # UniswapV2Swap
```

> These are the addresses you see in the Forge deployment logs / `broadcast/Deploy.s.sol/.../run-latest.json`.

### 3. Run the dev server

```bash
cd frontend
npm run dev
```

Then open `http://localhost:3000`.

### 4. What the UI does

- **Header**
  - Shows dapp title and a **Connect Wallet** button (uses the injected connector – MetaMask, Rabby, etc.).

- **Token Info**
  - Reads `name`, `symbol`, `totalSupply`, and **your balance** for Token A and Token B using `erc20Abi`.

- **Swap**
  - Approves Token A to `UniswapV2Swap`.
  - Calls `swapTokens(tokenA, tokenB, amountIn, amountOutMin, to, deadline)`.

- **Liquidity**
  - Approves Token A and Token B to `UniswapV2Swap`.
  - Calls `addLiquidity` and `removeLiquidity` on the swap contract.

All reads/writes are done via `wagmi` (`useReadContract`, `useWriteContract`) against the **Base Sepolia** chain.

### 5. Notes / Next steps

- This is a **minimal reference UI**; feel free to:
  - Add form validation and better error/success toasts.
  - Surface pair address and LP token balances.
  - Add support for swapping in both directions (A→B, B→A) and for `swapTokensForExact`.
- If you change the Solidity interfaces (function names/signatures), update `frontend/lib/contracts.ts` accordingly.


