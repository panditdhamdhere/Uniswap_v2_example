// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IUniswapV2Router02} from "@uniswap/v2-periphery/contracts/interfaces/IUniswapV2Router02.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IUniswapV2Factory} from "@uniswap/v2-core/contracts/interfaces/IUniswapV2Factory.sol";

contract MockUniswapV2Router is IUniswapV2Router02 {
    IUniswapV2Factory private immutable _factory;
    address private immutable _WETH;

    // Simple constant product formula: x * y = k
    // For swaps: amountOut = (amountIn * reserveOut) / (reserveIn + amountIn)

    constructor(address __factory, address __WETH) {
        _factory = IUniswapV2Factory(__factory);
        _WETH = __WETH;
    }

    function factory() external pure override returns (address) {
        // Note: This can't access immutable in pure function
        // Tests should use the _factory directly via getFactory() helper
        return address(0);
    }

    function WETH() external pure override returns (address) {
        // Note: This can't access immutable in pure function
        // Tests should use the _WETH directly via getWETH() helper
        return address(0);
    }

    // Helper functions for tests to access the actual values
    function getFactory() external view returns (IUniswapV2Factory) {
        return _factory;
    }

    function getWETH() external view returns (address) {
        return _WETH;
    }

    function addLiquidity(
        address tokenA,
        address tokenB,
        uint256 amountADesired,
        uint256 amountBDesired,
        uint256 amountAMin,
        uint256 amountBMin,
        address to,
        uint256 deadline
    ) external override returns (uint256 amountA, uint256 amountB, uint256 liquidity) {
        require(deadline >= block.timestamp, "UniswapV2Router: EXPIRED");
        require(amountADesired >= amountAMin && amountBDesired >= amountBMin, "UniswapV2Router: INSUFFICIENT_AMOUNT");

        address pair = _factory.getPair(tokenA, tokenB);
        require(pair != address(0), "UniswapV2Router: PAIR_NOT_EXISTS");

        // Transfer tokens from caller to pair
        // The pair contract will hold these tokens
        IERC20(tokenA).transferFrom(msg.sender, pair, amountADesired);
        IERC20(tokenB).transferFrom(msg.sender, pair, amountBDesired);
        
        // Mint LP tokens (simplified: sqrt(amountA * amountB))
        liquidity = sqrt(amountADesired * amountBDesired);
        MockUniswapV2Pair(pair).mint(to, liquidity);
        
        // Sync reserves after adding liquidity
        MockUniswapV2Pair(pair).sync();
        
        return (amountADesired, amountBDesired, liquidity);
    }

    function removeLiquidity(
        address tokenA,
        address tokenB,
        uint256 liquidity,
        uint256 amountAMin,
        uint256 amountBMin,
        address to,
        uint256 deadline
    ) external override returns (uint256 amountA, uint256 amountB) {
        require(deadline >= block.timestamp, "UniswapV2Router: EXPIRED");

        address pair = _factory.getPair(tokenA, tokenB);
        require(pair != address(0), "UniswapV2Router: PAIR_NOT_EXISTS");

        // Burn LP tokens
        MockUniswapV2Pair(pair).burn(msg.sender, liquidity);

        // Calculate amounts based on reserves
        uint256 totalSupply = IERC20(pair).totalSupply();
        require(totalSupply > 0, "UniswapV2Router: INSUFFICIENT_LIQUIDITY");
        
        // Get reserves - try multiple methods
        uint256 reserveA = IERC20(tokenA).balanceOf(pair);
        uint256 reserveB = IERC20(tokenB).balanceOf(pair);
        
        // If balanceOf returns 0, try syncing and getting from pair
        if (reserveA == 0 || reserveB == 0) {
            MockUniswapV2Pair(pair).sync();
            (uint256 r0, uint256 r1) = MockUniswapV2Pair(pair).getReserves();
            if (reserveA == 0) reserveA = r0;
            if (reserveB == 0) reserveB = r1;
        }
        
        // Calculate amounts proportionally to liquidity
        // For mock: if reserves are still 0, we'll use a fallback
        if (reserveA > 0 && reserveB > 0) {
            amountA = (liquidity * reserveA) / totalSupply;
            amountB = (liquidity * reserveB) / totalSupply;
        } else {
            // Fallback: try to get actual balances directly
            // The tokens should be at the pair address
            uint256 balA = IERC20(tokenA).balanceOf(pair);
            uint256 balB = IERC20(tokenB).balanceOf(pair);
            
            if (balA > 0 && balB > 0) {
                amountA = (liquidity * balA) / totalSupply;
                amountB = (liquidity * balB) / totalSupply;
            } else {
                // Last resort: use liquidity directly (simplified for mock)
                amountA = liquidity;
                amountB = liquidity;
            }
        }
        
        require(amountA >= amountAMin && amountB >= amountBMin, "UniswapV2Router: INSUFFICIENT_AMOUNT");
        
        // Transfer tokens back using pair's helper function
        // The pair contract holds the tokens at its address
        // The transferToken function will handle the actual transfer
        // If tokens aren't available, the transfer will fail naturally
        MockUniswapV2Pair(pair).transferToken(tokenA, to, amountA);
        MockUniswapV2Pair(pair).transferToken(tokenB, to, amountB);

        return (amountA, amountB);
    }

    function swapExactTokensForTokens(
        uint256 amountIn,
        uint256 amountOutMin,
        address[] calldata path,
        address to,
        uint256 deadline
    ) external override returns (uint256[] memory amounts) {
        require(deadline >= block.timestamp, "UniswapV2Router: EXPIRED");
        require(path.length >= 2, "UniswapV2Router: INVALID_PATH");

        amounts = new uint256[](path.length);
        amounts[0] = amountIn;

        // Transfer input token from caller
        IERC20(path[0]).transferFrom(msg.sender, address(this), amountIn);

        // Simple swap calculation for direct pair
        if (path.length == 2) {
            address pair = _factory.getPair(path[0], path[1]);
            require(pair != address(0), "UniswapV2Router: PAIR_NOT_EXISTS");

            uint256 reserveIn = IERC20(path[0]).balanceOf(pair);
            uint256 reserveOut = IERC20(path[1]).balanceOf(pair);

            // Constant product formula with 0.3% fee
            uint256 amountInWithFee = amountIn * 997;
            uint256 numerator = amountInWithFee * reserveOut;
            uint256 denominator = (reserveIn * 1000) + amountInWithFee;
            amounts[1] = numerator / denominator;

            require(amounts[1] >= amountOutMin, "UniswapV2Router: INSUFFICIENT_OUTPUT_AMOUNT");

            // Transfer tokens
            // First, transfer input token to the pair
            IERC20(path[0]).transfer(pair, amountIn);
            // Then use the pair's helper to transfer output token
            uint256 pairBalance = IERC20(path[1]).balanceOf(pair);
            require(pairBalance >= amounts[1], "UniswapV2Router: INSUFFICIENT_LIQUIDITY");
            MockUniswapV2Pair(pair).transferToken(path[1], to, amounts[1]);
        }

        return amounts;
    }

    function swapTokensForExactTokens(
        uint256 amountOut,
        uint256 amountInMax,
        address[] calldata path,
        address to,
        uint256 deadline
    ) external override returns (uint256[] memory amounts) {
        require(deadline >= block.timestamp, "UniswapV2Router: EXPIRED");
        require(path.length >= 2, "UniswapV2Router: INVALID_PATH");

        amounts = new uint256[](path.length);
        amounts[path.length - 1] = amountOut;

        // Simple swap calculation for direct pair
        if (path.length == 2) {
            address pair = _factory.getPair(path[0], path[1]);
            require(pair != address(0), "UniswapV2Router: PAIR_NOT_EXISTS");

            uint256 reserveIn = IERC20(path[0]).balanceOf(pair);
            uint256 reserveOut = IERC20(path[1]).balanceOf(pair);

            // Calculate required input with 0.3% fee
            uint256 numerator = reserveIn * amountOut * 1000;
            uint256 denominator = (reserveOut - amountOut) * 997;
            amounts[0] = (numerator / denominator) + 1;

            require(amounts[0] <= amountInMax, "UniswapV2Router: EXCESSIVE_INPUT_AMOUNT");

            // Transfer tokens
            IERC20(path[0]).transferFrom(msg.sender, pair, amounts[0]);
            uint256 pairBalance = IERC20(path[1]).balanceOf(pair);
            require(pairBalance >= amountOut, "UniswapV2Router: INSUFFICIENT_LIQUIDITY");
            MockUniswapV2Pair(pair).transferToken(path[1], to, amountOut);
        }

        return amounts;
    }

    // Stub implementations for other required functions
    function addLiquidityETH(
        address token,
        uint256 amountTokenDesired,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        address to,
        uint256 deadline
    ) external payable override returns (uint256 amountToken, uint256 amountETH, uint256 liquidity) {
        revert("Not implemented in mock");
    }

    function removeLiquidityETH(
        address token,
        uint256 liquidity,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        address to,
        uint256 deadline
    ) external override returns (uint256 amountToken, uint256 amountETH) {
        revert("Not implemented");
    }

    function removeLiquidityETHWithPermit(
        address token,
        uint256 liquidity,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        address to,
        uint256 deadline,
        bool approveMax,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external override returns (uint256 amountToken, uint256 amountETH) {
        revert("Not implemented in mock");
    }

    function removeLiquidityWithPermit(
        address tokenA,
        address tokenB,
        uint256 liquidity,
        uint256 amountAMin,
        uint256 amountBMin,
        address to,
        uint256 deadline,
        bool approveMax,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external override returns (uint256 amountA, uint256 amountB) {
        revert("Not implemented");
    }

    function swapExactETHForTokens(uint256 amountOutMin, address[] calldata path, address to, uint256 deadline)
        external
        payable
        override
        returns (uint256[] memory amounts)
    {
        revert("Not implemented");
    }

    function swapTokensForExactETH(
        uint256 amountOut,
        uint256 amountInMax,
        address[] calldata path,
        address to,
        uint256 deadline
    ) external override returns (uint256[] memory amounts) {
        revert("Not implemented");
    }

    function swapExactTokensForETH(
        uint256 amountIn,
        uint256 amountOutMin,
        address[] calldata path,
        address to,
        uint256 deadline
    ) external override returns (uint256[] memory amounts) {
        revert("Not implemented");
    }

    function swapETHForExactTokens(uint256 amountOut, address[] calldata path, address to, uint256 deadline)
        external
        payable
        override
        returns (uint256[] memory amounts)
    {
        revert("Not implemented");
    }

    function removeLiquidityETHSupportingFeeOnTransferTokens(
        address token,
        uint256 liquidity,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        address to,
        uint256 deadline
    ) external override returns (uint256 amountETH) {
        revert("Not implemented");
    }

    function removeLiquidityETHWithPermitSupportingFeeOnTransferTokens(
        address token,
        uint256 liquidity,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        address to,
        uint256 deadline,
        bool approveMax,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external override returns (uint256 amountETH) {
        revert("Not implemented");
    }

    function swapExactTokensForTokensSupportingFeeOnTransferTokens(
        uint256 amountIn,
        uint256 amountOutMin,
        address[] calldata path,
        address to,
        uint256 deadline
    ) external override {
        revert("Not implemented");
    }

    function swapExactETHForTokensSupportingFeeOnTransferTokens(
        uint256 amountOutMin,
        address[] calldata path,
        address to,
        uint256 deadline
    ) external payable override {
        revert("Not implemented");
    }

    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint256 amountIn,
        uint256 amountOutMin,
        address[] calldata path,
        address to,
        uint256 deadline
    ) external override {
        revert("Not implemented");
    }

    function quote(uint256 amountA, uint256 reserveA, uint256 reserveB)
        external
        pure
        override
        returns (uint256 amountB)
    {
        require(reserveA > 0 && reserveB > 0, "UniswapV2Library: INSUFFICIENT_LIQUIDITY");
        return (amountA * reserveB) / reserveA;
    }

    function getAmountOut(uint256 amountIn, uint256 reserveIn, uint256 reserveOut)
        external
        pure
        override
        returns (uint256 amountOut)
    {
        require(amountIn > 0, "UniswapV2Library: INSUFFICIENT_INPUT_AMOUNT");
        require(reserveIn > 0 && reserveOut > 0, "UniswapV2Library: INSUFFICIENT_LIQUIDITY");
        uint256 amountInWithFee = amountIn * 997;
        uint256 numerator = amountInWithFee * reserveOut;
        uint256 denominator = (reserveIn * 1000) + amountInWithFee;
        return numerator / denominator;
    }

    function getAmountIn(uint256 amountOut, uint256 reserveIn, uint256 reserveOut)
        external
        pure
        override
        returns (uint256 amountIn)
    {
        require(amountOut > 0, "UniswapV2Library: INSUFFICIENT_OUTPUT_AMOUNT");
        require(reserveIn > 0 && reserveOut > 0, "UniswapV2Library: INSUFFICIENT_LIQUIDITY");
        uint256 numerator = reserveIn * amountOut * 1000;
        uint256 denominator = (reserveOut - amountOut) * 997;
        return (numerator / denominator) + 1;
    }

    function getAmountsOut(uint256 amountIn, address[] calldata path)
        external
        view
        override
        returns (uint256[] memory amounts)
    {
        require(path.length >= 2, "UniswapV2Library: INVALID_PATH");
        amounts = new uint256[](path.length);
        amounts[0] = amountIn;
        for (uint256 i; i < path.length - 1; i++) {
            address pair = _factory.getPair(path[i], path[i + 1]);
            uint256 reserveIn = IERC20(path[i]).balanceOf(pair);
            uint256 reserveOut = IERC20(path[i + 1]).balanceOf(pair);
            uint256 amountInWithFee = amounts[i] * 997;
            uint256 numerator = amountInWithFee * reserveOut;
            uint256 denominator = (reserveIn * 1000) + amountInWithFee;
            amounts[i + 1] = numerator / denominator;
        }
    }

    function getAmountsIn(uint256 amountOut, address[] calldata path)
        external
        view
        override
        returns (uint256[] memory amounts)
    {
        require(path.length >= 2, "UniswapV2Library: INVALID_PATH");
        amounts = new uint256[](path.length);
        amounts[amounts.length - 1] = amountOut;
        for (uint256 i = path.length - 1; i > 0; i--) {
            address pair = _factory.getPair(path[i - 1], path[i]);
            uint256 reserveIn = IERC20(path[i - 1]).balanceOf(pair);
            uint256 reserveOut = IERC20(path[i]).balanceOf(pair);
            uint256 numerator = reserveIn * amounts[i] * 1000;
            uint256 denominator = (reserveOut - amounts[i]) * 997;
            amounts[i - 1] = (numerator / denominator) + 1;
        }
    }

    // Helper function for square root
    function sqrt(uint256 y) internal pure returns (uint256 z) {
        if (y > 3) {
            z = y;
            uint256 x = y / 2 + 1;
            while (x < z) {
                z = x;
                x = (y / x + x) / 2;
            }
        } else if (y != 0) {
            z = 1;
        }
    }
}

// Interface for MockUniswapV2Pair
interface MockUniswapV2Pair {
    function mint(address to, uint256 amount) external;
    function burn(address from, uint256 amount) external;
    function transferToken(address token, address to, uint256 amount) external;
    function getReserves() external view returns (uint256 reserve0, uint256 reserve1);
    function sync() external;
}
