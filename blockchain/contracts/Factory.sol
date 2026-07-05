// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "./ChildContract.sol";

contract Factory {
    address[] public deployedContracts;
    mapping(address => bool) public isChild;

    function createChild(string memory _name) external payable {
        ChildContract newChild = new ChildContract{value: msg.value}(msg.sender, _name);
        _register(address(newChild));
    }

    function create2Child(string memory _name, uint256 _salt) external payable {
        ChildContract newChild = (new ChildContract){value: msg.value, salt: bytes32(_salt)}(msg.sender, _name);
        _register(address(newChild));
    }

    function _register(address _child) internal {
        deployedContracts.push(_child);
        isChild[_child] = true;
    }

    function getDeployedContracts() external view returns (address[] memory) {
        return deployedContracts;
    }
}