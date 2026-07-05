// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract GasOptimized {
    address public immutable owner;
    
    uint128 public a = 1;
    uint128 public b = 2;

    uint256 public constant MAX_LIMIT = 1000;

    event DataProcessed(uint256 indexed value);

    constructor() {
        owner = msg.sender;
    }

    function processArray(uint256[] calldata data) external {
        uint128 tempA = a;
        
        for (uint256 i = 0; i < data.length; ) {
            if (data[i] < MAX_LIMIT) {
                emit DataProcessed(data[i] + tempA);
            }
            
            unchecked {
                i++;
            }
        }
    }

    function checkConditions(uint256 x) external pure returns (bool) {
        return x > 0 && x < MAX_LIMIT; 
    }
}