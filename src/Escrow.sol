// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract Escrow is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    // 1. Define the participants
    address public buyer;
    address public seller;
    address public arbiter;

    // 2. Define the possible states of the contract
    enum State { AwaitingPayment, AwaitingDelivery, Complete, Disputed }
    State public currentState;

    modifier onlyBuyer() {
        _checkBuyer();
        _;
    }

    function _checkBuyer() internal view {
        require(msg.sender == buyer, "Only the buyer can call this");
    }

    modifier onlyArbiter() {
        _checkArbiter();
        _;
    }

    function _checkArbiter() internal view {
        require(msg.sender == arbiter, "Only the arbiter can call this");
    }

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address _seller, address _arbiter) public initializer {
        __Ownable_init(_arbiter);

        buyer = msg.sender; // The person calling initialize is the buyer
        seller = _seller;
        arbiter = _arbiter;
        currentState = State.AwaitingPayment;
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}

    // Buyer deposits funds into the contract
    function deposit() external payable onlyBuyer {
        require(currentState == State.AwaitingPayment, "Already paid or complete");
        require(msg.value > 0, "Must send some ETH");
        currentState = State.AwaitingDelivery;
    }

    // Buyer confirms receipt, releasing funds to the seller
    function confirmDelivery() external onlyBuyer {
        require(currentState == State.AwaitingDelivery, "Not in delivery stage");
        
        uint256 amount = address(this).balance;
        currentState = State.Complete;
        
        (bool success, ) = payable(seller).call{value: amount}("");
        require(success, "Transfer failed");
    }

    // Arbiter can intervene if there is a problem
    function refundBuyer() external onlyArbiter {
        require(currentState == State.AwaitingDelivery, "Cannot refund at this stage");
        
        uint256 amount = address(this).balance;
        currentState = State.Complete;
        
        (bool success, ) = payable(buyer).call{value: amount}("");
        require(success, "Refund failed");
    }
}