// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {ERC20TokenA} from "../src/ERC20TokenA.sol";
import {ERC20TokenB} from "../src/ERC20TokenB.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract ERC20TokensTest is Test {
    ERC20TokenA public tokenA;
    ERC20TokenB public tokenB;
    address public deployer;

    function setUp() public {
        deployer = address(this);
        tokenA = new ERC20TokenA();
        tokenB = new ERC20TokenB();
    }

    // ============ ERC20TokenA Tests ============

    function test_TokenA_InitialSupply() public {
        uint256 expectedSupply = 100_000 * 10 ** 18;
        assertEq(tokenA.totalSupply(), expectedSupply);
        assertEq(tokenA.balanceOf(deployer), expectedSupply);
    }

    function test_TokenA_NameAndSymbol() public {
        assertEq(tokenA.name(), "TokenA");
        assertEq(tokenA.symbol(), "TKNA");
        assertEq(tokenA.decimals(), 18);
    }

    function test_TokenA_Transfer() public {
        address recipient = address(0x123);
        uint256 amount = 1000 * 10 ** 18;

        tokenA.transfer(recipient, amount);

        assertEq(tokenA.balanceOf(deployer), 99_000 * 10 ** 18);
        assertEq(tokenA.balanceOf(recipient), amount);
    }

    function test_TokenA_Transfer_InsufficientBalance() public {
        address recipient = address(0x123);
        uint256 amount = 200_000 * 10 ** 18; // More than total supply

        vm.expectRevert();
        tokenA.transfer(recipient, amount);
    }

    function test_TokenA_Approve() public {
        address spender = address(0x456);
        uint256 amount = 5000 * 10 ** 18;

        bool success = tokenA.approve(spender, amount);
        assertTrue(success);
        assertEq(tokenA.allowance(deployer, spender), amount);
    }

    function test_TokenA_TransferFrom() public {
        address owner = deployer;
        address spender = address(0x789);
        address recipient = address(0xABC);
        uint256 amount = 2000 * 10 ** 18;

        tokenA.approve(spender, amount);

        vm.prank(spender);
        tokenA.transferFrom(owner, recipient, amount);

        assertEq(tokenA.balanceOf(recipient), amount);
        assertEq(tokenA.balanceOf(owner), 98_000 * 10 ** 18);
        assertEq(tokenA.allowance(owner, spender), 0);
    }

    function test_TokenA_TransferFrom_InsufficientAllowance() public {
        address owner = deployer;
        address spender = address(0x789);
        address recipient = address(0xABC);
        uint256 amount = 2000 * 10 ** 18;

        tokenA.approve(spender, 1000 * 10 ** 18); // Less than amount

        vm.prank(spender);
        vm.expectRevert();
        tokenA.transferFrom(owner, recipient, amount);
    }

    // ============ ERC20TokenB Tests ============

    function test_TokenB_InitialSupply() public {
        uint256 expectedSupply = 1000_000 * 10 ** 16;
        assertEq(tokenB.totalSupply(), expectedSupply);
        assertEq(tokenB.balanceOf(deployer), expectedSupply);
    }

    function test_TokenB_NameAndSymbol() public {
        assertEq(tokenB.name(), "Token B");
        assertEq(tokenB.symbol(), "TKNB");
        assertEq(tokenB.decimals(), 18);
    }

    function test_TokenB_Transfer() public {
        address recipient = address(0x123);
        uint256 amount = 10000 * 10 ** 16;

        tokenB.transfer(recipient, amount);

        assertEq(tokenB.balanceOf(deployer), 990_000 * 10 ** 16);
        assertEq(tokenB.balanceOf(recipient), amount);
    }

    function test_TokenB_Transfer_InsufficientBalance() public {
        address recipient = address(0x123);
        uint256 amount = 2000_000 * 10 ** 16; // More than total supply

        vm.expectRevert();
        tokenB.transfer(recipient, amount);
    }

    function test_TokenB_Approve() public {
        address spender = address(0x456);
        uint256 amount = 50000 * 10 ** 16;

        bool success = tokenB.approve(spender, amount);
        assertTrue(success);
        assertEq(tokenB.allowance(deployer, spender), amount);
    }

    function test_TokenB_TransferFrom() public {
        address owner = deployer;
        address spender = address(0x789);
        address recipient = address(0xABC);
        uint256 amount = 20000 * 10 ** 16;

        tokenB.approve(spender, amount);

        vm.prank(spender);
        tokenB.transferFrom(owner, recipient, amount);

        assertEq(tokenB.balanceOf(recipient), amount);
        assertEq(tokenB.balanceOf(owner), 980_000 * 10 ** 16);
        assertEq(tokenB.allowance(owner, spender), 0);
    }

    function test_TokenB_TransferFrom_InsufficientAllowance() public {
        address owner = deployer;
        address spender = address(0x789);
        address recipient = address(0xABC);
        uint256 amount = 20000 * 10 ** 16;

        tokenB.approve(spender, 10000 * 10 ** 16); // Less than amount

        vm.prank(spender);
        vm.expectRevert();
        tokenB.transferFrom(owner, recipient, amount);
    }

    // ============ Cross-Token Tests ============

    function test_BothTokens_CanExist() public {
        assertEq(tokenA.totalSupply(), 100_000 * 10 ** 18);
        assertEq(tokenB.totalSupply(), 1000_000 * 10 ** 16);
        assertNotEq(address(tokenA), address(tokenB));
    }
}
