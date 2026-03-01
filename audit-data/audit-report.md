---
title: Protocol Audit Report
author: Cyfrin.io
date: March 7, 2023
header-includes:
  - \usepackage{titling}
  - \usepackage{graphicx}
---

\begin{titlepage}
\centering
\begin{figure}[h]
\centering
\includegraphics[width=0.5\textwidth]{logo.pdf}
\end{figure}
\vspace\*{2cm}
{\Huge\bfseries Protocol Audit Report\par}
\vspace{1cm}
{\Large Version 1.0\par}
\vspace{2cm}
{\Large\itshape Cyfrin.io\par}
\vfill
{\large \today\par}
\end{titlepage}

\maketitle

<!-- Your report starts here! -->

Prepared by: [Cyfrin](https://cyfrin.io)
Lead Auditors:

- xxxxxxx

# Table of Contents

- [Table of Contents](#table-of-contents)
- [Protocol Summary](#protocol-summary)
- [Disclaimer](#disclaimer)
- [Risk Classification](#risk-classification)
- [Audit Details](#audit-details)
  - [Scope](#scope)
  - [Roles](#roles)
- [Executive Summary](#executive-summary)
  - [Issues found](#issues-found)
- [Findings](#findings)
- [High](#high)
- [Medium](#medium)
- [Low](#low)
- [Informational](#informational)
- [Gas](#gas)

# Protocol Summary

TSwap is a decentralized token exchange (DEX) protocol that enables permissionless asset swapping between users at fair prices. The protocol functions as an Automated Market Maker (AMM), similar to Uniswap v1, using liquidity pools instead of traditional order books.

The protocol consists of two main components:

- **PoolFactory**: Creates new token pools and ensures consistent logic across all pools
- **TSwapPool**: Individual exchange contracts for token pairs (any ERC20 token paired with WETH)

Key features:

- Liquidity providers deposit token pairs and receive LP tokens representing their pool share
- Users can swap tokens using `swapExactInput` or `swapExactOutput` functions
- 0.3% swap fee accumulates for liquidity providers
- Maintains constant product invariant (x \* y = k) for pricing

# Disclaimer

The YOUR_NAME_HERE team makes all effort to find as many vulnerabilities in the code in the given time period, but holds no responsibilities for the findings provided in this document. A security audit by the team is not an endorsement of the underlying business or product. The audit was time-boxed and the review of the code was solely on the security aspects of the Solidity implementation of the contracts.

# Risk Classification

|            |        | Impact |        |     |
| ---------- | ------ | ------ | ------ | --- |
|            |        | High   | Medium | Low |
|            | High   | H      | H/M    | M   |
| Likelihood | Medium | H/M    | M      | M/L |
|            | Low    | M      | M/L    | L   |

We use the [CodeHawks](https://docs.codehawks.com/hawks-auditors/how-to-evaluate-a-finding-severity) severity matrix to determine severity. See the documentation for more details.

# Audit Details

**The findings described in this document correspond to the following commit hash:**

```
f426f57731208727addc20adb72cb7f5bf29dc03
```

## Scope

```
src/
├── PoolFactory.sol
└── TSwapPool.sol
```

**Solc Version:** 0.8.20

**Chain(s) to deploy to:** Ethereum

**Tokens:**

- Any ERC20 token
- WETH (Wrapped Ether)

### Stats

- nSLOC: 361
- Complexity Score: 174

## Roles

- **Liquidity Providers**: Users who deposit token pairs (ERC20 + WETH) into pools to enable trading. They receive LP tokens representing their share of the pool and earn fees from swaps.
- **Users/Traders**: Anyone who swaps tokens using the pool's `swapExactInput` or `swapExactOutput` functions. They pay a 0.3% fee on each swap.
- **Pool Creator**: Anyone can call `PoolFactory::createPool` to deploy a new TSwapPool for a token/WETH pair.

Note: The protocol has no admin roles or privileged access - it is fully permissionless and decentralized.

# Executive Summary

## Issues found

A comprehensive security review was conducted on the TSwap protocol, which implements an AMM-style DEX similar to Uniswap v1. The audit focused on the core swap functionality, liquidity provision mechanisms, and the constant product invariant that maintains pool pricing.

The review identified critical issues with fee calculations and slippage protection that could lead to loss of user funds. Additionally, several best practice violations and code quality issues were discovered.

| Category  | No. of Issues |
| --------- | ------------- |
| High      | 5             |
| Medium    | 2             |
| Low       | 2             |
| Info      | 6             |
| **Total** | **15**        |

# Findings

## High

### [H-1] Incorrect fee calculation in `TSwapPool::getInputAmountBasedOnOutput` causes protocol to take to many tokens from users, resulting in lost fees.

**Description:** The `getInputAmountBasedOnOutput` function is intended to calculate the amount of tokens the user should deposit given amount of output tokens. However, the function currently miscalculates the resulting amount. When calculating the fee, it scales the amount by 10_000 instead of 1_000

**Impact:** Protocol takes more fees that expected from users.

**Recomended Mitigation:**

```diff
    function getInputAmountBasedOnOutput(
        uint256 outputAmount,
        uint256 inputReserves,
        uint256 outputReserves
    )
        public
        pure
        revertIfZero(outputAmount)
        revertIfZero(outputReserves)
        returns (uint256 inputAmount)
    {
        return
-           ((inputReserves * outputAmount) * 10000) /
            ((inputReserves * outputAmount) * 1000) /
            ((outputReserves - outputAmount) * 997);
    }
```

## [H-2] Lack of slippage protection in `TSwapPool:swapExactOuput` causes users potentially to swap way more tokens that initially intended. This function is similar in what is done in `TSwapPool:swapExactInput`, where the function specifies

`minOutputAmount`, the `swapOutput` function should specify `maxOuputAmount`.

**Impact:** If market conditions change before the transaction processes, the user could get a much worse swap.

**Proof of Concept:**

1. The price of WETH is 1000 USDC
2. User call `swapExactInput` looking for 1 WETH
   1. inputToken USDC
   2. outputToken WETH
   3. outputAmount 1 WETH
   4. deadline = whatever
3. The function does not offer a maxInputAmount parameter
4. Market conditions change due to MEV attack price doubles to 2000 USDC per 1 WETH
5. The payes 2000 USDC for 1 WETH instead of 1000 USDC i.e. 2x times more than initially expected.
   Write proof of code.

**Recommended Mitigation:** We should include a `maxInputAmount` to be able for the user to specify the maximum amount they are willing to spend.

```diff
    function swapExactOutput(
        IERC20 inputToken,
+       uint256 maxInputAmount,
        IERC20 outputToken,
        uint256 outputAmount,
        uint64 deadline
    )
    ...
```

```diff
        inputAmount = getInputAmountBasedOnOutput(
            outputAmount,
            inputReserves,
            outputReserves
        );

+       if (inputAmount > maxInputAmount) {
+            revert();
+       }
        _swap(inputToken, inputAmount, outputToken, outputAmount);
```

## [H-3] `TSwapPool::sellPoolTokens` mismatches input and output tokens causing users to receive the incorrect amount of tokens.

**Description:** The `sellPoolToken` function is inteded to allow users to easily sell pool token and receive WETH in exchange. User indicate how many pool tokens they are willing to sell with the `poolTokenAmount` parameter. However, the function currently misscalculates the swapped amount. This is because the `swapExactOutput` function is called instead of the `swapExactInput` function that should be called. Because users specify the exact amout of input tokens.

**Impact:** Users will swap the wrong amount of tokens which is a severe disruption of protocol fuctionality.

<write PoC here>
<detail>
<summary>Proof of Code</summary>

```solidity
    function testInputOutputAmount() public {
        vm.startPrank(liquidityProvider);
        weth.approve(address(pool), 100e18);
        poolToken.approve(address(pool), 100e18);
        pool.deposit(100e18, 100e18, 100e18, uint64(block.timestamp));
        vm.stopPrank();

        uint256 outputAmount = 1e18;
        uint256 expectedInputAmount = (poolToken.balanceOf(address(pool)) *
            outputAmount *
            1000) / ((weth.balanceOf(address(pool)) - outputAmount) * 997);

        console2.log("Pool Token ", poolToken.balanceOf(address(pool)));
        console2.log("Weth Token ", weth.balanceOf(address(pool)));
        uint256 actualInputAmount = pool.getInputAmountBasedOnOutput(
            outputAmount,
            poolToken.balanceOf(address(pool)),
            weth.balanceOf(address(pool))
        );

        console2.log(
            "I want to get 1 WETH, how many pool tokens do I need to input expected? ",
            expectedInputAmount
        );
        console2.log(
            "I want to get 1 WETH, how many pool tokens do I need to input actual? ",
            actualInputAmount
        );

        assert(expectedInputAmount == actualInputAmount);
    }
```

</details>

**Proof of Concept:**

**Recommended Mitigation:** Consider the function to call `swapExactInput` instead of `swapExactOutput`. Not that this will also require changing the `sellPoolTokens` to receive an additional parameter called `minWethToReceive` required by the `swapExactInput` function.

```diff
    function sellPoolTokens(
        uint256 poolTokenAmount
+       uint256 minWethToReceive
    )
        external
        returns (
            uint256 wethAmount
        )
    {
        return
-            swapExactOutput(
+            swapExactInput(
                i_poolToken,
                i_wethToken,
                poolTokenAmount,
+               minWethToReceive,
                uint64(block.timestamp)
            );
    }
```

Additionaly it might be wise to add a deadline to the function.

1. The price of WETH is 1000 USDC
2. User calls `swapExactInput` looking for 1 WETH
   1. inputToken USDC
   2. outputToken WETH
   3. outputAmount 1 WETH
   4. deadline = whatever
3. The function does not offer a maxInputAmount parameter
4. Market conditions change due to MEV attack price doubles to 2000 USDC per 1 WETH
5. The payes 2000 USDC for 1 WETH instead of 1000 USDC i.e. 2x times more than initially expected.
   Write proof of code.

**Recommended Mitigation:** We should include a `maxInputAmount` to be able for the user to specify the maximum amount they are willing to spend.

```diff
    function swapExactOutput(
        IERC20 inputToken,
+       uint256 maxInputAmount,
        IERC20 outputToken,
        uint256 outputAmount,
        uint64 deadline
    )
    ...
```

```diff
        inputAmount = getInputAmountBasedOnOutput(
            outputAmount,
            inputReserves,
            outputReserves
        );

+       if (inputAmount > maxInputAmount) {
+            revert();
+       }
        _swap(inputToken, inputAmount, outputToken, outputAmount);
```

### [H-5] In `TSwapPool::_swap` the extra tokens given to users after every `swapCount` breaks the protocol invariant of x \* y = k.

**Description:** The protocol follows a strict invariant of x \* y = k,

- `x`: balance of PoolToken
- `y`: balance of WETH
- `k`: constant procut of the two balances.

This means, that whenever the balances change in the protocol, the ration between two amounts should remain the constant, hence the `k`. However, this rule is broken every 10 swaps due to the extra incentive in the swap function, meaning that overtime the protocol funds will be drained.

The following block of conde is responsible for the issue:

```solidity
        swap_count++;
        if (swap_count >= SWAP_COUNT_MAX) {
            swap_count = 0;
            outputToken.safeTransfer(msg.sender, 1_000_000_000_000_000_000);
        }
```

**Impact:** A user can maliciously drain the funds of the procotol by doing a lot of swaps and collecting the extra funds provided by the protocol.

**Proof of Concept:** User performs 10 swaps poolToken for weth and on the 10th swap the x\*y = k invariant is broken due to the extra funds provided by the protocol

<details>
<summary>Proof of Code</summary>

Place the following into `TSwapPool.t.sol`

```solidity

    function testDepositSwapTenTimesBreakInvariant() public {
        vm.startPrank(liquidityProvider);
        weth.approve(address(pool), 100e18);
        poolToken.approve(address(pool), 100e18);
        pool.deposit(100e18, 100e18, 100e18, uint64(block.timestamp));
        vm.stopPrank();

        vm.startPrank(user);
        poolToken.approve(address(pool), type(uint256).max);
        // After we swap, there will be ~110 tokenA, and ~91 WETH
        // 100 * 100 = 10,000
        // 110 * ~91 = 10,000
        uint256 iterations = 10;
        uint256 outputWeth = 1e17;

        int256 expectedDeltaY = -1 * int256(iterations) * int256(outputWeth);
        uint256 startingY = weth.balanceOf(address(pool));

        for (uint8 i = 0; i < iterations; i++) {
            pool.swapExactOutput(
                poolToken,
                weth,
                outputWeth,
                uint64(block.timestamp)
            );
        }

        uint256 endingY = weth.balanceOf(address(pool));
        int256 actualDeltaY = int256(endingY) - int256(startingY);

        console2.log("startingY: ", startingY);
        console2.log("endingY: ", endingY);
        console2.log("expectedDeltaY: ", expectedDeltaY);
        console2.log("actualDeltaY: ", actualDeltaY);
        assert(expectedDeltaY == actualDeltaY);
    }
```

</details>

**Recommended Mitigation:** Remove this extra incentive mechanism. If you want to keep this in, you should account for the change in x \* y = k, or you should set aside reward tokens as the case with fees.

```diff
-        swap_count++;
-        if (swap_count >= SWAP_COUNT_MAX) {
-            swap_count = 0;
-            outputToken.safeTransfer(msg.sender, 1_000_000_000_000_000_000);
```

## Medium

### [M-1] `TSwappPool::deposit` is missing a deadline check causing transactions to be able to complete after the desired deadline has passed

**Description:** The `deposit` function accept a `deadline` parameter which according to the documentation is the deadline for the transaction to be completed by. However, this parameter is never used. As a consequence, operations that add liquidity to the pool might be executed at unexpected time, in market condition where the deposit rate is unfavourable.

**Impact:** Transaction could be sent when market conditions are unfavorable to deposit even when adding a `deadline` parameter.

**Proof of concept:** The `deadline` parameter is unused.

**Recommended Mitigation:** Making the following changes to the `deposit` function

```diff
    function deposit(
        uint256 wethToDeposit,
        uint256 minimumLiquidityTokensToMint,
        uint256 maximumPoolTokensToDeposit,
        uint64 deadline
    )
        external
+       revertIfDeadlinePassed(deadline)
        revertIfZero(wethToDeposit)
        returns (uint256 liquidityTokensToMint)
```

## [M-2] Rebase, fee-on-transfer, and ERC777 tokens break protocol invariant

## Lows

### [L-1] `TSwapPool::LiquidityAdded` has parameters set in the wrong order emitting wrong information. Swat the places of `poolTokenDeposit` and `wethDeposit`

**Desription:** When the liquidity added event `LiquidityAdded` is emitted n the `_addLiquidityMintAndTransfer` function

**Impact:** Event emission is incorrect leading to off chain functions potentially malfunctioning

**Recommended Mitigation** Swap the places of the last to parameters of `LiquidityAdded`

```diff
- emit LiquidityAdded(msg.sender, poolTokensToDeposit, wethToDeposit);
+ emit LiquidityAdded(msg.sender, wethToDeposit, poolTokensToDeposit);
```

### [L-2] Default value returned by `TSwapPool::swapExactInput` results in incorrect return value given.

**Description:** The `swapExactInput` function is expected to return the actual amount of tokens bought by the caller. However, while t declares the named return value `output` it is never assigned a value, nor uses an eplicit return statement.

**Impact:** The return value will always be 0.

**Recommended Mitigation**

```diff
-        uint256 outputAmount = getOutputAmountBasedOnInput(
+        uint256 output = getOutputAmountBasedOnInput(
            inputAmount,
            inputReserves,
            outputReserves
        );

-        if (outputAmount < minOutputAmount) {
+        if (output < minOutputAmount) {
-            revert TSwapPool__OutputTooLow(outputAmount, minOutputAmount);
+            revert TSwapPool__OutputTooLow(output, minOutputAmount);
        }

-        _swap(inputToken, inputAmount, outputToken, outputAmount);
+        _swap(inputToken, inputAmount, outputToken, amount);
```

## Inforamtionals

### [I-1] `PoolFactory::PoolFactory_PoolDoesNotExist` is not used and should be removed

```diff
-  error PoolFactory__PoolDoesNotExist(address tokenAddress);
```

## [I-2] Lacking zero address check

```diff
    constructor(address wethToken) {
+       if (wethToken == address(0))
+       {
+           revert();
+       }
        i_wethToken = wethToken;
    }
```

### [I-3] `PoolFactory::createPool` should use `.symbol()` instead of `.name()`

```diff
        string memory liquidityTokenSymbol = string.concat(
            "ts",
-            IERC20(tokenAddress).name()
+            IERC20(tokenAddress).symbol()
        );
```

### [I-4] Event is missing `indexed` fields

```diff
- event PoolCreated(address tokenAddress, address poolAddress);
+ event PoolCreated(address indexed tokenAddress, address indexed poolAddress);
```

### [I-5] `TSwapPool::deposit` unused declared local parameter called `poolTokenReserve`

```diff
-  uint256 poolTokenReserves = i_poolToken.balanceOf(address(this));
```

### [I-6] `TSwapPool::deposit` updating state variable `liquidityTokensToMint` after external call `

```diff
+            liquidityTokensToMint = wethToDeposit;
            _addLiquidityMintAndTransfer(
                wethToDeposit,
                maximumPoolTokensToDeposit,
                wethToDeposit
            );
-           liquidityTokensToMint = wethToDeposit;
```

# High

# Medium

# Low

# Informational

# Gas
