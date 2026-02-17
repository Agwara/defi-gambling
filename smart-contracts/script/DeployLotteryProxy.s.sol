// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {LotteryRoundEndProxy} from "../src/LotteryRoundEndProxy.sol";

contract DeployLotteryProxy is Script {
    // ============================================================
    //                    CONFIGURATION
    // ============================================================

    // Your existing lottery contract address
    address constant LOTTERY_ADDRESS =
        0xCcEC0cA14CDa3e9c28625ec087Cfd16344391AE8;

    // Sepolia forwarder addresses
    address constant MOCK_FORWARDER =
        0x15fC6ae953E024d975e77382eEeC56A9101f9F88;
    address constant KEYSTONE_FORWARDER =
        0xF8344CFd5c43616a4366C34E3EEE75af79a74482;

    // ============================================================
    //                    MAIN FUNCTIONS
    // ============================================================

    function run() external {
        // Read from environment or use default
        bool isProduction = vm.envOr("PRODUCTION", false);
        address forwarder = isProduction ? KEYSTONE_FORWARDER : MOCK_FORWARDER;

        console.log("==================================================");
        console.log("Deploying LotteryRoundEndProxy");
        console.log("==================================================");
        console.log(
            "Network:",
            block.chainid == 11155111 ? "Sepolia" : "Unknown"
        );
        console.log(
            "Mode:",
            isProduction ? "PRODUCTION" : "SIMULATION/TESTING"
        );
        console.log("Lottery Contract:", LOTTERY_ADDRESS);
        console.log("Forwarder:", forwarder);
        console.log("");

        // Get deployer from private key
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("Deployer:", deployer);
        console.log("Deployer Balance:", deployer.balance);
        console.log("");

        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);

        // Deploy the proxy
        LotteryRoundEndProxy proxy = new LotteryRoundEndProxy(
            forwarder,
            LOTTERY_ADDRESS
        );

        vm.stopBroadcast();

        // ============================================================
        //                    VERIFICATION
        // ============================================================

        console.log("==================================================");
        console.log("Deployment Complete!");
        console.log("==================================================");
        console.log("Proxy Address:", address(proxy));
        console.log("");

        // Verify configuration
        console.log("Configuration Verified:");
        console.log("  Lottery:", proxy.getLotteryContract());
        console.log("  Forwarder:", proxy.getForwarderAddress());
        console.log("  Owner:", proxy.owner());
        console.log("");

        // ============================================================
        //                    NEXT STEPS
        // ============================================================

        console.log("==================================================");
        console.log("Next Steps");
        console.log("==================================================");
        console.log("");

        if (!isProduction) {
            console.log("TESTING/SIMULATION MODE");
            console.log("1. Update workflow config:");
            console.log('   "receiverAddress": "%s"', address(proxy));
            console.log("");
            console.log("2. Test with simulation:");
            console.log(
                "   cre workflow simulate end-round --target staging-settings --broadcast"
            );
            console.log("");
            console.log("3. When ready for production, redeploy with:");
            console.log(
                "   PRODUCTION=true forge script script/DeployLotteryProxy.s.sol:DeployLotteryProxy --rpc-url sepolia --broadcast --verify"
            );
        } else {
            console.log("PRODUCTION MODE");
            console.log("1. Update production workflow config:");
            console.log('   "receiverAddress": "%s"', address(proxy));
            console.log("");
            console.log("2. Add workflow ID validation (RECOMMENDED):");
            console.log(
                "   cast send %s 'setExpectedWorkflowId(bytes32)' <WORKFLOW_ID> --private-key $PRIVATE_KEY --rpc-url sepolia",
                address(proxy)
            );
            console.log("");
            console.log("3. Deploy workflow:");
            console.log(
                "   cre workflow deploy end-round --target production-settings"
            );
        }

        console.log("");
        console.log("==================================================");
        console.log("Useful Commands");
        console.log("==================================================");
        console.log("");
        console.log("View proxy config:");
        console.log(
            "  cast call %s 'getLotteryContract()(address)' --rpc-url sepolia",
            address(proxy)
        );
        console.log(
            "  cast call %s 'getForwarderAddress()(address)' --rpc-url sepolia",
            address(proxy)
        );
        console.log("");
        console.log("Update forwarder (if needed):");
        console.log(
            "  cast send %s 'setForwarderAddress(address)' <NEW_FORWARDER> --private-key $PRIVATE_KEY --rpc-url sepolia",
            address(proxy)
        );
        console.log("");
        console.log("Set workflow ID:");
        console.log(
            "  cast send %s 'setExpectedWorkflowId(bytes32)' <WORKFLOW_ID> --private-key $PRIVATE_KEY --rpc-url sepolia",
            address(proxy)
        );
        console.log("");
    }

    // ============================================================
    //                    HELPER FUNCTIONS
    // ============================================================

    function deployForSimulation() external {
        console.log("Deploying for SIMULATION/TESTING...");

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        LotteryRoundEndProxy proxy = new LotteryRoundEndProxy(
            MOCK_FORWARDER,
            LOTTERY_ADDRESS
        );

        vm.stopBroadcast();

        console.log("Simulation Proxy deployed at:", address(proxy));
    }

    function deployForProduction() external {
        console.log("Deploying for PRODUCTION...");

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        LotteryRoundEndProxy proxy = new LotteryRoundEndProxy(
            KEYSTONE_FORWARDER,
            LOTTERY_ADDRESS
        );

        vm.stopBroadcast();

        console.log("Production Proxy deployed at:", address(proxy));
    }
}
