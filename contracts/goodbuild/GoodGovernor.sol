// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// GoodBuild template: a DAO (OpenZeppelin's Governor) voting with a GoodVotesToken. Holders propose, vote For, Against or Abstain, and a proposal that passes its quorum is executed by the DAO itself, which can hold and send funds. Times are in seconds.
/// Built from audited OpenZeppelin parts and tested by GoodBuild. Inherit it; don't copy or edit it.

import {Governor} from "@openzeppelin/contracts/governance/Governor.sol";
import {GovernorSettings} from "@openzeppelin/contracts/governance/extensions/GovernorSettings.sol";
import {GovernorCountingSimple} from "@openzeppelin/contracts/governance/extensions/GovernorCountingSimple.sol";
import {GovernorVotes} from "@openzeppelin/contracts/governance/extensions/GovernorVotes.sol";
import {GovernorVotesQuorumFraction} from "@openzeppelin/contracts/governance/extensions/GovernorVotesQuorumFraction.sol";
import {IVotes} from "@openzeppelin/contracts/governance/utils/IVotes.sol";

import {Context} from "@openzeppelin/contracts/utils/Context.sol";
import {GoodBuildContext} from "./GoodBuildContext.sol";

abstract contract GoodGovernor is Governor, GovernorSettings, GovernorCountingSimple, GovernorVotes, GovernorVotesQuorumFraction, GoodBuildContext {
    // Who is calling: the person, also when their tap came through GoodBuildTap (GoodBuildContext, D255).
    function _msgSender() internal view virtual override(Context, GoodBuildContext) returns (address) {
        return GoodBuildContext._msgSender();
    }

    function _msgData() internal view virtual override(Context, GoodBuildContext) returns (bytes calldata) {
        return GoodBuildContext._msgData();
    }

    function _contextSuffixLength() internal view virtual override(Context, GoodBuildContext) returns (uint256) {
        return GoodBuildContext._contextSuffixLength();
    }

    /// votingDelay_ and votingPeriod_ in seconds; quorumPercent_ of all votes must take part (For + Abstain).
    constructor(string memory name_, IVotes token_, uint48 votingDelay_, uint32 votingPeriod_, uint256 proposalThreshold_, uint256 quorumPercent_)
        Governor(name_)
        GovernorSettings(votingDelay_, votingPeriod_, proposalThreshold_)
        GovernorVotes(token_)
        GovernorVotesQuorumFraction(quorumPercent_)
    {}

    function votingDelay() public view virtual override(Governor, GovernorSettings) returns (uint256) {
        return super.votingDelay();
    }

    function votingPeriod() public view virtual override(Governor, GovernorSettings) returns (uint256) {
        return super.votingPeriod();
    }

    function quorum(uint256 timepoint) public view virtual override(Governor, GovernorVotesQuorumFraction) returns (uint256) {
        return super.quorum(timepoint);
    }

    function proposalThreshold() public view virtual override(Governor, GovernorSettings) returns (uint256) {
        return super.proposalThreshold();
    }
}
