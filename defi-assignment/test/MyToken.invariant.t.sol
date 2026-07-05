// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MyToken.sol";

contract MyTokenInvariants is Test {
    MyToken token;

function setUp() public {
        token = new MyToken();
    }
    function invariant_balanceNeverExceedsTotalSupply() public {
        assertLe(token.balanceOf(address(this)), token.totalSupply());
    }

    function test_InitialSupply() public view {
        assertEq(token.totalSupply(), 1000000 * 10**18);
    }
}