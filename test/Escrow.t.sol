// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Escrow} from "../src/Escrow.sol";
import {Upgrades} from "openzeppelin-foundry-upgrades/Upgrades.sol";

contract EscrowTest is Test {
    Escrow public escrow;
    
    address buyer = address(0x1);
    address seller = address(0x2);
    address arbiter = address(0x3);

    function setUp() public {
        bytes memory data = abi.encodeCall(Escrow.initialize, (seller, arbiter));
        address proxy = Upgrades.deployUUPSProxy("Escrow.sol", data);
        escrow = Escrow(proxy);
        vm.deal(buyer, 10 ether);
    }

    function test_Deposit() public {
        vm.prank(buyer);
        escrow.deposit{value: 1 ether}();
        
        assertEq(address(escrow).balance, 1 ether);
        assertEq(uint(escrow.currentState()), 1); // AwaitingDelivery
    }

    function test_ConfirmDelivery() public {
        vm.prank(buyer);
        escrow.deposit{value: 1 ether}();

        vm.prank(buyer);
        escrow.confirmDelivery();

        assertEq(address(escrow).balance, 0);
        assertEq(seller.balance, 1 ether);
        assertEq(uint(escrow.currentState()), 2); // Complete
    }

    function test_ArbiterRefund() public {
        vm.prank(buyer);
        escrow.deposit{value: 1 ether}();

        vm.prank(arbiter);
        escrow.refundBuyer();

        assertEq(buyer.balance, 10 ether);
        assertEq(address(escrow).balance, 0);
    }

    // This replaces the old testFail function
    function test_RevertWhen_NonBuyerConfirms() public {
        vm.prank(buyer);
        escrow.deposit{value: 1 ether}();

        // The exact string must match the require statement in your contract
        vm.expectRevert("Only the buyer can call this");
        
        vm.prank(seller);
        escrow.confirmDelivery();
    }
}