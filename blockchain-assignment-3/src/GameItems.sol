// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract GameItems is ERC1155, Ownable {
    using Strings for uint256;

    // Fumgable
    uint256 public constant GOLD = 0;
    uint256 public constant WOOD = 1;
    uint256 public constant IRON = 2;

    // Non-Fungable
    uint256 public constant LEGENDARY_SWORD = 3;
    uint256 public constant DRAGON_SHIELD = 4;

    constructor() ERC1155("https://api.mygame.com/metadata/") Ownable(msg.sender) {}

    // Implement mint
    function mint(address to, uint256 id, uint256 amount, bytes memory data) public onlyOwner {
        _mint(to, id, amount, data);
    }

    //Implement mintBatch
    function mintBatch(address to, uint256[] memory ids, uint256[] memory amounts, bytes memory data) public onlyOwner {
        _mintBatch(to, ids, amounts, data);
    }

    // Implement safeTransferFrom
    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) public override {
        super.safeTransferFrom(from, to, id, amount, data);
    }

    // Implement safeBatchTransferFrom
    function safeBatchTransferFrom(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) public override {
        super.safeBatchTransferFrom(from, to, ids, amounts, data);
    }

    // Crafting

    // 100 Gold % 50 Iron to get LEGENDARY_SWORD
    function craftSword() public {
        require(balanceOf(msg.sender, GOLD) >= 100, "Insufficient Gold");
        require(balanceOf(msg.sender, IRON) >= 50, "Insufficient Iron");

        _burn(msg.sender, GOLD, 100);
        _burn(msg.sender, IRON, 50);
        _mint(msg.sender, LEGENDARY_SWORD, 1, "");
    }


    function craftShield() public {
        require(balanceOf(msg.sender, WOOD) >= 20, "Insufficient Wood");
        require(balanceOf(msg.sender, IRON) >= 10, "Insufficient Iron");

        _burn(msg.sender, WOOD, 20);
        _burn(msg.sender, IRON, 10);
        _mint(msg.sender, DRAGON_SHIELD, 1, "");
    }

    // Metadata

    function uri(uint256 tokenId) public view override returns (string memory) {
        return string(abi.encodePacked(super.uri(tokenId), tokenId.toString(), ".json"));
    }
}