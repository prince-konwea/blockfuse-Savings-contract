// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import "./TokenContract.sol";
import "./lib/events.sol";

contract SavingsContract {
    TokenContract public token;
    address public owner;

    struct Deposit {
        uint256 amount;
        uint256 timestamp;
    }

    mapping(address => Deposit) public deposits;
    uint256 public interestRatePerYear = 5;

    constructor(address _tokenAddress) {
        token = TokenContract(_tokenAddress);
        owner = msg.sender;
    }

    function deposit(uint256 amount) external {
        require(amount > 0, "Deposit amount must be greater than zero");
        token.transferFrom(msg.sender, address(this), amount);
        deposits[msg.sender].amount += amount;
        deposits[msg.sender].timestamp = block.timestamp;
        emit Events.Deposited(msg.sender, amount);
    }

    function save() external view returns (uint256) {
        Deposit memory userDeposit = deposits[msg.sender];
        if (userDeposit.amount == 0) return 0;
        uint256 timeElapsed = block.timestamp - userDeposit.timestamp;
        uint256 interest = (userDeposit.amount * interestRatePerYear * timeElapsed) / (100 * 365 days);
        return userDeposit.amount + interest;
    }

    function withdraw() external {
        Deposit memory userDeposit = deposits[msg.sender];
        require(userDeposit.amount > 0, "No deposit found");
        uint256 timeElapsed = block.timestamp - userDeposit.timestamp;
        uint256 interest = (userDeposit.amount * interestRatePerYear * timeElapsed) / (100 * 365 days);
        uint256 totalAmount = userDeposit.amount + interest;
        deposits[msg.sender].amount = 0;
        deposits[msg.sender].timestamp = 0;
        token.transfer(msg.sender, totalAmount);
        emit Events.Withdrawn(msg.sender, userDeposit.amount, interest);
    }
}
