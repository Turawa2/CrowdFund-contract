// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/CampaignFactory.sol";
import "../src/RewardNFT.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        RewardNFT rewardNFT = new RewardNFT();
        CampaignFactory factory = new CampaignFactory();

        console.log("RewardNFT deployed at:", address(rewardNFT));
        console.log("CampaignFactory deployed at:", address(factory));

        vm.stopBroadcast();
    }
}
