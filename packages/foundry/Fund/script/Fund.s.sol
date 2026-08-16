// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {Fund} from "../src/Fund.sol";

contract FundScript is Script {
    Fund public fund;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        fund = new Fund();

        vm.stopBroadcast();
    }
}
