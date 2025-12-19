// SPDX-License-Identifier: MIT

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

pragma solidity ^0.8.20;

contract ERC20TokenA is ERC20 {
    constructor() ERC20("TokenA", "TKNA") {
        _mint(msg.sender, 100_000 * 10 ** 18);
    }
}
