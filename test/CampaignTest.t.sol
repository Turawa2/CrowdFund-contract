// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../src/Campaign.sol";
import "../src/CampaignFactory.sol";
import "../src/RewardNFT.sol";

contract CampaignTest is Test {
    CampaignFactory factory;
    Campaign campaign;
    RewardNFT rewardNFT;

    address owner = address(0x1);
    address contributor = address(0x2);
    address nonOwner = address(0x3);

    uint256 goal = 10 ether;
    uint256 duration = 1 days;

    function setUp() public {
        vm.startPrank(owner);
        factory = new CampaignFactory();
        rewardNFT = new RewardNFT();
        
        factory.createCampaign(goal, duration);
        Campaign[] memory campaigns = factory.getCampaigns();
        campaign = campaigns[0];
        vm.stopPrank();
    }

    function testCampaignInitialization() public {
        assertEq(campaign.goal(), goal);
        assertEq(campaign.owner(), owner);
    }

    function testContribute() public {
        vm.deal(contributor, 20 ether);
        vm.startPrank(contributor);
        
        campaign.contribute{value: 5 ether}();
        
        assertEq(campaign.contributions(contributor), 5 ether);
        assertEq(campaign.totalRaised(), 5 ether);
        vm.stopPrank();
    }

    function testWithdraw() public {
        vm.deal(contributor, 15 ether);
        vm.prank(contributor);
        campaign.contribute{value: 11 ether}(); // Goal met

        vm.warp(block.timestamp + duration + 1); // Deadline passed

        uint256 ownerInitialBalance = owner.balance;
        
        vm.prank(owner);
        campaign.withdraw();
        
        assertEq(campaign.claimed(), true);
        assertEq(owner.balance, ownerInitialBalance + 11 ether);
    }

    function testRefund() public {
        vm.deal(contributor, 5 ether);
        vm.prank(contributor);
        campaign.contribute{value: 4 ether}(); // Goal NOT met

        vm.warp(block.timestamp + duration + 1); // Deadline passed

        uint256 contributorInitialBalance = contributor.balance;

        vm.prank(contributor);
        campaign.refund();

        assertEq(contributor.balance, contributorInitialBalance + 4 ether);
        assertEq(campaign.contributions(contributor), 0);
    }
}
