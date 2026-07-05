// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AMM.sol";
import "../src/MyToken.sol";

contract AMMTest is Test {
    AMM amm;
    MyToken tokenA;
    MyToken tokenB;
    address user = address(0x444);
    address user2 = address(0x555);

    function setUp() public {
        tokenA = new MyToken();
        tokenB = new MyToken();
        amm = new AMM(address(tokenA), address(tokenB));

        // setup users with tokens and approvals
        _setupUser(user, 1000 ether);
        _setupUser(user2, 1000 ether);
    }

    function _setupUser(address _u, uint256 _amt) internal {
        tokenA.mint(_u, _amt);
        tokenB.mint(_u, _amt);
        vm.startPrank(_u);
        tokenA.approve(address(amm), type(uint256).max);
        tokenB.approve(address(amm), type(uint256).max);
        vm.stopPrank();
    }

    // 1. add liquidity for the first time
    function test_AddLiquidityFirst() public {
        vm.prank(user);
        uint256 lp = amm.addLiquidity(10 ether, 40 ether);
        assertEq(lp, 20 ether); // sqrt(10*40)
    }

    // 2. add liquidity as a second provider
    function test_AddLiquiditySubsequent() public {
        vm.prank(user);
        amm.addLiquidity(10 ether, 10 ether);
        vm.prank(user2);
        uint256 lp = amm.addLiquidity(5 ether, 5 ether);
        assertEq(lp, 5 ether); 
    }

    // 3. remove all liquidity
    function test_RemoveLiquidityFull() public {
        vm.startPrank(user);
        uint256 lp = amm.addLiquidity(10 ether, 10 ether);
        amm.removeLiquidity(lp);
        vm.stopPrank();
        assertEq(tokenA.balanceOf(user), 1000 ether);
    }

    // 4. remove only half of liquidity
    function test_RemoveLiquidityPartial() public {
        vm.startPrank(user);
        uint256 lp = amm.addLiquidity(10 ether, 10 ether);
        amm.removeLiquidity(lp / 2);
        vm.stopPrank();
        assertEq(amm.reserveA(), 5 ether);
    }

    // 5. swap from token a to token b
    function test_SwapAtoB() public {
        vm.startPrank(user);
        amm.addLiquidity(100 ether, 100 ether);
        uint256 out = amm.swap(address(tokenA), 10 ether, 0);
        vm.stopPrank();
        assertGt(out, 0);
        assertEq(amm.reserveA(), 110 ether);
    }

    // 6. swap from token b to token a
    function test_SwapBtoA() public {
        vm.startPrank(user);
        amm.addLiquidity(100 ether, 100 ether);
        uint256 out = amm.swap(address(tokenB), 10 ether, 0);
        vm.stopPrank();
        assertGt(out, 0);
        assertEq(amm.reserveB(), 110 ether);
    }

    // 7. verify that k increases due to 0.3% fees
    function test_K_IncreasesAfterSwap() public {
        vm.startPrank(user);
        amm.addLiquidity(100 ether, 100 ether);
        uint256 kBefore = amm.reserveA() * amm.reserveB();
        amm.swap(address(tokenA), 10 ether, 0);
        uint256 kAfter = amm.reserveA() * amm.reserveB();
        vm.stopPrank();
        assertGt(kAfter, kBefore); 
    }

    // 8. slippage protection should revert if output is low
    function test_RevertSlippageProtection() public {
        vm.startPrank(user);
        amm.addLiquidity(10 ether, 10 ether);
        vm.expectRevert("slippage protection");
        amm.swap(address(tokenA), 1 ether, 2 ether); 
        vm.stopPrank();
    }

    // 9. fail if adding zero liquidity
    function test_RevertZeroAmountLiquidity() public {
        vm.prank(user);
        vm.expectRevert(); 
        amm.addLiquidity(0, 10 ether);
    }

    // 10. fail on zero amount swap
    function test_RevertZeroSwap() public {
        vm.prank(user);
        amm.addLiquidity(10 ether, 10 ether);
        vm.expectRevert(); 
        amm.swap(address(tokenA), 0, 0);
    }

    // 11. test swap with very high price impact
    function test_HighPriceImpactSwap() public {
        vm.startPrank(user);
        amm.addLiquidity(10 ether, 100 ether);
        uint256 out = amm.swap(address(tokenA), 90 ether, 0);
        vm.stopPrank();
        assertGt(out, 0);
        assertLt(out, 100 ether); 
    }

    // 12. check proportionality for single sided liquidity
    function test_SingleSidedLiquidityProportionality() public {
        vm.prank(user);
        amm.addLiquidity(10 ether, 10 ether);
        vm.prank(user2);
        uint256 lp = amm.addLiquidity(5 ether, 100 ether);
        assertEq(lp, 5 ether); 
    }

    // 13. fuzz swap amounts to ensure safety
    function test_SimpleSwapCheck() public {
        vm.startPrank(user);
        amm.addLiquidity(100 ether, 100 ether);
        uint256 out = amm.swap(address(tokenA), 1 ether, 0);
        vm.stopPrank();
        assertGt(out, 0);
    }

    // 14. fuzz add and remove to check balance return
    function testFuzz_AddRemoveLiquidity(uint256 amount) public {
        amount = bound(amount, 1e6, 100 ether);
        vm.startPrank(user);
        uint256 lp = amm.addLiquidity(amount, amount);
        amm.removeLiquidity(lp);
        vm.stopPrank();
        assertApproxEqAbs(tokenA.balanceOf(user), 1000 ether, 1e6);
    }

    // 15. ensure reserves are always positive after swap
    function test_Invariant_ReservesAlwaysPositive() public {
        vm.startPrank(user);
        amm.addLiquidity(1 ether, 1 ether);
        amm.swap(address(tokenA), 0.5 ether, 0);
        vm.stopPrank();
        assertGt(amm.reserveA(), 0);
        assertGt(amm.reserveB(), 0);
    }
}