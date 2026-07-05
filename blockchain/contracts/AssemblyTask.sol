// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract AssemblyTask {
    uint256 public value;

    function assemblyOperations(uint256 _newValue) public {
        assembly {
            sstore(0, _newValue)

            let sender := caller()

            let result := add(_newValue, 10)
            
        }
    }

    function checkIsEven(uint256 x) public pure returns (bool isEven) {
        assembly {
            isEven := iszero(and(x, 1))
        }
    }
}