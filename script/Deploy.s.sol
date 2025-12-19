// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {ERC20TokenA} from "../src/ERC20TokenA.sol";
import {ERC20TokenB} from "../src/ERC20TokenB.sol";
import {uniswapV2Swap as UniswapV2Swap} from "../src/UniswapV2Swap.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        console.log("Deploying contracts to Base Sepolia...");
        console.log("Deployer address:", vm.addr(deployerPrivateKey));

        // Deploy ERC20 tokens
        console.log("\nDeploying ERC20TokenA...");
        ERC20TokenA tokenA = new ERC20TokenA();
        console.log("ERC20TokenA deployed at:", address(tokenA));
        console.log("TokenA name:", tokenA.name());
        console.log("TokenA symbol:", tokenA.symbol());
        console.log("TokenA total supply:", tokenA.totalSupply());

        console.log("\nDeploying ERC20TokenB...");
        ERC20TokenB tokenB = new ERC20TokenB();
        console.log("ERC20TokenB deployed at:", address(tokenB));
        console.log("TokenB name:", tokenB.name());
        console.log("TokenB symbol:", tokenB.symbol());
        console.log("TokenB total supply:", tokenB.totalSupply());

        // Deploy UniswapV2Swap contract
        console.log("\nDeploying UniswapV2Swap...");
        UniswapV2Swap swapContract = new UniswapV2Swap();
        console.log("UniswapV2Swap deployed at:", address(swapContract));
        console.log("Factory address: 0xF62c03E08ada871A0bEb309762E260a7a6a880E6");
        console.log("Router address: 0xeE567Fe1712Faf6149d80dA1E6934E354124CfE3");

        vm.stopBroadcast();

        console.log("\n=== Deployment Summary ===");
        console.log("ERC20TokenA:", address(tokenA));
        console.log("ERC20TokenB:", address(tokenB));
        console.log("UniswapV2Swap:", address(swapContract));
        console.log("\nDeployment completed successfully!");
    }
}

