# 🌊 Water Security & Ocean Economy

A blockchain-based ledger for tracking freshwater consumption, ocean cleanup efforts, and sustainable marine resource management on the Stacks blockchain.

## 🎯 Problem

- 💧 Freshwater overuse without proper accountability
- 🌊 Ocean pollution with limited tracking of cleanup efforts  
- 🐟 Poor management of marine fishing resources
- 📊 Lack of transparent, immutable records for water and ocean activities

## 💡 Solution

Smart contract system that provides:

- **Immutable Water Usage Logs** 📋 - Track and verify freshwater consumption
- **Plastic Credit Tokens** ♻️ - Incentivize ocean cleanup through tradeable credits
- **Fishing Quota Management** 🎣 - Enforce sustainable fishing limits with smart contracts

## 🚀 Features

### 💧 Water Usage Tracking
- Register entities (companies, municipalities, farms)
- Log water consumption with location and usage type
- Verify usage logs by authorized validators
- Track cumulative usage per entity

### ♻️ Plastic Credit System
- Mint plastic credits for ocean cleanup activities
- Transfer credits between entities
- Burn credits to offset environmental impact
- Track total credits in circulation

### 🐟 Fishing Quota Management
- Create species-specific fishing quotas
- Track quota utilization in real-time
- Enforce seasonal fishing limits
- Prevent quota overuse with smart contract validation

## 🛠 Usage

### Deploy Contract
```bash
clarinet deploy
```

### Register an Entity
```clarity
(contract-call? .water-security-ocean-economy register-entity "Ocean Cleanup Corp" "cleanup-org" "Pacific Ocean")
```

### Log Water Usage
```clarity
(contract-call? .water-security-ocean-economy log-water-usage u1000 "irrigation" "California")
```

### Mint Plastic Credits
```clarity
(contract-call? .water-security-ocean-economy mint-plastic-credits 'SP1234... u50)
```

### Create Fishing Quota
```clarity
(contract-call? .water-security-ocean-economy create-fishing-quota 'SP1234... "tuna" u1000 u1000000 u2000000)
```

### Use Fishing Quota
```clarity
(contract-call? .water-security-ocean-economy use-fishing-quota u1 u100)
```

## 📖 Read Functions

- `get-entity-registration` - Get entity details
- `get-water-usage-log` - Get specific usage log
- `get-fishing-quota` - Get quota details
- `get-entity-water-usage` - Get total water usage
- `get-plastic-credit-balance` - Get credit balance
- `get-quota-utilization` - Get quota usage statistics

## 🔧 Testing

```bash
npm install
npm test
```

## 🏗 Built With

- **Clarity** - Smart contract language for Stacks
- **Clarinet** - Development environment and testing framework

## 📄 License

MIT

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Submit pull request

---

## 🔄 Plastic Credit Staking System

- **Stake Credits** 📌 - Lock plastic credits for specified durations to earn rewards
- **Earn Rewards** 💰 - Receive staking rewards proportional to amount and time staked
- **Flexible Unstaking** ⏰ - Unlock credits after minimum staking period
- **Sustainable Incentives** 🌱 - Encourage long-term credit holding for environmental conservation

### Stake Plastic Credits
```clarity
(contract-call? .water-security-ocean-economy stake-plastic-credits u100 u86400)
```

### Claim Staking Rewards
```clarity
(contract-call? .water-security-ocean-economy claim-staking-rewards u1)
```

### Unstake Credits
```clarity
(contract-call? .water-security-ocean-economy unstake-plastic-credits u1)
```

## 📖 Additional Read Functions

- `get-staking-reward-rate` - Get current reward rate
- `get-stake-info` - Get staking position details

## 📋 Pull Request Details

### Title
Plastic Credit Staking System

### Description
This innovative staking mechanism empowers registered entities to lock their plastic credits for customizable durations, unlocking time-based rewards that scale with both staked amount and lock period. Leveraging smart contract precision, the system calculates rewards using a configurable rate—currently set at 5% annually—distributed proportionally across staking periods, ensuring fair compensation for environmental stewardship. By integrating seamlessly with existing plastic credit balances, the feature maintains full compatibility with transfer and burning operations while introducing sophisticated staking logic that prevents premature unstaking and enforces claim eligibility only after lock expiration.

- 🔐 **Secure Staking Process** - Entities stake credits through dedicated function calls, with automatic contract escrow
- ⏳ **Time-Locked Rewards** - Minimum 24-hour staking periods with rewards accruing based on duration and amount
- 💎 **Reward Minting** - Dynamic credit generation upon reward claims, expanding total supply sustainably
- 📊 **Transparent Tracking** - Comprehensive mapping of stake positions with immutable records
- 🔄 **Flexible Management** - Separate unstaking and claiming functions for granular control

This enhancement transforms passive credit holding into an active conservation strategy, driving deeper ecosystem participation and creating economic incentives for long-term environmental commitment. #BlockchainSustainability #OceanEconomy #PlasticCredits #StakingRewards

---

---

## 💧 Water Usage Limits

- **Set Usage Limits** 📏 - Establish maximum water consumption thresholds for entities over defined time periods
- **Enforce Compliance** ⚖️ - Automatically prevent usage that exceeds allocated limits during active periods
- **Period-Based Tracking** 📅 - Monitor and control water usage within specific seasonal or regulatory timeframes
- **Smart Validation** 🧠 - Integrated limit checking with existing water logging functionality

### Set Water Usage Limit
```clarity
(contract-call? .water-security-ocean-economy set-water-usage-limit 'SP1234... u50000 u1000000 u2000000)
```

### Check and Log Water Usage with Limits
```clarity
(contract-call? .water-security-ocean-economy check-and-log-water-usage u1000 "irrigation" "California")
```

### Deactivate Usage Limit
```clarity
(contract-call? .water-security-ocean-economy deactivate-water-usage-limit u1)
```

## 📖 Additional Read Functions

- `get-water-usage-limit` - Get limit details for a specific limit ID

---

## ♻️ Plastic Collection Reporting and Rewards

- **Report Collections** 📝 - Entities can submit reports of plastic collected during cleanup activities
- **Verification Process** ✅ - Contract owner verifies reports to ensure authenticity
- **Reward Minting** 🏆 - Verified collections earn additional plastic credits as incentives
- **Environmental Incentives** 🌱 - Boosts participation in ocean cleanup efforts through tangible rewards

### Report Plastic Collection
```clarity
(contract-call? .water-security-ocean-economy report-plastic-collection u500 "Pacific Beach")
```

### Verify and Reward Collection
```clarity
(contract-call? .water-security-ocean-economy verify-plastic-collection u1 u50)
```

## 📖 Additional Read Functions

- `get-plastic-collection-report` - Get details of a specific collection report

---

🌍 *Building a sustainable future through blockchain transparency*
🌍 *Building a sustainable future through blockchain transparency*
