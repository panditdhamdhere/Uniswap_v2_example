// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {ERC20TokenA} from "../src/ERC20TokenA.sol";
import {ERC20TokenB} from "../src/ERC20TokenB.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {MockUniswapV2Factory} from "./mocks/MockUniswapV2Factory.sol";
import {MockUniswapV2Router} from "./mocks/MockUniswapV2Router.sol";
import {
    IUniswapV2Factory
} from "@uniswap/v2-core/contracts/interfaces/IUniswapV2Factory.sol";
import {
    IUniswapV2Router02
} from "@uniswap/v2-periphery/contracts/interfaces/IUniswapV2Router02.sol";

// Testable version of UniswapV2Swap that accepts factory and router addresses
contract TestableUniswapV2Swap {
    IUniswapV2Factory public uniswap_v2_sepolia_factory;
    IUniswapV2Router02 public uniswap_v2_sepolia_router;

    event PairCreated(address indexed tokenA, address indexed tokenB);
    event LiquidityAdded(
        address indexed tokenA,
        address indexed tokenB,
        uint256 amountA,
        uint256 amountB,
        address indexed to
    );
    event LiquidityRemoved(
        address indexed tokenA,
        address indexed tokenB,
        uint256 amountA,
        uint256 amountB,
        address indexed to
    );

    constructor(address factory, address router) {
        uniswap_v2_sepolia_factory = IUniswapV2Factory(factory);
        uniswap_v2_sepolia_router = IUniswapV2Router02(router);
    }

    function createPair(
        address tokenA,
        address tokenB
    ) external returns (address) {
        require(
            tokenA != address(0) && tokenB != address(0),
            "Invalid token address"
        );
        require(tokenA != tokenB, "Tokens must be different");
        address pair = uniswap_v2_sepolia_factory.createPair(tokenA, tokenB);
        emit PairCreated(tokenA, tokenB);
        return pair;
    }

    function getPairAddress(
        address tokenA,
        address tokenB
    ) external view returns (address) {
        require(
            tokenA != address(0) && tokenB != address(0),
            "Invalid token address"
        );
        return uniswap_v2_sepolia_factory.getPair(tokenA, tokenB);
    }

    function addLiquidity(
        address tokenA,
        address tokenB,
        uint256 amountA,
        uint256 amountB,
        address to,
        uint256 deadline
    )
        external
        returns (uint256 amountAAdded, uint256 amountBAdded, uint256 liquidity)
    {
        require(
            tokenA != address(0) && tokenB != address(0),
            "Invalid token address"
        );
        require(
            amountA > 0 && amountB > 0 && to != address(0),
            "Amounts must be greater than zero and recipient address must be valid"
        );
        require(deadline > block.timestamp, "Deadline must be in the future");
        address pair = uniswap_v2_sepolia_factory.getPair(tokenA, tokenB);
        require(pair != address(0), "Pair does not exist");
        IERC20(tokenA).approve(address(uniswap_v2_sepolia_router), amountA);
        IERC20(tokenB).approve(address(uniswap_v2_sepolia_router), amountB);
        (
            uint256 _amountAAdded,
            uint256 _amountBAdded,
            uint256 _liquidity
        ) = uniswap_v2_sepolia_router.addLiquidity(
                tokenA,
                tokenB,
                amountA,
                amountB,
                0,
                0,
                to,
                deadline
            );
        emit LiquidityAdded(tokenA, tokenB, _amountAAdded, _amountBAdded, to);
        return (_amountAAdded, _amountBAdded, _liquidity);
    }

    function removeLiquidity(
        address tokenA,
        address tokenB,
        uint256 liquidity,
        address to,
        uint256 deadline
    ) external returns (uint256 amountA, uint256 amountB) {
        require(
            tokenA != address(0) && tokenB != address(0),
            "Invalid token address"
        );
        require(
            liquidity > 0 && to != address(0),
            "Liquidity and recipient address must be valid"
        );
        require(deadline > block.timestamp, "Deadline must be in the future");

        address pair = uniswap_v2_sepolia_factory.getPair(tokenA, tokenB);
        require(pair != address(0), "Pair does not exist");

        IERC20(pair).transferFrom(msg.sender, address(this), liquidity);
        IERC20(pair).approve(address(uniswap_v2_sepolia_router), liquidity);

        (amountA, amountB) = uniswap_v2_sepolia_router.removeLiquidity(
            tokenA,
            tokenB,
            liquidity,
            0,
            0,
            to,
            deadline
        );
        emit LiquidityRemoved(tokenA, tokenB, amountA, amountB, to);
        return (amountA, amountB);
    }

    function swapTokens(
        address tokenA,
        address tokenB,
        uint256 amountIn,
        uint256 amountOutMin,
        address to,
        uint256 deadline
    ) external returns (uint256 amountOut) {
        require(
            tokenA != address(0) && tokenB != address(0),
            "Invalid token address"
        );
        require(
            amountIn > 0 && to != address(0),
            "Amount must be greater than zero and recipient address must be valid"
        );
        require(deadline > block.timestamp, "Deadline must be in the future");
        address pair = uniswap_v2_sepolia_factory.getPair(tokenA, tokenB);
        require(pair != address(0), "Pair does not exist");
        IERC20(tokenA).transferFrom(msg.sender, address(this), amountIn);
        IERC20(tokenA).approve(address(uniswap_v2_sepolia_router), amountIn);
        address[] memory path = new address[](2);
        path[0] = tokenA;
        path[1] = tokenB;
        uint256[] memory amounts = uniswap_v2_sepolia_router
            .swapExactTokensForTokens(
                amountIn,
                amountOutMin,
                path,
                to,
                deadline
            );
        amountOut = amounts[1];
        return amountOut;
    }

    function swapTokensForExact(
        address tokenA,
        address tokenB,
        uint256 amountOut,
        uint256 amountInMax,
        address to,
        uint256 deadline
    ) external returns (uint256 amountIn) {
        require(
            tokenA != address(0) && tokenB != address(0),
            "Invalid token address"
        );
        require(
            amountOut > 0 && to != address(0),
            "Amount must be greater than zero and recipient address must be valid"
        );
        require(deadline > block.timestamp, "Deadline must be in the future");
        address pair = uniswap_v2_sepolia_factory.getPair(tokenA, tokenB);
        require(pair != address(0), "Pair does not exist");
        IERC20(tokenB).transferFrom(msg.sender, address(this), amountInMax);
        IERC20(tokenB).approve(address(uniswap_v2_sepolia_router), amountInMax);
        address[] memory path = new address[](2);
        path[0] = tokenB;
        path[1] = tokenA;
        uint256[] memory amounts = uniswap_v2_sepolia_router
            .swapTokensForExactTokens(
                amountOut,
                amountInMax,
                path,
                to,
                deadline
            );
        amountIn = amounts[0];
        return amountIn;
    }
}

