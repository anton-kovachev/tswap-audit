<p align="center">
<img src="./images/t-swap-youtube-dimensions.png" width="400" alt="t-swap">
<br/>

# TSwap Security Audit

> **A comprehensive security audit of the TSwap decentralized exchange protocol**

This repository contains a full security audit of TSwap, a permissionless Automated Market Maker (AMM) DEX protocol similar to Uniswap v1. The audit was conducted to identify security vulnerabilities, code quality issues, and deviations from best practices.

## 📋 Table of Contents

- [About the Protocol](#about-the-protocol)
- [Audit Overview](#audit-overview)
- [Findings Summary](#findings-summary)
- [Technologies Used](#technologies-used)
- [Getting Started](#getting-started)
- [Audit Process](#audit-process)
- [Repository Structure](#repository-structure)
- [Running Tests](#running-tests)
- [Key Findings](#key-findings)
- [Resources](#resources)

## 🎯 About the Protocol

TSwap is a decentralized token exchange (DEX) that enables permissionless asset swapping at fair market prices using an Automated Market Maker (AMM) model. Instead of traditional order books, TSwap uses liquidity pools to facilitate trades.

### Core Features

- **Permissionless Swapping**: Users can swap between any ERC20 token and WETH
- **Liquidity Provision**: Users provide liquidity and earn 0.3% fees on all swaps
- **Constant Product Formula**: Maintains the invariant `x * y = k` for pricing
- **LP Tokens**: Liquidity providers receive ERC20 LP tokens representing their pool share

### Protocol Architecture

The protocol consists of two main contracts:

1. **PoolFactory**: Factory contract for creating new token/WETH pool pairs
2. **TSwapPool**: Individual pool contracts that handle swaps and liquidity management

### How It Works

Users can swap tokens in two ways:

- `swapExactInput`: Specify exact input amount, receive market-determined output
- `swapExactOutput`: Specify desired output amount, pay market-determined input

To understand the AMM model, watch: [Uniswap Explained](https://www.youtube.com/watch?v=DLu35sIqVTM)

## 🔍 Audit Overview

This security audit was conducted to identify vulnerabilities and ensure the TSwap protocol operates as intended. The audit covered:

- **Smart Contract Security**: Identification of critical vulnerabilities
- **Business Logic**: Verification of AMM mechanics and invariant preservation
- **Code Quality**: Assessment of best practices and code structure
- **Gas Optimization**: Analysis of gas-efficient patterns

### Audit Scope

**Commit Hash**: `f426f57731208727addc20adb72cb7f5bf29dc03`

**Contracts in Scope**:

```
src/
├── PoolFactory.sol    (46 nSLOC)
└── TSwapPool.sol     (315 nSLOC)
```

**Total Lines of Code**: 361 nSLOC  
**Complexity Score**: 174  
**Target Chain**: Ethereum Mainnet  
**Solidity Version**: 0.8.20

## 📊 Findings Summary

| Severity  | Count | Description                                   |
| --------- | ----- | --------------------------------------------- |
| 🔴 High   | 5     | Critical issues requiring immediate attention |
| 🟡 Medium | 2     | Significant issues affecting functionality    |
| 🟢 Low    | 2     | Minor issues and improvements                 |
| 🔵 Info   | 6     | Code quality and best practice suggestions    |
| ⚡ Gas    | 0     | Gas optimization opportunities                |

### Critical Findings Highlight

- **H-1**: Incorrect fee calculation causing 10x higher fees than intended
- **H-2**: Missing slippage protection in `swapExactOutput`
- **H-3**: Token mismatch in `sellPoolTokens` causing incorrect swaps
- **H-5**: Invariant-breaking reward mechanism draining protocol funds
- **M-1**: Missing deadline check in `deposit` function

📄 **Full Report**: [audit-data/audit-report.md](audit-data/audit-report.md)

## 🛠 Technologies Used

This audit leverages multiple tools and methodologies:

### Smart Contract Development

- **Foundry** - Fast, portable, and modular Solidity development framework
  - `forge` - Testing and compilation
  - `anvil` - Local Ethereum node
  - `chisel` - Solidity REPL for quick testing

### Security Tools

- **Slither** - Static analysis framework for Solidity
- **Aderyn** - Rust-based static analyzer for security vulnerabilities
- **Manual Review** - Line-by-line code inspection and logic verification

### Testing & Coverage

- **Forge Test** - Unit and integration tests
- **Forge Coverage** - Code coverage analysis
- **Invariant Testing** - Property-based fuzzing tests

### Documentation

- **Markdown** - Audit reports and documentation
- **Git** - Version control and audit trail

## 🚀 Getting Started

## 🚀 Getting Started

### Prerequisites

Before running the audit tools and tests, ensure you have the following installed:

- **Git**

  ```bash
  git --version  # Should return git version x.x.x
  ```

- **Foundry** (includes forge, cast, anvil, chisel)

  ```bash
  curl -L https://foundry.paradigm.xyz | bash
  foundryup
  forge --version  # Should return forge 0.2.0 or higher
  ```

- **Slither** (Optional, for static analysis)

  ```bash
  pip3 install slither-analyzer
  ```

- **Aderyn** (Optional, for additional static analysis)
  ```bash
  cargo install aderyn
  ```

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/Cyfrin/5-t-swap-audit
   cd 5-t-swap-audit
   ```

2. **Install dependencies**

   ```bash
   make install
   # Or manually:
   forge install foundry-rs/forge-std
   forge install openzeppelin/openzeppelin-contracts
   ```

3. **Build the project**
   ```bash
   forge build
   ```

## 🔬 Audit Process

The audit followed a comprehensive multi-stage methodology:

### 1. **Reconnaissance & Scoping** (Phase 1)

- Review protocol documentation and onboarding materials
- Understand the business logic and intended functionality
- Define audit scope and identify critical areas
- Map out contract interactions and data flows

### 2. **Static Analysis** (Phase 2)

```bash
# Run Slither
make slither

# Run Aderyn
make aderyn
```

Automated tools identify common vulnerabilities:

- Reentrancy risks
- Integer overflow/underflow
- Access control issues
- Unused code and gas inefficiencies

### 3. **Manual Code Review** (Phase 3)

- Line-by-line review of smart contracts
- Verification of business logic correctness
- Analysis of edge cases and error handling
- Review of mathematical formulas (AMM pricing)
- Check for deviation from best practices

### 4. **Testing & Validation** (Phase 4)

```bash
# Run all tests
forge test

# Run with verbosity
forge test -vvv

# Run specific test
forge test --match-test testFunctionName -vvv

# Check coverage
forge coverage
```

Developed:

- Unit tests for individual functions
- Integration tests for contract interactions
- Invariant/fuzzing tests for property verification
- Proof of Concept (PoC) for identified vulnerabilities

### 5. **Invariant Testing** (Phase 5)

```bash
# Run invariant tests
forge test --match-contract Invariant
```

Verified core protocol invariants:

- Constant product formula: `x * y = k`
- LP token supply matches pool share calculations
- Fee accumulation correctness

### 6. **Documentation & Reporting** (Phase 6)

- Categorize findings by severity
- Write detailed descriptions and impact analysis
- Develop PoC exploits for critical issues
- Provide remediation recommendations

## 📁 Repository Structure

```
5-t-swap-audit/
├── src/                          # Core protocol contracts
│   ├── PoolFactory.sol          # Factory for creating pools
│   └── TSwapPool.sol            # AMM pool implementation
├── test/                         # Test suite
│   └── unit/                    # Unit tests
│       ├── PoolFactoryTest.t.sol
│       ├── TSwapPool.t.sol
│       └── invariant/           # Invariant/fuzzing tests
│           ├── Invariant.t.sol
│           └── Handler.t.sol
├── script/                       # Deployment scripts
│   └── DeployTSwap.t.sol
├── audit-data/                   # Audit documentation
│   ├── audit-report.md          # Comprehensive audit report
│   └── report.md                # Aderyn analysis report
├── lib/                          # Dependencies
│   ├── forge-std/               # Foundry standard library
│   └── openzeppelin-contracts/  # OpenZeppelin contracts
├── foundry.toml                  # Foundry configuration
├── Makefile                      # Build automation
├── slither.config.json          # Slither configuration
├── scope.txt                     # Audit scope definition
├── extensive-onboarding-questions.md  # Protocol onboarding
├── t-swap-onboarded.md          # Completed onboarding
└── README.md                     # This file
```

## 🧪 Running Tests

## 🧪 Running Tests

### Basic Testing

```bash
# Run all tests
forge test

# Run with gas reporting
forge test --gas-report

# Run with detailed output
forge test -vvv

# Run specific test file
forge test --match-path test/unit/TSwapPool.t.sol

# Run specific test function
forge test --match-test testDepositWorks -vvv
```

### Coverage Analysis

```bash
# Generate coverage report
forge coverage

# Generate detailed coverage report
forge coverage --report debug > coverage-report.txt

# View coverage in LCOV format (requires genhtml)
forge coverage --report lcov
genhtml lcov.info -o coverage/
```

### Static Analysis

```bash
# Run Slither
slither . --config-file slither.config.json

# Run Aderyn
aderyn .

# Generate scope file
make scopefile
```

### Local Development

```bash
# Start local Ethereum node
anvil

# Use Chisel REPL for quick testing
chisel

# Deploy to local network
forge script script/DeployTSwap.t.sol --rpc-url http://localhost:8545 --broadcast
```

## 🔑 Key Findings

### H-1: Incorrect Fee Calculation (CRITICAL)

**Issue**: The `getInputAmountBasedOnOutput` function multiplies by 10,000 instead of 1,000, causing users to pay 10x higher fees than intended (3% instead of 0.3%).

**Impact**: Severe overcharging of users, potential loss of all trading volume

**Status**: ✅ Identified, PoC created, fix recommended

---

### H-2: Missing Slippage Protection (CRITICAL)

**Issue**: `swapExactOutput` lacks a `maxInputAmount` parameter, allowing users to be exploited by MEV attacks or market manipulation.

**Scenario**:

1. User wants 1 WETH when price is 1000 USDC
2. MEV bot front-runs and doubles the price to 2000 USDC
3. User pays 2000 USDC instead of 1000 USDC

**Status**: ✅ Identified, PoC created, fix recommended

---

### H-3: Token Mismatch in sellPoolTokens (CRITICAL)

**Issue**: Function calls `swapExactOutput` instead of `swapExactInput`, causing incorrect swap calculations.

**Impact**: Users receive wrong amounts, breaking core functionality

**Status**: ✅ Identified, PoC created, fix recommended

---

### H-5: Invariant-Breaking Reward Mechanism (CRITICAL)

**Issue**: Every 10th swap sends 1 extra token without accounting for the constant product invariant (`x * y = k`), allowing protocol drainage.

**Impact**: Protocol funds can be systematically drained by performing swaps

**Status**: ✅ Identified, PoC created, fix recommended

---

### M-1: Missing Deadline Check (MEDIUM)

**Issue**: The `deposit` function accepts a `deadline` parameter but never validates it, allowing transactions to execute at unfavorable times.

**Impact**: Liquidity providers may experience unfavorable execution conditions

**Status**: ✅ Identified, fix recommended

## 📚 Resources

### Protocol Documentation

- [TSwap README](./README.md)
- [Onboarding Questions](./extensive-onboarding-questions.md)
- [Protocol Details](./t-swap-onboarded.md)

### Audit Reports

- [Full Audit Report](./audit-data/audit-report.md) - Comprehensive security findings
- [Aderyn Report](./audit-data/report.md) - Automated analysis results

### Educational Resources

- [Uniswap V1 Explained](https://www.youtube.com/watch?v=DLu35sIqVTM) - Understanding AMM mechanics
- [Automated Market Makers](https://chain.link/education-hub/what-is-an-automated-market-maker-amm) - AMM fundamentals
- [Uniswap V1 Source](https://github.com/Uniswap/v1-contracts) - Original implementation reference

### Security Resources

- [Foundry Book](https://book.getfoundry.sh/) - Foundry documentation
- [Slither Documentation](https://github.com/crytic/slither) - Static analysis tool
- [CodeHawks Severity Matrix](https://docs.codehawks.com/hawks-auditors/how-to-evaluate-a-finding-severity) - Vulnerability classification

### Foundry Tools

- [forge](https://book.getfoundry.sh/forge/) - Build, test, and deploy
- [cast](https://book.getfoundry.sh/cast/) - Interact with contracts
- [anvil](https://book.getfoundry.sh/anvil/) - Local Ethereum node
- [chisel](https://book.getfoundry.sh/chisel/) - Solidity REPL

## 🎯 Scope & Roles

### Contract Scope

| Contract          | nSLOC | Purpose                                    |
| ----------------- | ----- | ------------------------------------------ |
| `PoolFactory.sol` | 46    | Creates and manages TSwapPool instances    |
| `TSwapPool.sol`   | 315   | Implements AMM logic, swaps, and liquidity |

### Protocol Roles

- **Liquidity Providers**: Deposit token pairs, earn 0.3% fees, receive LP tokens
- **Traders/Users**: Swap tokens, pay 0.3% fees
- **Pool Creators**: Call `PoolFactory::createPool` to deploy new pools

**Note**: Protocol is fully decentralized with no admin privileges

## 📝 Known Issues

Prior to audit, no known issues were disclosed by the protocol team. All findings in this report were discovered during the audit process.

## 🤝 Contributing

This is an audit repository. For issues with the protocol:

1. Review the [audit report](./audit-data/audit-report.md)
2. Check if the issue is already documented
3. Consider the severity and impact

## ⚠️ Disclaimer

This audit report identifies vulnerabilities found during the review period. It does not guarantee the absence of all bugs or security issues. The protocol should undergo additional audits before mainnet deployment.

**This audit was conducted for educational purposes as part of security research and training.**

## 📄 License

This project is licensed under GNU General Public License v3.0

---

**Audit Date**: March 2026  
**Auditor**: Security Research Team  
**Protocol**: TSwap v1.0  
**Status**: ⚠️ Multiple critical issues identified - DO NOT deploy to mainnet

For questions or clarifications, please review the [full audit report](./audit-data/audit-report.md).
