# Deployment Guide for Base Sepolia

## Prerequisites

1. Install Foundry: https://book.getfoundry.sh/getting-started/installation
2. Set up your environment variables
3. Get testnet ETH on Base Sepolia

## Setup

1. Copy the example environment file:
```bash
cp .env.example .env
```

2. Edit `.env` and add your:
   - `PRIVATE_KEY`: Your wallet private key (without 0x prefix)
   - `BASE_SEPOLIA_RPC_URL`: Base Sepolia RPC endpoint (default: https://sepolia.base.org)
   - `ETHERSCAN_KEY`: Your Etherscan API key for contract verification

## Deploy Contracts

Deploy all contracts to Base Sepolia:

```bash
forge script script/Deploy.s.sol:DeployScript --rpc-url base_sepolia --broadcast --verify
```

Or deploy without verification:

```bash
forge script script/Deploy.s.sol:DeployScript --rpc-url base_sepolia --broadcast
```

## Verify Contracts (if not done during deployment)

```bash
forge verify-contract <CONTRACT_ADDRESS> <CONTRACT_NAME> --chain base-sepolia --etherscan-api-key $ETHERSCAN_KEY
```

## Contracts Deployed

- **ERC20TokenA**: Token A with symbol "TKNA"
- **ERC20TokenB**: Token B with symbol "TKNB"  
- **UniswapV2Swap**: Main swap contract that interacts with Uniswap V2 on Sepolia

## Usage

After deployment, you can interact with the contracts:

1. Create a pair between TokenA and TokenB
2. Add liquidity to the pair
3. Swap tokens
4. Remove liquidity

## Notes

- The UniswapV2Swap contract uses hardcoded Sepolia Uniswap V2 Factory and Router addresses
- Make sure you have sufficient testnet ETH for gas fees
- Contract addresses will be printed to console after deployment

