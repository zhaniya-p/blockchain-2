// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract LPToken is ERC20 {
    address public amm;

    constructor() ERC20("AMM LP Token", "ALP") {
        amm = msg.sender;
    }

    function mint(address to, uint256 amount) external {
        require(msg.sender == amm, "only amm");
        _mint(to, amount);
    }

    function burn(address from, uint256 amount) external {
        require(msg.sender == amm, "only amm");
        _burn(from, amount);
    }
}