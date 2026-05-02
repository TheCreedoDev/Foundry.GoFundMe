//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "../lib/foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundingFundMe is Script {
    uint256 constant SENT = 0.1 ether;

    function fundingFundMe(address theCurrentDeployment) public {
        //vm.deal(theCurrentDeployment, 1e18);
        //FundMe(payable(which contract address are we funding).fund{value: }()
        FundMe(payable(theCurrentDeployment)).fund{value: SENT}();

        console.log("We are funding the FundMe contract with %s", SENT);
    }

    function run() external {
        //Let's use the DevOps tool to fetch the CA of the latest deployment
        address theCurrentDeployment = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );

        vm.startBroadcast();
        //let's fund the contract now
        fundingFundMe(theCurrentDeployment);
        vm.stopBroadcast();
    }
}

contract WithdrawingFundMe is Script {
    function run() external {
        address CurrentDeployment = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );

        vm.startBroadcast();
        withdrawingFundMe(CurrentDeployment);
        vm.stopBroadcast();
    }

    function withdrawingFundMe(address CurrentDeployment) public {
        vm.startBroadcast();
        FundMe(payable(CurrentDeployment)).withdraw();
        vm.stopBroadcast();
    }
}
