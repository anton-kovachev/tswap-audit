// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {TSwapPool} from "src/TSwapPool.sol";
import {ERC20Mock} from "test/mocks/ERC20Mock.sol";

contract Handler is Test {
    TSwapPool public tswapPool;
    ERC20Mock public mockWeth;
    ERC20Mock public poolToken;

    address liquidityProvider = makeAddr("lp");
    address swapper = makeAddr("swapper");

    int256 public startingY;
    int256 public startingX;

    int256 public expectedDeltaY;
    int256 public expectedDeltaX;

    int256 public actualDeltaY;
    int256 public actualDeltaX;

    constructor(TSwapPool _tswapPool) {
        tswapPool = _tswapPool;
        mockWeth = ERC20Mock(tswapPool.getWeth());
        poolToken = ERC20Mock(tswapPool.getPoolToken());
    }

    function swapPoolTokenForWethBasedOnOuputWeth(uint256 outputWeth) public {
        outputWeth = bound(
            outputWeth,
            tswapPool.getMinimumWethDepositAmount(),
            type(uint64).max
        );
        if (outputWeth >= mockWeth.balanceOf(address(tswapPool))) {
            return;
        }

        uint256 poolTokenAmount = tswapPool.getInputAmountBasedOnOutput(
            outputWeth,
            poolToken.balanceOf(address(tswapPool)),
            mockWeth.balanceOf(address(tswapPool))
        );

        if (poolTokenAmount > type(uint64).max) {
            return;
        }

        startingY = int256(mockWeth.balanceOf(address(tswapPool)));
        startingX = int256(poolToken.balanceOf(address(tswapPool)));

        expectedDeltaY = -1 * int256(outputWeth);
        expectedDeltaX = int256(poolTokenAmount);

        if (poolTokenAmount > poolToken.balanceOf(swapper)) {
            poolToken.mint(
                swapper,
                poolTokenAmount - poolToken.balanceOf(swapper) + 1
            );
        }

        vm.startPrank(swapper);
        poolToken.approve(address(tswapPool), type(uint256).max);
        uint256 expectedInput = tswapPool.swapExactOutput(
            poolToken,
            mockWeth,
            outputWeth,
            uint64(block.timestamp + 1 days)
        );
        vm.stopPrank();

        uint256 endingY = mockWeth.balanceOf(address(tswapPool));
        uint256 endingX = poolToken.balanceOf(address(tswapPool));
        actualDeltaY = int256(endingY) - int256(startingY);
        actualDeltaX = int256(endingX) - int256(startingX);

        console2.log("expectedDeltaY: ", expectedDeltaY);
        console2.log("expectedDeltaX: ", expectedDeltaX);
        console2.log("startingY: ", startingY);
        console2.log("startingX: ", startingX);
        console2.log("endingY: ", mockWeth.balanceOf(address(tswapPool)));
        console2.log("endingX: ", poolToken.balanceOf(address(tswapPool)));
    }

    // deposit, swapExactOuput
    function deposit(uint256 wethAmount) public {
        //deposit 18446744073709551615 of eth
        uint256 minWethToDeposit = tswapPool.getMinimumWethDepositAmount();
        wethAmount = bound(wethAmount, minWethToDeposit, type(uint64).max);

        startingY = int256(mockWeth.balanceOf(address(tswapPool)));
        startingX = int256(poolToken.balanceOf(address(tswapPool)));

        expectedDeltaY = int256(wethAmount);
        expectedDeltaX = int256(
            tswapPool.getPoolTokensToDepositBasedOnWeth(wethAmount)
        );

        vm.startPrank(liquidityProvider);
        mockWeth.mint(liquidityProvider, wethAmount);
        poolToken.mint(liquidityProvider, uint256(expectedDeltaX));

        mockWeth.approve(address(tswapPool), type(uint256).max);
        poolToken.approve(address(tswapPool), type(uint256).max);

        tswapPool.deposit(
            wethAmount,
            0,
            uint256(expectedDeltaX),
            uint64(block.timestamp + 1 days)
        );
        vm.stopPrank();

        uint256 endingY = mockWeth.balanceOf(address(tswapPool));
        uint256 endingX = poolToken.balanceOf(address(tswapPool));
        console2.log("expectedDeltaY: ", expectedDeltaY);
        console2.log("expectedDeltaX: ", expectedDeltaX);
        console2.log("startingY: ", startingY);
        console2.log("startingX: ", startingX);
        console2.log("endingY: ", mockWeth.balanceOf(address(tswapPool)));
        console2.log("endingX: ", poolToken.balanceOf(address(tswapPool)));

        actualDeltaY = int256(endingY) - int256(startingY);
        actualDeltaX = int256(endingX) - int256(startingX);
        console2.log("actualDeltaY: ", actualDeltaY);
        console2.log("actualDeltaX: ", actualDeltaX);
    }
}
