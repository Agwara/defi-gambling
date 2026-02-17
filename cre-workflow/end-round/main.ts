import {
  CronCapability,
  EVMClient,
  handler,
  Runner,
  type Runtime,
  getNetwork,
  bytesToHex,
  hexToBase64,
} from "@chainlink/cre-sdk";
import { encodeAbiParameters, parseAbiParameters } from "viem";

type Config = {
  schedule: string;
  evmChainName: string;
  receiverAddress: string;
  gasLimit: string;
};

const initWorkflow = (config: Config) => {
  const cron = new CronCapability();
  return [handler(cron.trigger({ schedule: config.schedule }), onCronTrigger)];
};

const onCronTrigger = (runtime: Runtime<Config>): string => {
  const config = runtime.config;

  // Get network
  const network = getNetwork({
    chainFamily: "evm",
    chainSelectorName: config.evmChainName,
    isTestnet: true,
  });

  if (!network) {
    throw new Error(`Unknown chain: ${config.evmChainName}`);
  }

  const evmClient = new EVMClient(network.chainSelector.selector);

  runtime.log(`Triggering round end via proxy: ${config.receiverAddress}`);

  // Create report with current timestamp
  const currentTimestamp = BigInt(Math.floor(Date.now() / 1000));
  const reportData = encodeAbiParameters(
    parseAbiParameters("uint256 timestamp"),
    [currentTimestamp],
  );

  runtime.log(`Report timestamp: ${currentTimestamp}`);

  // Generate signed report
  const reportResponse = runtime
    .report({
      encodedPayload: hexToBase64(reportData),
      encoderName: "evm",
      signingAlgo: "ecdsa",
      hashingAlgo: "keccak256",
    })
    .result();

  runtime.log("Submitting report to proxy contract");

  // Submit report to proxy (which will call lottery.endRound())
  const writeReportResult = evmClient
    .writeReport(runtime, {
      receiver: config.receiverAddress,
      report: reportResponse,
      gasConfig: {
        gasLimit: config.gasLimit,
      },
    })
    .result();

  const txHash = bytesToHex(writeReportResult.txHash || new Uint8Array(32));

  runtime.log(`✅ Round end triggered. Tx hash: ${txHash}`);
  runtime.log(`View on Etherscan: https://sepolia.etherscan.io/tx/${txHash}`);

  return txHash;
};

export async function main() {
  const runner = await Runner.newRunner<Config>();
  await runner.run(initWorkflow);
}
