// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ReceiverTemplate} from "./chainlink/ReceiverTemplate.sol";

/**
 * @title LotteryRoundEndProxy
 * @notice Receives workflow reports and calls endRound() on the lottery contract
 * @dev This proxy works with the existing lottery contract without any modifications
 */
contract LotteryRoundEndProxy is ReceiverTemplate {
    // ============================================================
    //                      STATE VARIABLES
    // ============================================================

    address public immutable lotteryContract;

    // ============================================================
    //                         EVENTS
    // ============================================================

    event RoundEndTriggered(uint256 timestamp, address indexed caller);
    event RoundEndFailed(string reason);

    // ============================================================
    //                         ERRORS
    // ============================================================

    error InvalidLotteryAddress();
    error InvalidTimestamp();
    error EndRoundFailed(string reason);

    // ============================================================
    //                       CONSTRUCTOR
    // ============================================================

    /**
     * @param _forwarderAddress The Chainlink forwarder address (MockForwarder or KeystoneForwarder)
     * @param _lotteryContract The address of your existing LotteryGameCore contract
     */
    constructor(
        address _forwarderAddress,
        address _lotteryContract
    ) ReceiverTemplate(_forwarderAddress) {
        if (_lotteryContract == address(0)) revert InvalidLotteryAddress();
        lotteryContract = _lotteryContract;
    }

    // ============================================================
    //                    CORE FUNCTIONALITY
    // ============================================================

    /**
     * @notice Processes the report from Chainlink workflow
     * @param report The encoded timestamp from the workflow
     * @dev This function is called by the Chainlink forwarder after validation
     */
    function _processReport(bytes calldata report) internal override {
        // Decode the timestamp from the workflow
        uint256 timestamp = abi.decode(report, (uint256));

        if (timestamp == 0) revert InvalidTimestamp();

        // Call endRound() on the lottery contract
        // Using low-level call to handle potential reverts gracefully
        (bool success, bytes memory returnData) = lotteryContract.call(
            abi.encodeWithSignature("endRound()")
        );

        if (success) {
            emit RoundEndTriggered(timestamp, address(this));
        } else {
            // Decode revert reason if available
            string memory reason = _getRevertMsg(returnData);
            emit RoundEndFailed(reason);
            revert EndRoundFailed(reason);
        }
    }

    // ============================================================
    //                    HELPER FUNCTIONS
    // ============================================================

    /**
     * @notice Extracts revert reason from failed call
     * @param _returnData The return data from the failed call
     * @return The revert reason as a string
     */
    function _getRevertMsg(
        bytes memory _returnData
    ) internal pure returns (string memory) {
        // If the _returnData length is less than 68, then the transaction failed silently
        if (_returnData.length < 68) return "Transaction reverted silently";

        assembly {
            // Slice the sighash (first 4 bytes)
            _returnData := add(_returnData, 0x04)
        }
        return abi.decode(_returnData, (string)); // All that remains is the revert string
    }

    // ============================================================
    //                      VIEW FUNCTIONS
    // ============================================================

    /**
     * @notice Get the lottery contract address
     * @return The address of the lottery contract
     */
    function getLotteryContract() external view returns (address) {
        return lotteryContract;
    }
}
