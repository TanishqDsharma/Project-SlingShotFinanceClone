// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/SplitRoute.sol";
import "forge-std/Test.sol";

contract Suite is Test {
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

    function testWorkflow() public {
        vm.startPrank(actor);
        uint256 expected = route.preview(one, two, true, 1 ether, 1 ether);
        route.split(one, two, true, 1 ether, 1 ether, expected, block.timestamp + 1 hours);
        assertEq(last.balanceOf(actor), expected);
        vm.expectRevert();
        route.split(one, two, true, 1 ether, 1 ether, 3 ether, block.timestamp);
        vm.stopPrank();
    }

    function testFuzzSplit(uint64 n) public {
        vm.startPrank(actor);
        uint256 x = bound(n, 100, 1 ether);
        uint256 expected = route.preview(one, two, true, x, x);
        assertEq(route.split(one, two, true, x, x, expected, block.timestamp), expected);
    }

    function invariantAccounting() public view {
        assertTrue(first.allowance(address(route), address(left)) == 0);
    }
}
