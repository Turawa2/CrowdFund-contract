// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Campaign {
    address public owner;
    uint256 public goal;
    uint256 public deadline;
    uint256 public totalRaised;
    bool public claimed;

    mapping(address => uint256) public contributions;

    event Contributed(address indexed contributor, uint256 amount);
    event Withdrawn(uint256 amount);
    event Refunded(address indexed contributor, uint256 amount);

    constructor(uint256 _goal, uint256 _duration, address _owner) {
        owner = _owner;
        goal = _goal;
        deadline = block.timestamp + _duration;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    function contribute() external payable {
        require(block.timestamp < deadline, "Campaign ended");
        require(msg.value > 0, "Contribution must be > 0");

        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit Contributed(msg.sender, msg.value);
    }

    function withdraw() external onlyOwner {
        require(block.timestamp >= deadline, "Campaign not ended");
        require(totalRaised >= goal, "Goal not met");
        require(!claimed, "Already claimed");

        claimed = true;
        (bool success, ) = owner.call{value: address(this).balance}("");
        require(success, "Transfer failed");

        emit Withdrawn(totalRaised);
    }

    function refund() external {
        require(block.timestamp >= deadline, "Campaign not ended");
        require(totalRaised < goal, "Goal met");

        uint256 amount = contributions[msg.sender];
        require(amount > 0, "No contribution");

        contributions[msg.sender] = 0;
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");

        emit Refunded(msg.sender, amount);
    }

    function getTimeLeft() public view returns (uint256) {
        if (block.timestamp >= deadline) return 0;
        return deadline - block.timestamp;
    }
}
