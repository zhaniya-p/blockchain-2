// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "src/Vault.sol";
import "src/MockERC20.sol";

contract VaultTest is Test {
    Vault public vault;
    MockERC20 public asset;
    
    address admin = makeAddr("admin");
    address user = makeAddr("user");

    function setUp() public {
        vm.startPrank(admin);
        asset = new MockERC20();
        vault = new Vault(IERC20(address(asset)));
        
        // Minting assets to user and admin
        asset.mint(user, 1000 ether);
        asset.mint(admin, 1000 ether);
        vm.stopPrank();

        // Standard approvals
        vm.prank(user);
        asset.approve(address(vault), type(uint256).max);
        
        vm.prank(admin);
        asset.approve(address(vault), type(uint256).max);
    }

    // 1. Test deposit(): Assets in -> Shares out
    function testDeposit() public {
        vm.prank(user);
        uint256 shares = vault.deposit(100 ether, user);
        
        assertEq(shares, 100 ether);
        assertEq(vault.balanceOf(user), 100 ether);
        assertEq(asset.balanceOf(address(vault)), 100 ether);
    }

    // 2. Test withdraw(): Burn shares -> Get specific assets
    function testWithdraw() public {
        vm.startPrank(user);
        vault.deposit(100 ether, user);
        vault.withdraw(100 ether, user, user);
        vm.stopPrank();
        
        assertEq(vault.balanceOf(user), 0);
        assertEq(asset.balanceOf(user), 1000 ether);
    }

    // 3. Test mint(): Specify shares -> Pay assets
    function testMint() public {
        vm.prank(user);
        uint256 assetsPaid = vault.mint(50 ether, user);
        
        assertEq(assetsPaid, 50 ether);
        assertEq(vault.balanceOf(user), 50 ether);
    }

    // 4. Test redeem(): Burn shares -> Get assets
    function testRedeem() public {
        vm.startPrank(user);
        vault.deposit(100 ether, user);
        vault.redeem(100 ether, user, user);
        vm.stopPrank();
        
        assertEq(vault.balanceOf(user), 0);
        assertEq(asset.balanceOf(user), 1000 ether);
    }

    // 5. Test Share Price Increase after harvest()
    function testHarvestYieldEffect() public {
        vm.prank(user);
        vault.deposit(100 ether, user); // 100 assets = 100 shares (1:1)

        // Admin adds yield (harvest)
        vm.prank(admin);
        vault.harvest(50 ether); // Now 150 assets = 100 shares

        // Each share should now be worth 1.5 assets
        uint256 assetsValue = vault.convertToAssets(1 ether);
        assertApproxEqAbs(assetsValue, 1.5 ether, 1);
    }

    // 6. Test convertToShares() math
    function testConvertToShares() public view {
        uint256 shares = vault.convertToShares(10 ether);
        assertEq(shares, 10 ether); // Initially 1:1
    }

    // 7. Test convertToAssets() math
    function testConvertToAssets() public view {
        uint256 assets = vault.convertToAssets(10 ether);
        assertEq(assets, 10 ether); // Initially 1:1
    }

    // 8. Test Edge Case: Rounding during deposit
    // ERC-4626 standard requires rounding down for shares
    function testDepositRounding() public {
        vm.prank(user);
        vault.deposit(100, user);
        
        // After harvest, 1 share = 2 assets
        vm.prank(admin);
        vault.harvest(100); 

        // If I deposit 3 assets, I should get only 1 share (3 / 2 = 1.5, rounds down to 1)
        uint256 shares = vault.previewDeposit(3);
        assertEq(shares, 1);
    }
}