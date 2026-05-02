//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {FundMeDeploy} from "../../script/FundMe.s.sol";

contract fundMeTest is Test {
    FundMe fundMe;

    uint256 constant SENT = 0.1 ether;
    uint256 constant STARTING_BALANCE = 20 ether;
    address USER = makeAddr("user");

    function setUp() public {
        //fundMe = new FundMe();
        FundMeDeploy deploy = new FundMeDeploy();
        fundMe = deploy.run();
        vm.deal(USER, STARTING_BALANCE);
    }

    function testMinimumUSD() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwn() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeed() public view {
        uint256 priceFeed = fundMe.getVersion();
        assertEq(priceFeed, 4);
    }

    function testCheckRequiredEthWasSent() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testPopAddressToFunder() public {
        vm.prank(USER);
        fundMe.fund{value: SENT}();
        uint256 fundedAmount = fundMe.getAddressToAmountFunded(USER);
        assertEq(fundedAmount, SENT);
    }

    function testFunderAddedToList() public {
        vm.prank(USER);
        fundMe.fund{value: SENT}();

        address funder = fundMe.getFunder(0);

        assertEq(funder, USER);
    }

    modifier funded() {
        vm.prank(USER);
        vm.deal(USER, STARTING_BALANCE);
        fundMe.fund{value: SENT}();
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.prank(USER);
        vm.expectRevert();
        fundMe.withdraw();
    }

    function testWithdrawFunction() public funded {
        uint256 startingFunderBalance = fundMe.getOwner().balance;

        uint256 startingContractBalance = address(fundMe).balance;

        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        uint256 endFunderBalance = fundMe.getOwner().balance;
        uint256 endContractBalance = address(fundMe).balance;

        assertEq(endContractBalance, 0);
        assertEq(
            startingFunderBalance + startingContractBalance,
            endFunderBalance
        );
    }

    function testMultipleWithdrawFunders() public funded {
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), STARTING_BALANCE);
            fundMe.fund{value: SENT}();
        }
        uint256 startingFunderBalance = fundMe.getOwner().balance;
        uint256 startingContractBalance = address(fundMe).balance;

        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        assertEq(address(fundMe).balance, 0);
        assertEq(
            startingFunderBalance + startingContractBalance,
            fundMe.getOwner().balance
        );
    }

    function testCheaperMultipleWithdraw() public funded {
        uint160 FundersIndex = 1;
        uint160 FundersLength = 10;

        for (uint160 i = FundersIndex; i < FundersLength; i++) {
            hoax(address(i), STARTING_BALANCE);
            fundMe.fund{value: SENT}();
        }
        uint256 startingFundersBalance = fundMe.getOwner().balance;
        uint256 startingContractBalance = address(fundMe).balance;

        vm.startPrank(fundMe.getOwner());
        fundMe.CheaperWithdraw();
        vm.stopPrank();

        assertEq(address(fundMe).balance, 0);
        assertEq(
            startingFundersBalance + startingContractBalance,
            fundMe.getOwner().balance
        );
    }
}
