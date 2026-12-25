// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, Actor} from "@goodbuild/Test.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

interface PaymentObserver { function onFixturePayment() external; }

contract CallbackDollar is ERC20 {
    PaymentObserver private observer;
    uint256 public callbacks;

    constructor() ERC20("Test Dollar", "TEST") {}
    function mint(address to, uint256 amount) external { _mint(to, amount); }
    function observe(PaymentObserver next) external { observer = next; }

    function _update(address from, address to, uint256 amount) internal override {
        super._update(from, to, amount);
        PaymentObserver next = observer;
        if (address(next) != address(0)) {
            delete observer;
            ++callbacks;
            next.onFixturePayment();
        }
    }
}

import {FootbridgeVault99b8} from "../FootbridgeVault99b8.sol";

contract FootbridgeVault99b8Test is Test, PaymentObserver {
    CallbackDollar private gd;
    FootbridgeVault99b8 private app;
    Actor private guest;
    Actor private another;
    bool private nestedBlocked;

    function setUp() public {
        gd = new CallbackDollar();
        app = new FootbridgeVault99b8(gd, address(this));
        guest = newActor();
        another = newActor();
        gd.mint(address(this), 10000 ether);
        gd.mint(address(guest), 10000 ether);
        gd.approve(address(app), 10000 ether);
        
    }

    function testExploitUnauthorizedCall() public {
        app.fundTreasury(600 ether);
        expectRevert(guest, address(app), abi.encodeCall(app.pay, (address(guest), 600 ether)), "treasury requires a successful vote");
        assertEq(gd.balanceOf(address(app)), 600 ether, "unapproved funds stayed in the treasury");
    }

    function testExploitReentrancy() public {
        gd.observe(this);
        app.fundTreasury(600 ether);
        assertEq(gd.callbacks(), 1, "ERC20 observer ran during payment");
        assertTrue(nestedBlocked, "the nested operation was blocked");
        assertEq(gd.balanceOf(address(app)), 600 ether, "received exactly one transfer");
    }

    function onFixturePayment() external {
        require(msg.sender == address(gd));
        try app.fundTreasury(600 ether) {} catch { nestedBlocked = true; }
    }

    function testOwnerIsTheWalletPassedIn() public {
        assertEq(ERC20(address(app.token())).balanceOf(address(this)), 100 ether, "the wallet passed in holds the founding votes");
    }

    
}
