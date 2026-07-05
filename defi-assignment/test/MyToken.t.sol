// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken token;
    address zhaniya = address(0x111);
    address tima = address(0x222);

    function setUp() public {
        token = new MyToken();
    }


    // 1. test mint
    function test_Mint() public {
        token.mint(zhaniya, 100);
        assertEq(token.balanceOf(zhaniya), 100);
    }

    // 2. test transfer
    function test_Transfer() public {
        token.mint(zhaniya, 100);
        vm.prank(zhaniya); 
        token.transfer(tima, 60);
        assertEq(token.balanceOf(tima), 60);
    }

    // 3. test approve
    function test_Approve() public {
        token.approve(zhaniya, 500);
        assertEq(token.allowance(address(this), zhaniya), 500);
    }

    // 4. test transfer from
    function test_TransferFrom() public {
        token.mint(zhaniya, 1000);
        vm.prank(zhaniya);
        token.approve(address(this), 500);
        token.transferFrom(zhaniya, tima, 300);
        assertEq(token.balanceOf(tima), 300);
    }

    // 5. revert on insufficient balance
    function test_RevertInsufficientBalance() public {
        vm.prank(zhaniya);
        vm.expectRevert();
        token.transfer(tima, 1); 
    }

    // 6. zero amount transfer
    function test_TransferZero() public {
        token.transfer(zhaniya, 0);
        assertEq(token.balanceOf(zhaniya), 0);
    }

    // 7. revert on zero address
    function test_RevertZeroAddress() public {
        vm.expectRevert();
        token.transfer(address(0), 10);
    }

    // 8. multiple approvals
    function test_MultipleApprovals() public {
        token.approve(zhaniya, 100);
        token.approve(zhaniya, 200);
        assertEq(token.allowance(address(this), zhaniya), 200);
    }

    // 9. revert on insufficient allowance
    function test_RevertAllowance() public {
        token.mint(zhaniya, 100);
        vm.prank(zhaniya);
        token.approve(address(this), 50);
        vm.expectRevert();
        token.transferFrom(zhaniya, tima, 60);
    }

    // 10. fuzz test
    function testFuzz_Transfer(uint256 amount) public {
        amount = bound(amount, 0, token.balanceOf(address(this)));
        token.transfer(zhaniya, amount);
        assertEq(token.balanceOf(zhaniya), amount);
    }
}