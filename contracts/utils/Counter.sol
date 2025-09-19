// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

contract Counter {
    uint64 public count = 0;

    function incrementCount() public returns (uint64) {
        count++;
        return count;
    }
}