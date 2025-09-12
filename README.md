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

🌍 *Building a sustainable future through blockchain transparency*
