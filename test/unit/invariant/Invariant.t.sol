// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test, StdInvariant, console2} from "forge-std/Test.sol";
import {PoolFactory} from "src/PoolFactory.sol";
import {Handler} from "./Handler.t.sol";
import {ERC20Mock} from "test/mocks/ERC20Mock.sol";
import {PoolFactory} from "src/PoolFactory.sol";
import {TSwapPool} from "src/TSwapPool.sol";

contract Invariant is StdInvariant, Test {
    ERC20Mock public poolToken;
    ERC20Mock public mockWeth;

    PoolFactory public poolFactory;
    TSwapPool public pool; // poolToken / wethPool

    Handler public handler;

    int256 constant STARTING_X = 100 ether; // Starting poolToken amount
    int256 constant STARTING_Y = 50 ether; // Starting WETH amount

    function setUp() public {
        poolToken = new ERC20Mock();
        mockWeth = new ERC20Mock();
        poolFactory = new PoolFactory(address(mockWeth));
        pool = TSwapPool(poolFactory.createPool(address(poolToken)));

        // Create initial x and y balances to jump start the pool
        poolToken.mint(address(this), uint256(STARTING_X));
        mockWeth.mint(address(this), uint256(STARTING_Y));

        poolToken.approve(address(pool), type(uint256).max);
        mockWeth.approve(address(pool), type(uint256).max);

        //Deposit into the pool to get the starting x and y balances in the pool]
        pool.deposit(
            uint256(STARTING_Y),
            uint256(STARTING_Y),
            uint256(STARTING_X),
            uint64(block.timestamp)
        );

        handler = new Handler(pool);

        bytes4[] memory selectors = new bytes4[](2);

        selectors[0] = Handler.swapPoolTokenForWethBasedOnOuputWeth.selector;
        selectors[1] = Handler.deposit.selector;

        targetSelector(
            FuzzSelector({addr: address(handler), selectors: selectors})
        );
        targetContract(address(handler));
    }

    function invariant_ConstantProductFormulaStaysTheSameX() public view {
        assert(handler.expectedDeltaX() == handler.actualDeltaX());
    }

    function invariant_ConstantProductFormulaStaysTheSameY() public view {
        assert(handler.expectedDeltaY() == handler.actualDeltaY());
    }
}
