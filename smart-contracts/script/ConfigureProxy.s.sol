// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {LotteryRoundEndProxy} from "../src/LotteryRoundEndProxy.sol";

contract ConfigureProxy is Script {
    function setWorkflowId(address proxyAddress, bytes32 workflowId) external {
        console.log("Setting workflow ID on proxy...");
        console.log("Proxy:", proxyAddress);
        console.log("Workflow ID:", vm.toString(workflowId));

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        LotteryRoundEndProxy proxy = LotteryRoundEndProxy(proxyAddress);
        proxy.setExpectedWorkflowId(workflowId);

        vm.stopBroadcast();

        console.log("Workflow ID set successfully!");

        // Verify
        bytes32 setId = proxy.getExpectedWorkflowId();
        console.log("Verified workflow ID:", vm.toString(setId));
    }

    function updateForwarder(address proxyAddress, address newForwarder) external {
        console.log("Updating forwarder address...");
        console.log("Proxy:", proxyAddress);
        console.log("New Forwarder:", newForwarder);

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        LotteryRoundEndProxy proxy = LotteryRoundEndProxy(proxyAddress);
        proxy.setForwarderAddress(newForwarder);

        vm.stopBroadcast();

        console.log("Forwarder updated successfully!");

        // Verify
        address setForwarder = proxy.getForwarderAddress();
        console.log("Verified forwarder:", setForwarder);
    }

    function viewConfiguration(address proxyAddress) external view {
        LotteryRoundEndProxy proxy = LotteryRoundEndProxy(proxyAddress);

        console.log("==================================================");
        console.log("Proxy Configuration");
        console.log("==================================================");
        console.log("Proxy Address:", proxyAddress);
        console.log("Lottery Contract:", proxy.getLotteryContract());
        console.log("Forwarder:", proxy.getForwarderAddress());
        console.log("Owner:", proxy.owner());
        console.log("Workflow ID:", vm.toString(proxy.getExpectedWorkflowId()));
        console.log("==================================================");
    }
}
