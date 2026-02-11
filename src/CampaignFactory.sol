// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./Campaign.sol";

contract CampaignFactory {
    Campaign[] public campaigns;

    event CampaignCreated(address indexed campaignAddress, address indexed owner, uint256 goal, uint256 deadline);

    function createCampaign(uint256 _goal, uint256 _duration) external {
        Campaign newCampaign = new Campaign(_goal, _duration, msg.sender);
        campaigns.push(newCampaign);

        emit CampaignCreated(address(newCampaign), msg.sender, _goal, block.timestamp + _duration);
    }

    function getCampaigns() external view returns (Campaign[] memory) {
        return campaigns;
    }
}
