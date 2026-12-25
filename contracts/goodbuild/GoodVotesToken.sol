// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// GoodBuild template: a voting token (ERC-20 with OpenZeppelin's ERC20Votes) for a DAO. A fixed supply, minted once to the holder. Holders delegate (to themselves or someone else) to vote; votes are counted at the moment a proposal started, so tokens bought later can't swing it. Time is in seconds.
/// Built from audited OpenZeppelin parts and tested by GoodBuild. Inherit it; don't copy or edit it.

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {ERC20Votes} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Votes.sol";
import {Nonces} from "@openzeppelin/contracts/utils/Nonces.sol";

import {Context} from "@openzeppelin/contracts/utils/Context.sol";
import {GoodBuildContext} from "./GoodBuildContext.sol";

abstract contract GoodVotesToken is ERC20, ERC20Permit, ERC20Votes, GoodBuildContext {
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

    error ZeroHolder();

    constructor(string memory name_, string memory symbol_, uint256 supply_, address holder_) ERC20(name_, symbol_) ERC20Permit(name_) {
        if (holder_ == address(0)) revert ZeroHolder();
        _mint(holder_, supply_);
    }

    function clock() public view virtual override returns (uint48) {
        return uint48(block.timestamp);
    }

    // solhint-disable-next-line func-name-mixedcase
    function CLOCK_MODE() public view virtual override returns (string memory) {
        return "mode=timestamp";
    }

    function _update(address from, address to, uint256 value) internal virtual override(ERC20, ERC20Votes) {
        super._update(from, to, value);
    }

    function nonces(address owner) public view virtual override(ERC20Permit, Nonces) returns (uint256) {
        return super.nonces(owner);
    }
}
