//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {FundMeDeploy} from "../../script/FundMe.s.sol";
import {FundingFundMe, WithdrawingFundMe} from "../../script/Interactions.s.sol";

contract FundMeIntegrationTest is Test {
    FundMe fundMe;

    uint256 constant SENT = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;

    address USER = makeAddr("user");

    function setUp() external {
        FundMeDeploy deployFundMe = new FundMeDeploy();
        fundMe = deployFundMe.run();

        //vm.deal(address(fundFundMe), STARTING_BALANCE);
    }

    function testUserCanFund() public {
        FundingFundMe fundFundMe = new FundingFundMe();
        //vm.prank(USER);
        vm.deal(address(fundFundMe), 1e18);
        fundFundMe.fundingFundMe(address(fundMe));

        address funder = fundMe.getFunder(0);
        assertEq(funder, address(fundFundMe));
    }

    function testUserCanWithdraw() public {
        FundingFundMe fundFundMe = new FundingFundMe();

        vm.deal(address(fundFundMe), 1e18);
        fundFundMe.fundingFundMe(address(fundMe));

        WithdrawingFundMe withdrawFundMe = new WithdrawingFundMe();
        withdrawFundMe.withdrawingFundMe(address(fundMe));

        assertEq(address(fundMe).balance, 0);
    }
}
