# DeFi Gambling Platform

A decentralized lottery gaming platform built on Ethereum with Chainlink integrations for verifiable randomness and automation.

## 🎯 Features

- **Decentralized Lottery System**: Fair and transparent lottery rounds with automated draws
- **Platform Token (PTK)**: Native ERC20 token with staking, burning, and bonus mechanisms
- **Staking Rewards**: Stake PTK tokens to earn eligibility for platform benefits
- **Verifiable Randomness**: Powered by Chainlink VRF v2.5 for provably fair lottery draws
- **Automated Round Management**: Chainlink CRE (Chainlink Runtime Environment) workflows for automated round endings
- **Bonus System**: One-time welcome bonuses for new users
- **Gift Distribution**: Rewards for consecutive participation

## 🏗️ Architecture

The platform consists of three main components:

### Smart Contracts
- **LotteryGameCore**: Core lottery logic with betting, rounds, and prize claiming
- **PlatformToken**: ERC20 token with staking and bonus mechanisms
- **LotteryGift**: Gift distribution system for loyal players
- **LotteryAdmin**: Administrative functions and governance
- **VRFConsumer**: Abstract contract for Chainlink VRF integration
- **LotteryRoundEndProxy**: Proxy contract for automated round endings via Chainlink CRE

### Frontend
- React-based user interface for interacting with the platform
- Wallet integration for seamless blockchain interactions
- Real-time lottery status and user statistics

### CRE Workflows
- Automated workflows for lottery round management
- Integration with Chainlink's decentralized oracle network

## 🔗 Chainlink Integrations

This project leverages Chainlink's decentralized oracle infrastructure for critical lottery operations:

### 1. Chainlink VRF v2.5 (Verifiable Random Function)

**Purpose**: Generate provably fair and verifiable random numbers for lottery draws.

