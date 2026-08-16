// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {Fund} from "../src/Fund.sol";

contract FundTest is Test {
    Fund fund;

    function setUp() public {
        fund = new Fund();
    }

    function testOwnerIsSet() public {
        assertEq(fund.owner(), address(this));
    }
function testFund() public {
    vm.deal(address(1), 10 ether);

    vm.prank(address(1));
    fund.fund{value: 1 ether}();

    assertEq(
        fund.addresstoAmountofEth(address(1)),
        1 ether
    );
}
function testWithdraw() public {
    vm.deal(address(this), 1 ether);

    fund.fund{value: 1 ether}();

    assertEq(address(fund).balance, 1 ether);

    fund.withdraw();

    assertEq(address(fund).balance, 0);
}

receive () external payable {}



function testRefund() public {
    vm.deal(address(1), 10 ether);

    vm.prank(address(1));
    fund.fund{value: 1 ether}();

    uint256 balanceBefore = address(1).balance;

    vm.prank(address(1));
    fund.refund();

    uint256 balanceAfter = address(1).balance;

    assertEq(balanceAfter, balanceBefore + 1 ether);

    assertEq(
        fund.addresstoAmountofEth(address(1)),
        0
    );
}

function testRefundWithoutFunds() public {
    vm.prank(address(1));

    vm.expectRevert("No funds to refund");

    fund.refund();
}

function testCannotRefundTwice() public {
    vm.deal(address(1), 10 ether);

    vm.prank(address(1));
    fund.fund{value: 1 ether}();

    vm.prank(address(1));
    fund.refund();

    vm.prank(address(1));
    vm.expectRevert("No funds to refund");

    fund.refund();
}
function testUsersCanRefundSeparately() public {
    vm.deal(address(1), 10 ether);
    vm.deal(address(2), 10 ether);

    vm.prank(address(1));
    fund.fund{value: 1 ether}();

    vm.prank(address(2));
    fund.fund{value: 2 ether}();

    uint256 user1BalanceBefore = address(1).balance;
    uint256 user2BalanceBefore = address(2).balance;

    vm.prank(address(1));
    fund.refund();

    assertEq(
        address(1).balance,
        user1BalanceBefore + 1 ether
    );

    assertEq(
        fund.addresstoAmountofEth(address(1)),
        0
    );

    assertEq(
        fund.addresstoAmountofEth(address(2)),
        2 ether
    );

    assertEq(
        address(2).balance,
        user2BalanceBefore
    );
}

function testRefundThenWithdraw() public {
    vm.deal(address(1), 10 ether);

    vm.prank(address(1));
    fund.fund{value: 1 ether}();

    vm.deal(address(2), 10 ether);

    vm.prank(address(2));
    fund.fund{value: 2 ether}();

    // User 1 환불
    vm.prank(address(1));
    fund.refund();

    // Fund에는 User 2의 2 ETH만 남아있어야 함
    assertEq(address(fund).balance, 2 ether);

    // Owner가 남은 돈을 출금
    uint256 ownerBalanceBefore = address(this).balance;

    fund.withdraw();

    assertEq(address(fund).balance, 0);
    assertEq(address(this).balance, ownerBalanceBefore + 2 ether);

    // User 1은 환불됐으므로 mapping = 0
    assertEq(
        fund.addresstoAmountofEth(address(1)),
        0
    );

    
    assertEq(
        fund.addresstoAmountofEth(address(2)),
        0
    );
}
function testRefundAllFunds() public {
    vm.deal(address(1), 10 ether);

    vm.startPrank(address(1));

    fund.fund{value: 1 ether}();
    fund.fund{value: 2 ether}();

    uint256 balanceBefore = address(1).balance;

    fund.refund();

    vm.stopPrank();

    assertEq(
        address(1).balance,
        balanceBefore + 3 ether
    );

    assertEq(
        fund.addresstoAmountofEth(address(1)),
        0
    );

    assertEq(
        address(fund).balance,
        0
    );
}
function testFunderIsAdded() public {
    vm.deal(address(1), 10 ether);

    vm.prank(address(1));
    fund.fund{value: 1 ether}();

    assertEq(
        fund.Funders(0),
        address(1)
    );

    assertEq(
        fund.hasFunded(address(1)),
        true
    );
}
function testFunderIsNotAddedTwice() public {
    vm.deal(address(1), 10 ether);

    vm.startPrank(address(1));

    fund.fund{value: 1 ether}();
    fund.fund{value: 2 ether}();

    vm.stopPrank();

    assertEq(fund.getFundersLength(), 1);
    assertEq(fund.Funders(0), address(1));

    assertEq(
        fund.addresstoAmountofEth(address(1)),
        3 ether
    );
}

function testMultipleFunders() public {
    vm.deal(address(1), 10 ether);
    vm.deal(address(2), 10 ether);

    vm.prank(address(1));
    fund.fund{value: 1 ether}();

    vm.prank(address(2));
    fund.fund{value: 2 ether}();

    assertEq(fund.getFundersLength(), 2);

    assertEq(fund.Funders(0), address(1));
    assertEq(fund.Funders(1), address(2));

    assertEq(
        fund.addresstoAmountofEth(address(1)),
        1 ether
    );

    assertEq(
        fund.addresstoAmountofEth(address(2)),
        2 ether
    );
}


}