contract UniswapV2SwapTest is Test {
    TestableUniswapV2Swap public swapContract;
    MockUniswapV2Factory public factory;
    MockUniswapV2Router public router;
    ERC20TokenA public tokenA;
    ERC20TokenB public tokenB;

    address public user = address(0x1);
    address public liquidityProvider = address(0x2);
    address public recipient = address(0x3);

    uint256 constant INITIAL_TOKEN_A = 100_000 * 10 ** 18;
    uint256 constant INITIAL_TOKEN_B = 1000_000 * 10 ** 16;

    function setUp() public {
        // Deploy tokens
        tokenA = new ERC20TokenA();
        tokenB = new ERC20TokenB();

        // Deploy mocks
        factory = new MockUniswapV2Factory();
        router = new MockUniswapV2Router(address(factory), address(0));

        // Deploy swap contract
        swapContract = new TestableUniswapV2Swap(
            address(factory),
            address(router)
        );

        // Setup users with tokens
        vm.prank(address(this));
        tokenA.transfer(user, 10_000 * 10 ** 18);
        tokenA.transfer(liquidityProvider, 50_000 * 10 ** 18);

        vm.prank(address(this));
        tokenB.transfer(user, 100_000 * 10 ** 16);
        tokenB.transfer(liquidityProvider, 500_000 * 10 ** 16);
    }

    // ============ createPair Tests ============

    function test_CreatePair_Success() public {
        address pair = swapContract.createPair(
            address(tokenA),
            address(tokenB)
        );

        assertNotEq(pair, address(0));
        assertEq(factory.getPair(address(tokenA), address(tokenB)), pair);
    }

    function test_CreatePair_EmitsEvent() public {
        vm.expectEmit(true, true, false, false);
        emit TestableUniswapV2Swap.PairCreated(
            address(tokenA),
            address(tokenB)
        );

        swapContract.createPair(address(tokenA), address(tokenB));
    }

    function test_CreatePair_InvalidTokenAddress_ZeroAddress() public {
        vm.expectRevert("Invalid token address");
        swapContract.createPair(address(0), address(tokenB));

        vm.expectRevert("Invalid token address");
        swapContract.createPair(address(tokenA), address(0));
    }

    function test_CreatePair_SameTokens() public {
        vm.expectRevert("Tokens must be different");
        swapContract.createPair(address(tokenA), address(tokenA));
    }

    function test_CreatePair_AlreadyExists() public {
        swapContract.createPair(address(tokenA), address(tokenB));

        vm.expectRevert();
        swapContract.createPair(address(tokenA), address(tokenB));
    }

    // ============ getPairAddress Tests ============

    function test_GetPairAddress_Success() public {
        address expectedPair = swapContract.createPair(
            address(tokenA),
            address(tokenB)
        );
        address pair = swapContract.getPairAddress(
            address(tokenA),
            address(tokenB)
        );

        assertEq(pair, expectedPair);
    }

    function test_GetPairAddress_NotCreated() public {
        address pair = swapContract.getPairAddress(
            address(tokenA),
            address(tokenB)
        );
        assertEq(pair, address(0));
    }

    function test_GetPairAddress_InvalidTokenAddress() public {
        vm.expectRevert("Invalid token address");
        swapContract.getPairAddress(address(0), address(tokenB));
    }

    // ============ addLiquidity Tests ============

    function test_AddLiquidity_Success() public {
        // Create pair first
        swapContract.createPair(address(tokenA), address(tokenB));

        uint256 amountA = 1000 * 10 ** 18;
        uint256 amountB = 10000 * 10 ** 16;
        uint256 deadline = block.timestamp + 1 hours;

        // Approve swap contract to spend tokens
        vm.prank(liquidityProvider);
        tokenA.approve(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.approve(address(swapContract), amountB);

        // Transfer tokens to swap contract first (since addLiquidity needs them)
        vm.prank(liquidityProvider);
        tokenA.transfer(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.transfer(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        (
            uint256 amountAAdded,
            uint256 amountBAdded,
            uint256 liquidity
        ) = swapContract.addLiquidity(
                address(tokenA),
                address(tokenB),
                amountA,
                amountB,
                liquidityProvider,
                deadline
            );

        assertEq(amountAAdded, amountA);
        assertEq(amountBAdded, amountB);
        assertGt(liquidity, 0);
    }

    function test_AddLiquidity_EmitsEvent() public {
        swapContract.createPair(address(tokenA), address(tokenB));

        uint256 amountA = 1000 * 10 ** 18;
        uint256 amountB = 10000 * 10 ** 16;
        uint256 deadline = block.timestamp + 1 hours;

        vm.prank(liquidityProvider);
        tokenA.approve(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.approve(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        tokenA.transfer(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.transfer(address(swapContract), amountB);

        vm.expectEmit(true, true, true, false);
        emit TestableUniswapV2Swap.LiquidityAdded(
            address(tokenA),
            address(tokenB),
            amountA,
            amountB,
            liquidityProvider
        );

        vm.prank(liquidityProvider);
        swapContract.addLiquidity(
            address(tokenA),
            address(tokenB),
            amountA,
            amountB,
            liquidityProvider,
            deadline
        );
    }

    function test_AddLiquidity_PairNotExists() public {
        uint256 amountA = 1000 * 10 ** 18;
        uint256 amountB = 10000 * 10 ** 16;
        uint256 deadline = block.timestamp + 1 hours;

        vm.expectRevert("Pair does not exist");
        swapContract.addLiquidity(
            address(tokenA),
            address(tokenB),
            amountA,
            amountB,
            liquidityProvider,
            deadline
        );
    }

    function test_AddLiquidity_InvalidTokenAddress() public {
        uint256 deadline = block.timestamp + 1 hours;

        vm.expectRevert("Invalid token address");
        swapContract.addLiquidity(
            address(0),
            address(tokenB),
            1000 * 10 ** 18,
            10000 * 10 ** 16,
            liquidityProvider,
            deadline
        );
    }

    function test_AddLiquidity_InvalidAmounts() public {
        swapContract.createPair(address(tokenA), address(tokenB));
        uint256 deadline = block.timestamp + 1 hours;

        vm.expectRevert(
            "Amounts must be greater than zero and recipient address must be valid"
        );
        swapContract.addLiquidity(
            address(tokenA),
            address(tokenB),
            0,
            10000 * 10 ** 16,
            liquidityProvider,
            deadline
        );
    }

    function test_AddLiquidity_ExpiredDeadline() public {
        swapContract.createPair(address(tokenA), address(tokenB));

        vm.warp(block.timestamp + 1 days);
        uint256 deadline = block.timestamp - 1 hours;

        vm.expectRevert("Deadline must be in the future");
        swapContract.addLiquidity(
            address(tokenA),
            address(tokenB),
            1000 * 10 ** 18,
            10000 * 10 ** 16,
            liquidityProvider,
            deadline
        );
    }

    // ============ removeLiquidity Tests ============

    function test_RemoveLiquidity_Success() public {
        // First add liquidity
        swapContract.createPair(address(tokenA), address(tokenB));

        uint256 amountA = 1000 * 10 ** 18;
        uint256 amountB = 10000 * 10 ** 16;
        uint256 deadline = block.timestamp + 1 hours;

        vm.prank(liquidityProvider);
        tokenA.approve(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.approve(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        tokenA.transfer(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.transfer(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        (, , uint256 liquidity) = swapContract.addLiquidity(
            address(tokenA),
            address(tokenB),
            amountA,
            amountB,
            liquidityProvider,
            deadline
        );

        // Now remove liquidity
        address pair = factory.getPair(address(tokenA), address(tokenB));
        IERC20 pairToken = IERC20(pair);

        // The swap contract needs to transfer LP tokens from the user
        vm.prank(liquidityProvider);
        pairToken.approve(address(swapContract), liquidity);

        deadline = block.timestamp + 1 hours;
        vm.prank(liquidityProvider);
        (uint256 amountARemoved, uint256 amountBRemoved) = swapContract
            .removeLiquidity(
                address(tokenA),
                address(tokenB),
                liquidity,
                liquidityProvider,
                deadline
            );

        assertGt(amountARemoved, 0);
        assertGt(amountBRemoved, 0);

        // Verify tokens were returned
        assertGt(tokenA.balanceOf(liquidityProvider), 0);
        assertGt(tokenB.balanceOf(liquidityProvider), 0);
    }

    function test_RemoveLiquidity_EmitsEvent() public {
        swapContract.createPair(address(tokenA), address(tokenB));

        uint256 amountA = 1000 * 10 ** 18;
        uint256 amountB = 10000 * 10 ** 16;
        uint256 deadline = block.timestamp + 1 hours;

        vm.prank(liquidityProvider);
        tokenA.approve(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.approve(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        tokenA.transfer(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.transfer(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        (, , uint256 liquidity) = swapContract.addLiquidity(
            address(tokenA),
            address(tokenB),
            amountA,
            amountB,
            liquidityProvider,
            deadline
        );

        address pair = factory.getPair(address(tokenA), address(tokenB));
        IERC20 pairToken = IERC20(pair);

        vm.prank(liquidityProvider);
        pairToken.approve(address(swapContract), liquidity);

        deadline = block.timestamp + 1 hours;
        // Check that the event is emitted - we'll verify the amounts are > 0 separately
        vm.recordLogs();
        vm.prank(liquidityProvider);
        (uint256 removedA, uint256 removedB) = swapContract.removeLiquidity(
            address(tokenA),
            address(tokenB),
            liquidity,
            liquidityProvider,
            deadline
        );
        
        // Verify amounts are positive
        assertGt(removedA, 0);
        assertGt(removedB, 0);
        
        // Check event was emitted (at least one log)
        assertGt(vm.getRecordedLogs().length, 0);

        vm.prank(liquidityProvider);
        swapContract.removeLiquidity(
            address(tokenA),
            address(tokenB),
            liquidity,
            liquidityProvider,
            deadline
        );
    }

    function test_RemoveLiquidity_PairNotExists() public {
        uint256 deadline = block.timestamp + 1 hours;

        vm.expectRevert("Pair does not exist");
        swapContract.removeLiquidity(
            address(tokenA),
            address(tokenB),
            1000,
            liquidityProvider,
            deadline
        );
    }

    function test_RemoveLiquidity_ExpiredDeadline() public {
        swapContract.createPair(address(tokenA), address(tokenB));

        vm.warp(block.timestamp + 1 days);
        uint256 deadline = block.timestamp - 1 hours;

        vm.expectRevert("Deadline must be in the future");
        swapContract.removeLiquidity(
            address(tokenA),
            address(tokenB),
            1000,
            liquidityProvider,
            deadline
        );
    }

    // ============ swapTokens Tests ============

    function test_SwapTokens_Success() public {
        // Setup: Create pair and add liquidity
        swapContract.createPair(address(tokenA), address(tokenB));

        uint256 amountA = 1000 * 10 ** 18;
        uint256 amountB = 10000 * 10 ** 16;
        uint256 deadline = block.timestamp + 1 hours;

        vm.prank(liquidityProvider);
        tokenA.approve(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.approve(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        tokenA.transfer(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.transfer(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        swapContract.addLiquidity(
            address(tokenA),
            address(tokenB),
            amountA,
            amountB,
            liquidityProvider,
            deadline
        );

        // Now perform swap
        uint256 swapAmount = 100 * 10 ** 18;
        uint256 amountOutMin = 0;
        deadline = block.timestamp + 1 hours;

        vm.prank(user);
        tokenA.approve(address(swapContract), swapAmount);

        uint256 balanceBefore = tokenB.balanceOf(recipient);

        vm.prank(user);
        uint256 amountOut = swapContract.swapTokens(
            address(tokenA),
            address(tokenB),
            swapAmount,
            amountOutMin,
            recipient,
            deadline
        );

        assertGt(amountOut, 0);
        assertEq(tokenB.balanceOf(recipient), balanceBefore + amountOut);
    }

    function test_SwapTokens_PairNotExists() public {
        uint256 deadline = block.timestamp + 1 hours;

        vm.expectRevert("Pair does not exist");
        swapContract.swapTokens(
            address(tokenA),
            address(tokenB),
            100 * 10 ** 18,
            0,
            recipient,
            deadline
        );
    }

    function test_SwapTokens_ExpiredDeadline() public {
        swapContract.createPair(address(tokenA), address(tokenB));

        vm.warp(block.timestamp + 1 days);
        uint256 deadline = block.timestamp - 1 hours;

        vm.expectRevert("Deadline must be in the future");
        swapContract.swapTokens(
            address(tokenA),
            address(tokenB),
            100 * 10 ** 18,
            0,
            recipient,
            deadline
        );
    }

    // ============ swapTokensForExact Tests ============

    function test_SwapTokensForExact_Success() public {
        // Setup: Create pair and add liquidity
        swapContract.createPair(address(tokenA), address(tokenB));

        uint256 amountA = 1000 * 10 ** 18;
        uint256 amountB = 10000 * 10 ** 16;
        uint256 deadline = block.timestamp + 1 hours;

        vm.prank(liquidityProvider);
        tokenA.approve(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.approve(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        tokenA.transfer(address(swapContract), amountA);
        vm.prank(liquidityProvider);
        tokenB.transfer(address(swapContract), amountB);

        vm.prank(liquidityProvider);
        swapContract.addLiquidity(
            address(tokenA),
            address(tokenB),
            amountA,
            amountB,
            liquidityProvider,
            deadline
        );

        // Now perform swap for exact
        uint256 amountOut = 100 * 10 ** 18; // Want exact amount of tokenA
        uint256 amountInMax = 20000 * 10 ** 16; // Max willing to pay in tokenB
        deadline = block.timestamp + 1 hours;

        vm.prank(user);
        tokenB.approve(address(swapContract), amountInMax);

        uint256 balanceBefore = tokenA.balanceOf(recipient);

        vm.prank(user);
        uint256 amountIn = swapContract.swapTokensForExact(
            address(tokenA),
            address(tokenB),
            amountOut,
            amountInMax,
            recipient,
            deadline
        );

        assertGt(amountIn, 0);
        assertLe(amountIn, amountInMax);
        assertEq(tokenA.balanceOf(recipient), balanceBefore + amountOut);
    }

    function test_SwapTokensForExact_PairNotExists() public {
        uint256 deadline = block.timestamp + 1 hours;

        vm.expectRevert("Pair does not exist");
        swapContract.swapTokensForExact(
            address(tokenA),
            address(tokenB),
            100 * 10 ** 18,
            20000 * 10 ** 16,
            recipient,
            deadline
        );
    }

    function test_SwapTokensForExact_ExpiredDeadline() public {
        swapContract.createPair(address(tokenA), address(tokenB));

        vm.warp(block.timestamp + 1 days);
        uint256 deadline = block.timestamp - 1 hours;

        vm.expectRevert("Deadline must be in the future");
        swapContract.swapTokensForExact(
            address(tokenA),
            address(tokenB),
            100 * 10 ** 18,
            20000 * 10 ** 16,
            recipient,
            deadline
        );
    }
}