**Integration Files**:
- [`smart-contracts/src/VRFConsumer.sol`](./smart-contracts/src/VRFConsumer.sol#L4-L103) - Abstract contract implementing Chainlink VRF v2.5
  - Lines 4-5: VRF imports from `@chainlink/contracts`
  - Lines 60-79: Request random words function
  - Lines 82-95: VRF callback function (`fulfillRandomWords`)

- [`smart-contracts/src/LotteryGameCore.sol`](./smart-contracts/src/LotteryGameCore.sol#L8) - Main lottery contract inheriting VRF functionality
  - Line 8: Inherits from `VRFConsumer`
  - Lines 135-136: Constructor with VRF coordinator setup
  - Lines 231-238: `_endRound()` requests random words from VRF
  - Lines 240-253: `_handleRandomWords()` processes VRF callback
  - Lines 379-408: `_generateWinningNumbers()` uses VRF randomness to generate lottery numbers

**How It Works**:
1. When a lottery round ends, the contract requests random words from Chainlink VRF
2. Chainlink VRF generates cryptographically secure random numbers off-chain
3. The random numbers are verified on-chain and delivered via callback
4. These numbers are used to generate the winning lottery numbers (1-49)

### 2. Chainlink CRE (Chainlink Runtime Environment)

**Purpose**: Automate lottery round endings without manual intervention.

**Integration Files**:
- [`smart-contracts/src/chainlink/ReceiverTemplate.sol`](./smart-contracts/src/chainlink/ReceiverTemplate.sol#L1-L200) - Template for receiving Chainlink workflow reports
  - Lines 65-113: `onReport()` function validates and processes workflow reports
  - Lines 115-157: Configuration setters for forwarder, author, and workflow validation

- [`smart-contracts/src/LotteryRoundEndProxy.sol`](./smart-contracts/src/LotteryRoundEndProxy.sol#L4-L114) - Proxy contract for automated round endings
  - Line 4: Inherits from `ReceiverTemplate`
  - Lines 37-47: Constructor accepts Chainlink forwarder address
  - Lines 54-78: `_processReport()` receives workflow data and triggers `endRound()`

- [`cre-workflows/lottery-game/end-round/`](./cre-workflows/lottery-game/end-round/) - Chainlink workflow configuration
  - Automated workflow that monitors lottery round durations
  - Triggers round endings at scheduled intervals

**How It Works**:
1. A Chainlink CRE workflow monitors the blockchain for lottery round expiration
2. When a round should end, the workflow sends a report to the `LotteryRoundEndProxy`
3. The proxy validates the report came from the authorized Chainlink forwarder
4. The proxy calls `endRound()` on the lottery contract
5. This triggers the VRF request to generate winning numbers

## 📦 Project Structure

```
defi-gambling/
├── smart-contracts/           # Solidity smart contracts
│   ├── src/
│   │   ├── LotteryGameCore.sol       # Main lottery contract
│   │   ├── PlatformToken.sol         # ERC20 token with staking
│   │   ├── LotteryGift.sol           # Gift distribution
│   │   ├── LotteryAdmin.sol          # Admin functions
│   │   ├── VRFConsumer.sol           # Chainlink VRF integration
│   │   ├── LotteryRoundEndProxy.sol  # CRE automation proxy
│   │   └── chainlink/
│   │       ├── ReceiverTemplate.sol  # CRE receiver template
│   │       ├── IReceiver.sol         # Receiver interface
│   │       └── IERC165.sol           # ERC165 interface
│   ├── script/                # Deployment and setup scripts
│   ├── test/                  # Test files
│   └── foundry.toml           # Foundry configuration
├── frontend/                  # React frontend application
└── cre-workflows/            # Chainlink CRE workflow definitions
    └── lottery-game/
        └── end-round/         # Round ending automation
```

## 🛠️ Technology Stack

- **Solidity ^0.8.24**: Smart contract development
- **Foundry**: Smart contract testing and deployment
- **OpenZeppelin**: Secure contract libraries
- **Chainlink VRF v2.5**: Verifiable randomness
- **Chainlink CRE**: Workflow automation
- **React**: Frontend framework
- **Ethers.js**: Ethereum library

## 🚀 Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd defi-gambling
   ```

2. **Install smart contract dependencies**
   ```bash
   cd smart-contracts
   forge install
   ```

3. **Install frontend dependencies**
   ```bash
   cd ../frontend
   npm install
   ```

### Configuration

1. **Set up environment variables**
   
   Create a `.env` file in the `smart-contracts` directory:
   ```env
   PRIVATE_KEY=your_private_key
   ALCHEMY_API_KEY=your_alchemy_api_key
   ETHERSCAN_API_KEY=your_etherscan_api_key
   
   # Chainlink VRF Configuration (Sepolia)
   VRF_COORDINATOR=0x9ddfaca8183c41ad55329bdeed9f6a8d53168b1b
   SUBSCRIPTION_ID=your_subscription_id
   KEY_HASH=0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae
   
   # Chainlink CRE Configuration
   FORWARDER_ADDRESS=your_forwarder_address
   ```

2. **Set up Chainlink VRF Subscription**
   - Visit [Chainlink VRF Subscription Manager](https://vrf.chain.link/)
   - Create a new subscription
   - Fund with LINK tokens
   - Note your subscription ID

## 🧪 Testing

Run the test suite:

```bash
cd smart-contracts
forge test
```

Run tests with verbosity:
```bash
forge test -vvv
```

Run specific test:
```bash
forge test --match-test testPlaceBet
```

## 📊 Deployment

### Deploy to Sepolia Testnet

1. **Deploy PlatformToken**
   ```bash
   forge script script/DeployPlatformToken.s.sol --rpc-url sepolia --broadcast --verify
   ```

2. **Deploy Lottery Contracts**
   ```bash
   forge script script/DeployLottery.s.sol --rpc-url sepolia --broadcast --verify
   ```

3. **Deploy Lottery Proxy (for CRE automation)**
   ```bash
   forge script script/DeployLotteryProxy.s.sol --rpc-url sepolia --broadcast --verify
   ```

4. **Configure the Proxy**
   ```bash
   forge script script/ConfigureProxy.s.sol --rpc-url sepolia --broadcast
   ```

5. **Verify Deployment**
   ```bash
   forge script script/VerifyDeployment.s.sol --rpc-url sepolia
   ```

### Post-Deployment

1. Add your lottery contract as a VRF consumer in the Chainlink VRF Subscription Manager
2. Configure the Chainlink CRE workflow to point to your `LotteryRoundEndProxy`
3. Set up the forwarder address in the proxy contract

## 🎮 How to Play

1. **Get PTK Tokens**
   - Claim your one-time welcome bonus
   - Purchase PTK tokens

2. **Stake Tokens**
   - Stake PTK to become eligible for lottery participation
   - Minimum stake: 10 PTK
   - Staking increases your eligibility and rewards

3. **Place Bets**
   - Choose 5 numbers between 1-49
   - Place your bet (minimum 1 PTK)
   - Wait for the round to end

4. **Automated Draw**
   - Chainlink CRE automatically triggers round ending
   - Chainlink VRF generates winning numbers
   - Fair and verifiable randomness

5. **Claim Winnings**
   - Check if you won
   - Claim your winnings
   - Rewards based on match count:
     - 5 matches: 800x (with 5% house edge)
     - 4 matches: 80x
     - 3 matches: 8x
     - 2 matches: 2x

## 🔐 Security Features

- **ReentrancyGuard**: Protection against reentrancy attacks
- **Access Control**: Role-based permissions
- **Pausable**: Emergency pause functionality
- **Verifiable Randomness**: Chainlink VRF ensures fair draws
- **Decentralized Automation**: Chainlink CRE removes centralized control

## 📄 License

This project is licensed under the MIT License.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📞 Contact

For questions or support, please open an issue in the repository.

## 🙏 Acknowledgments

- [Chainlink](https://chain.link/) - Decentralized oracle network
- [OpenZeppelin](https://openzeppelin.com/) - Secure smart contract libraries
- [Foundry](https://getfoundry.sh/) - Ethereum development toolkit
- [Cyfrin Updraft](https://updraft.cyfrin.io/) - Blockchain education platform
