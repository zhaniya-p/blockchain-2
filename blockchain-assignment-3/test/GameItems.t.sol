// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/GameItems.sol";

contract GameItemsTest is Test {
    GameItems public gameItems;
    
    // Explicitly define addresses
    address admin = makeAddr("admin");
    address player1 = makeAddr("player1");
    address player2 = makeAddr("player2");

    function setUp() public {
        // CRITICAL: Everything inside this block is "sent" by admin
        // This makes 'admin' the official owner() in the constructor
        vm.startPrank(admin);
        gameItems = new GameItems();
        vm.stopPrank();
    }

    // 1. Test: Single Minting
    function testMinting() public {
        // We explicitly tell Foundry that the NEXT call comes from 'admin'
        vm.prank(admin); 
        gameItems.mint(player1, 0, 1000, ""); // 0 is GOLD
        assertEq(gameItems.balanceOf(player1, 0), 1000);
    }

    // 2. Test: Batch Minting
    function testBatchMinting() public {
        uint256[] memory ids = new uint256[](2);
        ids[0] = 1; // WOOD
        ids[1] = 2; // IRON
        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 500;
        amounts[1] = 250;

        vm.prank(admin);
        gameItems.mintBatch(player1, ids, amounts, "");
        assertEq(gameItems.balanceOf(player1, 1), 500);
    }

    // 3. Test: Crafting Logic
    function testCraftingSword() public {
        vm.startPrank(admin);
        gameItems.mint(player1, 0, 100, ""); // GOLD
        gameItems.mint(player1, 2, 50, "");  // IRON
        vm.stopPrank();

        vm.prank(player1);
        gameItems.craftSword();
        assertEq(gameItems.balanceOf(player1, 3), 1); // SWORD
    }

    // 4. Test: Balance Checks
    function testBalanceChecks() public {
        vm.prank(admin);
        gameItems.mint(player1, 0, 500, "");
        assertEq(gameItems.balanceOf(player1, 0), 500);
    }

    // 5. Test: Transfer Safety
    function testTransferSafetyInsufficientBalance() public {
        vm.prank(admin);
        gameItems.mint(player1, 0, 50, "");

        vm.prank(player1);
        vm.expectRevert(); 
        gameItems.safeTransferFrom(player1, player2, 0, 100, "");
    }

    // 6. Test: Batch Transfer
    function testBatchTransfer() public {
        vm.startPrank(admin);
        gameItems.mint(player1, 0, 100, "");
        gameItems.mint(player1, 1, 100, "");
        vm.stopPrank();

        uint256[] memory ids = new uint256[](2);
        ids[0] = 0; ids[1] = 1;
        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 50; amounts[1] = 50;

        vm.prank(player1);
        gameItems.safeBatchTransferFrom(player1, player2, ids, amounts, "");
        assertEq(gameItems.balanceOf(player2, 0), 50);
    }

    // 7. Test: Crafting Failure
    function testCraftingFailure() public {
        vm.prank(admin);
        gameItems.mint(player1, 0, 99, ""); 

        vm.prank(player1);
        vm.expectRevert("Insufficient Gold");
        gameItems.craftSword();
    }

    // 8. Test: URI Metadata
    function testUriSubstitution() public view {
        assertEq(gameItems.uri(0), "https://api.mygame.com/metadata/0.json");
    }

    // 9. Test: Security
    function testOnlyOwnerCanMint() public {
        // Player is NOT owner, so this MUST revert
        vm.prank(player1);
        vm.expectRevert(); 
        gameItems.mint(player1, 0, 100, "");
    }

    // 10. Test: Batch Input Validation
    function testBatchMismatch() public {
        uint256[] memory ids = new uint256[](2);
        ids[0] = 0; ids[1] = 1;
        uint256[] memory amounts = new uint256[](1); 
        amounts[0] = 100;

        vm.prank(admin);
        vm.expectRevert();
        gameItems.mintBatch(player1, ids, amounts, "");
    }
}