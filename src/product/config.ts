import { FootbridgeVault99b8Abi, FootbridgeVault99b8Address } from "../contracts";
import { chain } from "../lib/chain";
import { toHex } from "viem";
import type { Action, Field, Snapshot } from "./types";
import { amount, integer, text, walletAddress } from "./types";

export const address = FootbridgeVault99b8Address[chain.id];
export const abi = FootbridgeVault99b8Abi;
export const display = {
  "note": "The publisher starts with 100 voting units and distributes them to members. Delegate to yourself before a proposal’s snapshot. Voting lasts three days. A spend needs a majority and 50% quorum before anyone can execute it.",
  "empty": "No expenses have been proposed. Put a recipient, amount and purpose on the record.",
  "ledger": "Spending motions",
  "actionTitle": "Treasury desk",
  "metricLabels": [
    "Treasury balance",
    "Spending motions",
    "Your voting power"
  ],
  "units": [
    "gd",
    "count",
    "count"
  ],
  "rowUnit": "gd",
  "states": [
    "Pending",
    "Active",
    "Cancelled",
    "Defeated",
    "Approved",
    "Queued",
    "Expired",
    "Paid"
  ],
  "mark": "⊞"
};
export function actions(data: Snapshot, account: string): Action[] {
  const votes = toHex(data.metrics[3], { size: 20 });
  const result: Action[] = [
    { button: "Add G$ to treasury", done: "Treasury funded", method: "fundTreasury", fields: [{ key: "amount", label: "Amount (G$)", kind: "amount", example: "100" }],
      args: (v) => [amount(v.amount)], spend: (v) => amount(v.amount) },
    { button: "Activate my votes", done: "Voting power delegated", method: "delegate", to: votes,
      signature: "function delegate(address delegatee)", args: () => [account] },
    { button: "Send voting units", done: "Voting units sent", method: "transfer", to: votes,
      signature: "function transfer(address to, uint256 value) returns (bool)", fields: [{ key: "person", label: "Recipient wallet", kind: "address", example: "0x…" }, { key: "amount", label: "Voting units", kind: "amount" }],
      args: (v) => [walletAddress(v.person), amount(v.amount)] },
  ];
  if (data.metrics[2]) result.push({ button: "Propose spending", done: "Spending proposed", method: "requestSpend",
    fields: [{ key: "title", label: "Title", kind: "text" }, { key: "person", label: "Recipient wallet", kind: "address", example: "0x…" }, { key: "amount", label: "Amount (G$)", kind: "amount", example: "100" }], args: (v) => [walletAddress(v.person), amount(v.amount), text(v.title)] });
  if (data.rows.some((row) => row.state === 1)) result.push(
    ...["Against", "For", "Abstain"].map((label, support) => ({ button: "Vote " + label.toLowerCase(), done: "Treasury vote recorded", method: "voteOn",
      fields: [{ key: "id", label: "Record number", kind: "integer", example: "1" }] as Field[], args: (v: Record<string, string>) => [integer(v.id), support] })));
  if (data.rows.some((row) => row.state === 4)) result.push({ button: "Pay approved expense", done: "Approved expense paid", method: "executeSpend",
    fields: [{ key: "id", label: "Record number", kind: "integer", example: "1" }], args: (v) => [integer(v.id)] });
  return result;
}
