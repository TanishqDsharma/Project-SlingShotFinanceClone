// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/SplitRoute.sol";
import "forge-std/Script.sol";

contract Deploy is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        DemoAsset first = new DemoAsset();
        DemoAsset last = new DemoAsset();
        Market left = new Market(address(first), address(last), actor);
        Market right = new Market(address(first), address(last), actor);
        SplitRoute route = new SplitRoute();
        IVenue one = IVenue(address(left));
        IVenue two = IVenue(address(right));
        first.faucet(actor, 300 ether);
        last.faucet(actor, 200 ether);
        first.approve(address(left), 100 ether);
        first.approve(address(right), 100 ether);
        last.approve(address(left), 100 ether);
        last.approve(address(right), 100 ether);
        left.join(100 ether, 100 ether, 1);
        right.join(100 ether, 100 ether, 1);
        first.approve(address(route), 100 ether);
        vm.stopBroadcast();
    }
}

contract LocalDemo is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        DemoAsset first = new DemoAsset();
        DemoAsset last = new DemoAsset();
        Market left = new Market(address(first), address(last), actor);
        Market right = new Market(address(first), address(last), actor);
        SplitRoute route = new SplitRoute();
        IVenue one = IVenue(address(left));
        IVenue two = IVenue(address(right));
        first.faucet(actor, 300 ether);
        last.faucet(actor, 200 ether);
        first.approve(address(left), 100 ether);
        first.approve(address(right), 100 ether);
        last.approve(address(left), 100 ether);
        last.approve(address(right), 100 ether);
        left.join(100 ether, 100 ether, 1);
        right.join(100 ether, 100 ether, 1);
        first.approve(address(route), 100 ether);
        uint256 expected = route.preview(one, two, true, 1 ether, 1 ether);
        route.split(one, two, true, 1 ether, 1 ether, expected, block.timestamp + 1 hours);
        vm.stopBroadcast();
    }
}
