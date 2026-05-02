//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/Mock/Mock.sol";

contract HelperConfig is Script {
    NetworkConfig public activeNetworkConfig;
    uint8 private constant Decimal = 8;
    int256 private constant InitialAnswer = 2000e8;

    struct NetworkConfig {
        address priceFeed;
    }

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = sepoliaUSDConfig();
        } else if (block.chainid == 1) {
            activeNetworkConfig = ethUSDConfig();
        } else {
            activeNetworkConfig = anvilUSDconfig();
        }
    }

    function sepoliaUSDConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory sepoliaUSD = NetworkConfig({priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306});

        return sepoliaUSD;
    }

    function ethUSDConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory ethUSD = NetworkConfig({priceFeed: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419});
        return ethUSD;
    }

    function anvilUSDconfig() public returns (NetworkConfig memory) {
        if (activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig;
        }

        vm.startBroadcast();
        MockV3Aggregator mockAggregator = new MockV3Aggregator(Decimal, InitialAnswer);
        vm.stopBroadcast();

        NetworkConfig memory anvilUSD = NetworkConfig({priceFeed: address(mockAggregator)});
        return anvilUSD;
    }
}
