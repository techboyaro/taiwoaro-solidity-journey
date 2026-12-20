// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {SimpleVault} from "../src/SimpleVault.sol";

contract SimpleVaultTest is Test {
    SimpleVault vault;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        vault = new SimpleVault();
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
    }

    function testDepositRecordsBalance() public {
        vm.prank(alice);
        vault.deposit{value: 2 ether}();
        assertEq(vault.balances(alice), 2 ether);
    }

    function testWithdrawOwnMoney() public {
        vm.startPrank(alice);
        vault.deposit{value: 2 ether}();
        vault.withdraw(1 ether);
        vm.stopPrank();
        assertEq(vault.balances(alice), 1 ether);
        assertEq(alice.balance, 9 ether);
    }

    function testCannotWithdrawMoreThanDeposited() public {
        vm.prank(alice);
        vault.deposit{value: 1 ether}();

        vm.prank(bob);
        vm.expectRevert(SimpleVault.InsufficientBalance.selector);
        vault.withdraw(1 ether);
    }

    function testZeroDepositReverts() public {
        vm.prank(alice);
        vm.expectRevert(SimpleVault.ZeroAmount.selector);
        vault.deposit{value: 0}();
    }
}