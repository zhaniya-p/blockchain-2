// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    Optimized ERC-20 Token
    It keeps the same functionality while applying several gas optimization techniques
    required in PART 7
*/

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract MyTokenOptimized is ERC20, Ownable {

    /*
        OPTIMIZATION #1:
        This avoids runtime computation of:
        1_000_000 * 10 ** decimals()
        and saves gas during deployment.
    */
    uint256 private constant INITIAL_SUPPLY = 1_000_000 ether;

    /*
        OPTIMIZATION #2:
        Use custom errors instead of revert strings.
        Custom errors are cheaper in terms of gas and bytecode size.
    */
    error ZeroAddress();

    /*
        OPTIMIZATION #3:
        Cache msg.sender in a local variable.
        This avoids multiple reads of msg.sender (micro-optimization).
    */
    constructor() ERC20("MyToken", "MTK") {
        address deployer = msg.sender;
        _mint(deployer, INITIAL_SUPPLY);
    }

    /*
        OPTIMIZATION #4:
        Early validation using a custom error instead of require with string.
        This reduces gas usage when the transaction reverts.

        OPTIMIZATION #5:
        Function is marked as external (cheaper than public for calldata handling).
    */
    function mint(address to, uint256 amount) external onlyOwner {
        if (to == address(0)) revert ZeroAddress();
        _mint(to, amount);
    }
}
