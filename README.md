# BitUnion Protocol - Decentralized Bitcoin Treasury Management

---

## 🧭 Overview

**BitUnion** is a decentralized Bitcoin treasury management protocol built on the **Stacks Layer 2** platform. It introduces a **secure, transparent, and decentralized governance system** for managing pooled Bitcoin-denominated assets. By leveraging programmable Bitcoin via Stacks and the Clarity smart contract language, BitUnion offers a novel solution that empowers communities to collectively make high-stakes investment decisions without relying on centralized intermediaries.

BitUnion is designed for both **institutional and retail users**, offering the benefits of **institutional-grade security**, **dynamic DAO governance**, and **on-chain proposal execution**. Governance rights are earned through STX deposits, which are time-locked to prevent manipulation and ensure alignment between voting power and long-term commitment.

---

## ⚙️ System Architecture

BitUnion operates as a **DAO-based treasury protocol** governed by governance token holders. The core components of the system are:

* **Governance Token:** A non-transferable token minted upon STX deposit, used to vote on proposals.
* **Time-Locked Deposits:** Participants deposit STX to gain voting rights and must wait for a lock period before withdrawal.
* **Proposals:** Members can create investment proposals that allocate treasury funds to specific targets.
* **Voting:** Weighted by governance tokens, voting is subject to anti-manipulation constraints.
* **Execution:** Approved proposals (majority "yes" vote) are automatically executed on-chain after expiration.

---

## 🔐 Contract Architecture

The BitUnion protocol is implemented entirely in a **single modular Clarity smart contract**, following secure patterns for treasury management, governance, and execution. Here's a breakdown of the architecture:

### ✅ Initialization

* **Function:** `initialize`
* **Role:** One-time setup by the contract deployer (owner).
* **Access:** Restricted to the contract owner.

---

### 💰 Treasury Participation

* **Function:** `deposit`

* **Flow:**

  * Participants deposit STX.
  * Receive proportional governance tokens.
  * Deposit is locked for a configurable period (default: 10 days).

* **Security:** Time-lock prevents flash attacks and ensures commitment.

* **Function:** `withdraw`

* **Flow:**

  * Burns governance tokens.
  * Releases locked STX post lock period.

---

### 📜 Proposal Lifecycle

#### 1. **Create Proposal**

* **Function:** `create-proposal`
* **Params:**

  * `description` – Max 256-character ASCII string.
  * `amount` – STX allocation amount.
  * `target` – Recipient principal.
  * `duration` – Voting window (min: 1 day, max: 14 days).
* **Restrictions:**

  * Only users with governance tokens can propose.
  * Cannot target the protocol contract itself.

#### 2. **Vote on Proposal**

* **Function:** `vote`
* **Mechanism:**

  * Time-weighted voting power based on token balance.
  * Prevents double-voting using unique vote records.
  * Voting ends at `expires-at` block.

#### 3. **Execute Proposal**

* **Function:** `execute-proposal`
* **Conditions:**

  * Voting period has expired.
  * "Yes" votes > "No" votes.
  * Proposal not already executed.
  * Protocol treasury has sufficient balance.
* **Result:**

  * Transfers STX to target address.
  * Marks proposal as executed.

---

### 🔍 Read-Only Queries

* `get-balance`: Governance token balance.
* `get-total-supply`: Total governance tokens in circulation.
* `get-proposal`: Fetch proposal details.
* `get-deposit-info`: Retrieve deposit and lock details.
* `get-vote`: View individual vote status.

---

## 🗄️ Data Model

| Map / Var         | Purpose                                                   |
| ----------------- | --------------------------------------------------------- |
| `balances`        | Governance token balances by principal                    |
| `deposits`        | STX deposits with time-lock and last reward tracking      |
| `proposals`       | Proposal metadata: description, target, votes, expiration |
| `votes`           | Records of votes cast per proposal by voter               |
| `total-supply`    | Total minted governance tokens                            |
| `proposal-count`  | Counter for assigning unique proposal IDs                 |
| `minimum-deposit` | Participation threshold (default: 1 STX)                  |
| `lock-period`     | Minimum deposit lock period (default: 10 days)            |

---

## 🔁 Data Flow Summary

```plaintext
[User Deposit STX]
       ↓
[Governance Token Minted]
       ↓
[User Creates Proposal] ← Requires governance tokens
       ↓
[Users Vote on Proposal]
       ↓
[Proposal Expires]
       ↓
[If Approved → Execute Proposal (STX transferred)]
```

---

## 🛡 Security Considerations

* **Time-Locked Deposits:** Prevents rapid entry/exit and ensures stable governance.
* **Double-Vote Protection:** Every vote is recorded and verified per proposal.
* **Proposal Validation:** All parameters strictly validated before acceptance.
* **Fail-Safe Execution:** Fund transfers only occur if all conditions are met, including treasury balance checks.

---

## 🧪 Development & Deployment Notes

* **Language:** [Clarity](https://docs.stacks.co/write-smart-contracts/clarity-lang) (Stacks’ smart contract language)
* **Testnet Deployment:** Recommended before mainnet launch.
* **Auditing:** Strongly advised prior to protocol activation.
* **Upgradeability:** This version is immutable; for future versions, consider upgrade proxies or modular governance extensions.

---

## 🔄 Extensibility Roadmap (Suggestions)

* **Rewards System:** Incorporate yield distribution based on governance participation.
* **Modular Governance:** Support for delegated voting or reputation-weighted voting.
* **Multi-Treasury Support:** Diversify across wrapped BTC, sBTC, and DeFi instruments.
* **Rebalancing Engine:** Automated reallocation based on proposal outcomes or KPIs.

---

## 📄 License

This protocol is released under an open-source license (to be specified by maintainers).

---

## 🧑‍💻 Maintainers & Contribution

BitUnion is maintained by a decentralized team of Stacks developers. Contributions, suggestions, and audits are welcome via PRs or issues.

---

## 📬 Contact & Community

* Discord: *\[Insert community link]*
* GitHub: *\[Insert GitHub repo URL]*
* Stacks Forum: *\[Insert relevant thread]*

---

## 🏁 Conclusion

BitUnion aims to **redefine Bitcoin treasury management** by merging the best of Bitcoin's self-sovereignty with the programmable, transparent, and community-first ethos of DeFi. Whether you're a DAO, fund manager, or individual, BitUnion provides a secure, fair, and transparent way to put your Bitcoin to work—without giving up control.
