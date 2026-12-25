// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {GoodGovernor} from "./goodbuild/GoodGovernor.sol";
import {GoodVotesToken} from "./goodbuild/GoodVotesToken.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {IVotes} from "@openzeppelin/contracts/governance/utils/IVotes.sol";

error InvalidFundingAmount();
error InvalidSpendingMotion();

contract ClubSeatVotes is GoodVotesToken {
    constructor(address founder) GoodVotesToken("Engineering Society Votes", "ENGV", 100 ether, founder) {}
}

contract FootbridgeVault99b8 is GoodGovernor, ReentrancyGuard {
    using SafeERC20 for IERC20;
    struct Entry {
        uint256 id;
        string title;
        address person;
        uint256 amount;
        uint8 state;
    }

    struct Motion {
        uint256 proposalId;
        address recipient;
        uint256 amount;
        string purpose;
    }
    IERC20 public immutable gd;
    Motion[] private motions;

    constructor(IERC20 gd_, address founder_) GoodGovernor("Engineering Society Treasury", IVotes(address(new ClubSeatVotes(founder_))), 60, 3 days, 1 ether, 50) {
        gd = gd_;
    }

    function fundTreasury(uint256 amount) external nonReentrant {
        if (amount == 0) revert InvalidFundingAmount();
        gd.safeTransferFrom(_msgSender(), address(this), amount);
    }

    function requestSpend(address recipient, uint256 amount, string calldata purpose) external {
        if (!(recipient != address(0) && amount > 0 && bytes(purpose).length > 0 && bytes(purpose).length <= 96)) revert InvalidSpendingMotion();
        (address[] memory targets, uint256[] memory values, bytes[] memory calls) = _payload(recipient, amount);
        uint256 proposal = propose(targets, values, calls, purpose);
        motions.push(Motion(proposal, recipient, amount, purpose));
    }

    function voteOn(uint256 id, uint8 support) external {
        castVote(motions[id - 1].proposalId, support);
    }

    function executeSpend(uint256 id) external {
        Motion storage motion = motions[id - 1];
        (address[] memory targets, uint256[] memory values, bytes[] memory calls) = _payload(motion.recipient, motion.amount);
        execute(targets, values, calls, keccak256(bytes(motion.purpose)));
    }

    function pay(address recipient, uint256 amount) external onlyGovernance nonReentrant {
        gd.safeTransfer(recipient, amount);
    }

    function _payload(address recipient, uint256 amount) private view returns (address[] memory targets, uint256[] memory values, bytes[] memory calls) {
        targets = new address[](1);
        targets[0] = address(this);
        values = new uint256[](1);
        calls = new bytes[](1);
        calls[0] = abi.encodeCall(this.pay, (recipient, amount));
    }

    function dashboard(address user) external view returns (uint256[4] memory m, Entry[] memory rows) {
        ClubSeatVotes votes = ClubSeatVotes(address(token()));
        m = [gd.balanceOf(address(this)), motions.length, votes.getVotes(user) / 1 ether, uint256(uint160(address(votes)))];
        uint256 size = motions.length < 8 ? motions.length : 8;
        rows = new Entry[](size);
        for (uint256 i; i < size; ++i) {
            uint256 index = motions.length - 1 - i;
            Motion storage motion = motions[index];
            rows[i] = Entry(index + 1, motion.purpose, motion.recipient, motion.amount, uint8(state(motion.proposalId)));
        }
    }
}
