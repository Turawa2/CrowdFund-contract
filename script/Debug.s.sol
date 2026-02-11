// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "forge-std/console.sol";
import "../src/Campaign.sol";

contract DebugCampaign is Script {
    function run() external view {
        address campaignAddr = 0xd8058efe0198ae9dD7DD563e1b4938Dcbc86A1F81;
        Campaign campaign = Campaign(campaignAddr);

        console.log("Checking Campaign at:", campaignAddr);
        
        // Direct calls - if they revert, the script fails, which is what we want to know
        uint256 g = campaign.goal();
        console.log("Goal:", g);

        uint256 r = campaign.totalRaised();
        console.log("Total Raised:", r);

        uint256 d = campaign.deadline();
        console.log("Deadline:", d);
        
        address o = campaign.owner();
        console.log("Owner:", o);
    }
}
