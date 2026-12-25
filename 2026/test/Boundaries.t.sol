// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/SplitRoute.sol";
import "forge-std/Test.sol";

contract Boundaries is Test {
    address actor = address(0xA11CE);
    DemoAsset first;
    DemoAsset last;
    Market left;
    Market right;
    SplitRoute route;
    IVenue one;
    IVenue two;

    function setUp() public {
        vm.deal(actor, 100 ether);
        vm.startPrank(actor);
        first = new DemoAsset();
        last = new DemoAsset();
        left = new Market(address(first), address(last), actor);
        right = new Market(address(first), address(last), actor);
        route = new SplitRoute();
        one = IVenue(address(left));
        two = IVenue(address(right));
        first.faucet(actor, 300 ether);
        last.faucet(actor, 200 ether);
        first.approve(address(left), 100 ether);
        first.approve(address(right), 100 ether);
        last.approve(address(left), 100 ether);
        last.approve(address(right), 100 ether);
        left.join(100 ether, 100 ether, 1);
        right.join(100 ether, 100 ether, 1);
        first.approve(address(route), 100 ether);
        vm.stopPrank();
    }

    function testMarketBoundaries() public {
        vm.startPrank(actor);
        DemoAsset asset = new DemoAsset();
        asset.faucet(actor, 1000 ether);
        Market market = new Market(address(0), address(asset), actor);
        asset.approve(address(market), type(uint256).max);
        vm.expectRevert();
        market.join(0, 1, 1);
        vm.expectRevert();
        market.join{value: 1 ether}(1 ether, 100 ether, 100 ether);
        market.join{value: 1 ether}(1 ether, 100 ether, 1);
        vm.expectRevert();
        market.join{value: 1 ether}(1 ether, 99 ether, 1);
        market.join{value: 1 ether}(1 ether, 100 ether, 1);
        vm.expectRevert();
        market.leave(1 ether, 10 ether, 0);
        vm.expectRevert();
        market.trade(true, false, 1, 1, actor, 0);
        vm.expectRevert();
        market.trade(false, true, 1 ether, 1, actor, block.timestamp);
        vm.expectRevert();
        market.trade(true, false, 1 ether, 200 ether, actor, block.timestamp);
        vm.expectRevert();
        market.trade(true, false, 1 ether, 1, actor, block.timestamp);
        market.trade(false, true, 0.1 ether, 20 ether, actor, block.timestamp);
        market.trade{value: 0.1 ether}(true, false, 0.1 ether, 1, actor, block.timestamp);
        market.leave(market.balanceOf(actor), 1, 1);
        assertEq(market.totalSupply(), 0);
    }

    function testNativeSplit() public {
        vm.startPrank(actor);
        Market a = new Market(address(0), address(last), actor);
        Market b = new Market(address(0), address(last), actor);
        last.faucet(actor, 200 ether);
        last.approve(address(a), 100 ether);
        last.approve(address(b), 100 ether);
        a.join{value: 1 ether}(1 ether, 100 ether, 1);
        b.join{value: 1 ether}(1 ether, 100 ether, 1);
        IVenue x = IVenue(address(a));
        IVenue y = IVenue(address(b));
        vm.expectRevert();
        route.split(x, y, true, 1, 1, 1, block.timestamp);
        vm.expectRevert();
        route.split(x, one, true, 1, 1, 1, block.timestamp);
        route.split{value: 0.2 ether}(x, y, true, 0.1 ether, 0.1 ether, 1, block.timestamp);
        last.approve(address(route), 2 ether);
        route.split(x, y, false, 1 ether, 1 ether, 1, block.timestamp);
        assertEq(address(route).balance, 0);
    }

    function testMarketConfiguration() public {
        vm.expectRevert();
        new Market(actor, actor, actor);
        vm.startPrank(actor);
        DemoAsset t = new DemoAsset();
        Market m = new Market(address(0), address(t), actor);
        t.faucet(actor, 2 ether);
        t.approve(address(m), 2 ether);
        m.join{value: 1 ether}(1 ether, 1 ether, 1);
        vm.expectRevert();
        m.trade{value: 1}(true, false, 1, 0, actor, block.timestamp);
        vm.expectRevert();
        m.trade(false, true, 1 ether + 1, 1, actor, block.timestamp);
        vm.expectRevert();
        m.trade(false, false, 10, 1, address(0), block.timestamp);
    }
}
