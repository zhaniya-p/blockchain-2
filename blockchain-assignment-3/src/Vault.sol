// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC4626.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";

// implements the ERC-4626 standard for yield-bearing vaults.

contract Vault is ERC4626, Ownable {
    using Math for uint256;

    constructor(IERC20 asset) 
        ERC4626(asset) 
        ERC20("Vault Shares Token", "vTKN") 
        Ownable(msg.sender)
    {}

    // implementation of deposit().
    function deposit(uint256 assets, address receiver) public override returns (uint256) {
        return super.deposit(assets, receiver);
    }

    // implementation of withdraw().
    function withdraw(uint256 assets, address receiver, address owner) public override returns (uint256) {
        return super.withdraw(assets, receiver, owner);
    }

    // implementation of mint().
    function mint(uint256 shares, address receiver) public override returns (uint256) {
        return super.mint(shares, receiver);
    }

    // implementation of redeem().
    function redeem(uint256 shares, address receiver, address owner) public override returns (uint256) {
        return super.redeem(shares, receiver, owner);
    }

    function harvest(uint256 amount) public onlyOwner {
        // We use SafeERC20 via the internal _asset (which is IERC20)
        IERC20(asset()).transferFrom(msg.sender, address(this), amount);
    }

    function _convertToShares(uint256 assets, Math.Rounding rounding) internal view virtual override returns (uint256) {
        return assets.mulDiv(totalSupply() + 10**_decimalsOffset(), totalAssets() + 1, rounding);
    }

    function _convertToAssets(uint256 shares, Math.Rounding rounding) internal view virtual override returns (uint256) {
        return shares.mulDiv(totalAssets() + 1, totalSupply() + 10**_decimalsOffset(), rounding);
    }
}