// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {Escrow} from "../src/Escrow.sol";
import {Upgrades} from "openzeppelin-foundry-upgrades/Upgrades.sol";
// 1. MUST add this import to use the console
import {console} from "forge-std/console.sol"; 

contract EscrowScript is Script {
    function setUp() public {}

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        address seller = 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC;
        address arbiter = 0x70997970C51812dc3A010C7d01b50e0d17dc79C8;

        vm.startBroadcast(deployerPrivateKey);

        // Encode initialize call
        bytes memory data = abi.encodeCall(Escrow.initialize, (seller, arbiter));

        // Deploy UUPS proxy
        address proxy = Upgrades.deployUUPSProxy("Escrow.sol", data);

        // 3. LOG IT. This silences the "Unused Variable" warning.
        console.log("-----------------------------------------");
        console.log("Escrow proxy deployed to:");
        console.log(proxy);
        console.log("-----------------------------------------");

        vm.stopBroadcast();
    }
}