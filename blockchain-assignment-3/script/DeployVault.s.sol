// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "forge-std/Script.sol";
import "../src/Vault.sol";
import "../src/MockERC20.sol";

contract DeployVault is Script {
    function run() external {
    vm.startBroadcast(); 

    MockERC20 token = new MockERC20();
    new Vault(IERC20(address(token)));

    vm.stopBroadcast();
    }
}