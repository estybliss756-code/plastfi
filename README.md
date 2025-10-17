
A decentralized plastic recycling incentive system built on Stacks blockchain using Clarity smart contracts. PlastFi creates tradeable proof-of-recycling credits to incentivize plastic waste collection and recycling.

## Overview

PlastFi revolutionizes plastic waste management by creating economic incentives for plastic collection and recycling. The platform issues tradeable credits for verified plastic waste collection, creating a circular economy where environmental responsibility becomes financially rewarding.

## Architecture

The PlastFi system consists of two main smart contracts:

### 1. Plastic Credits Registry (`plastic-credits-registry.clar`)
- **Primary Contract**: Manages plastic collection credits issuance, trading, and redemption
- **Core Features**:
  - Credit issuance for verified plastic collection
  - Credit trading and marketplace functionality
  - Credit redemption for rewards or environmental offsets
  - User balance management and transaction history
  - Plastic type categorization and weighting
  - Environmental impact tracking

### 2. Recycling Station Manager (`recycling-station-manager.clar`)
- **Secondary Contract**: Manages recycling stations and verification processes
- **Core Features**:
  - Recycling station registration and verification
  - Station operator management and permissions
  - Collection event recording and validation
  - Station performance tracking and analytics
  - Geographic coverage and capacity management
  - Quality assurance and compliance monitoring

## Key Features

### 🌱 Environmental Impact
- Incentivizes plastic waste collection through credit rewards
- Tracks environmental impact metrics and carbon footprint reduction
- Supports various plastic types with different credit values
- Promotes circular economy principles

### 💰 Economic Incentives
- Tradeable credits create financial value for recycling
- Dynamic pricing based on supply and demand
- Reward systems for consistent collectors
- Corporate offset purchasing opportunities

### 🔒 Verification System
- Blockchain-verified collection events
- Authorized recycling station validation
- Tamper-proof transaction records
- Transparent credit issuance process

### 📊 Analytics & Tracking
- Real-time collection statistics
- Environmental impact measurements
- Station performance analytics
- User engagement metrics

## Data Structures

### Plastic Credit
```clarity
{
  credit-id: uint,
  collector: principal,
  plastic-type: (string-ascii 20),
  weight-grams: uint,
  collection-station: principal,
  issued-at: uint,
  status: (string-ascii 10),
  carbon-offset: uint,
  quality-grade: uint
}
```

### Recycling Station
```clarity
{
  station-id: uint,
  operator: principal,
  name: (string-ascii 100),
  location: (string-ascii 100),
  authorized: bool,
  registered-at: uint,
  total-processed: uint,
  reputation-score: uint,
  active-status: bool
}
```

### User Profile
```clarity
{
  total-credits: uint,
  total-collected-grams: uint,
  collections-count: uint,
  registered-at: uint,
  reputation-level: uint,
  environmental-impact: uint
}
```

## Plastic Types & Credit Values

| Plastic Type | Code | Credits per Gram | Environmental Impact |
|--------------|------|------------------|---------------------|
| PET Bottles | PET | 2 credits | High |
| HDPE Containers | HDPE | 1.5 credits | Medium |
| PVC Materials | PVC | 3 credits | Very High |
| LDPE Films | LDPE | 1 credit | Low |
| PP Containers | PP | 1.5 credits | Medium |
| PS Foam | PS | 2.5 credits | High |
| Mixed Plastics | MIX | 1 credit | Variable |

## Smart Contract Functions

### Plastic Credits Registry

#### Public Functions
- `register-collector`: Register as a plastic collector
- `issue-credits`: Issue credits for verified plastic collection
- `transfer-credits`: Transfer credits between users
- `trade-credits`: Trade credits on the marketplace
- `redeem-credits`: Redeem credits for rewards or offsets
- `burn-credits`: Permanently remove credits (for offsets)

#### Read-Only Functions
- `get-credit-details`: Get detailed information about specific credits
- `get-user-balance`: Get user's total credit balance
- `get-collection-history`: Get user's collection history
- `calculate-environmental-impact`: Calculate total environmental impact
- `get-market-price`: Get current market price for credits

### Recycling Station Manager

#### Public Functions
- `register-station`: Register a new recycling station
- `authorize-station`: Authorize a station (admin only)
- `record-collection`: Record a plastic collection event
- `update-station-info`: Update station information
- `deactivate-station`: Deactivate a station

#### Read-Only Functions
- `get-station-details`: Get station information and statistics
- `get-station-performance`: Get station performance metrics
- `is-authorized-station`: Check if station is authorized
- `get-nearby-stations`: Get stations in a geographic area
- `get-system-statistics`: Get overall system statistics

## Credit Trading System

### Market Mechanics
- **Dynamic Pricing**: Credits value fluctuates based on supply and demand
- **Order Book**: Buy/sell orders with price matching
- **Transaction Fees**: Small fees support platform sustainability
- **Bulk Discounts**: Volume-based pricing for large transactions

### Trading Features
- Instant transfers between verified users
- Escrow system for secure transactions
- Price discovery through open marketplace
- Corporate purchasing programs

## Environmental Impact Tracking

### Metrics Tracked
- **Total Plastic Diverted**: Amount of plastic prevented from landfills/oceans
- **Carbon Footprint Reduction**: CO2 equivalent saved through recycling
- **Resource Conservation**: Water and energy saved through recycling
- **Ecosystem Protection**: Marine life and habitat preservation impact

### Impact Calculation
```clarity
Environmental Impact Score = 
  (Plastic Weight × Type Multiplier × Quality Grade) + 
  (Carbon Offset Value × Regional Factor) + 
  (Circular Economy Bonus)
```

## Reward Systems

### Collection Incentives
- Base credits for all verified collections
- Bonus multipliers for rare plastic types
- Consistency rewards for regular collectors
- Quality bonuses for clean, sorted materials

### Achievement Levels
- **Green Starter** (0-100 credits): Basic collector status
- **Eco Warrior** (101-1000 credits): Enhanced rewards and recognition
- **Planet Saver** (1001-5000 credits): Premium benefits and community leadership
- **Sustainability Champion** (5000+ credits): Maximum benefits and platform governance rights

## Error Codes

| Code | Description |
|------|-------------|
| u500 | Collector not registered |
| u501 | Insufficient credits |
| u502 | Invalid plastic type |
| u503 | Unauthorized station |
| u504 | Collection not found |
| u505 | Invalid weight value |
| u506 | Station not authorized |
| u507 | Credit already redeemed |
| u508 | Invalid trade parameters |
| u509 | Market order not found |
| u510 | Transfer limit exceeded |

## Usage Examples

### Register as Collector
```clarity
(register-collector 
  "John Doe"
  "john@email.com"
  "Residential Collector")
```

### Issue Credits for Collection
```clarity
(issue-credits 
  'SP123...COLLECTOR
  "PET"
  u2500  ;; 2.5 kg
  'SP456...STATION
  u95)   ;; Quality grade 95%
```

### Trade Credits
```clarity
(trade-credits 
  u1000   ;; 1000 credits
  u250    ;; Price: 250 microSTX per credit
  'SP789...BUYER)
```

### Redeem for Environmental Offset
```clarity
(redeem-credits 
  u500    ;; Redeem 500 credits
  "carbon-offset"
  "Offset 1 ton CO2 equivalent")
```

## Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js (for testing)

### Setup
1. Clone the repository
2. Navigate to project directory: `cd plastfi`
3. Check contracts: `clarinet check`
4. Run tests: `clarinet test`

### Testing
The project includes comprehensive tests for all contract functions:
- Collection and credit issuance workflows
- Trading and marketplace functionality
- Station management and authorization
- Error handling and edge cases

## Security Considerations

- **Station Authorization**: Only verified stations can issue credits
- **Double-Spending Prevention**: Credits can only be spent once
- **Data Integrity**: All collection data is immutably recorded
- **Access Control**: Role-based permissions for different operations
- **Audit Trail**: Complete transaction history for transparency

## Environmental Partnerships

PlastFi is designed to integrate with:
- **Ocean Cleanup Organizations**: Support marine plastic removal efforts
- **Municipal Recycling Programs**: Enhance existing recycling infrastructure
- **Corporate Sustainability Programs**: Enable carbon offset purchasing
- **Educational Institutions**: Promote environmental awareness and action

## Economic Model

### Revenue Streams
- Transaction fees on credit trades
- Premium features for corporate clients
- Data analytics and reporting services
- Partnership agreements with recycling facilities

### Sustainability
- Self-funding through marketplace activity
- Reinvestment in collection infrastructure
- Community grants for environmental projects
- Research and development funding

## Impact Measurement

### Key Performance Indicators
- **Credits Issued**: Total credits generated through collections
- **Plastic Diverted**: Weight of plastic prevented from environmental harm
- **Active Collectors**: Number of engaged users in the system
- **Station Coverage**: Geographic distribution of collection points
- **Economic Value Created**: Total value of credits traded
- **Environmental Benefit**: Measurable impact on waste reduction

## Future Roadmap

- [ ] Mobile app for easy collection reporting
- [ ] IoT integration with smart recycling bins
- [ ] AI-powered plastic type identification
- [ ] Cross-chain interoperability for global reach
- [ ] Corporate dashboard for sustainability reporting
- [ ] Gamification features and social challenges
- [ ] Integration with existing waste management systems
- [ ] Advanced analytics and impact reporting

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement your changes with tests
4. Submit a pull request
5. Participate in code review process

## Community

Join our mission to revolutionize plastic recycling:
- Discord community for collectors and developers
- Monthly virtual meetups and workshops
- Local collection events and challenges
- Educational content and best practices sharing

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

For questions, partnerships, or support:
- GitHub Issues for technical questions
- Email: hello@plastfi.org for partnerships
- Twitter: @PlastFi for updates and news

---

**PlastFi** - Turning Plastic Waste into Digital Wealth 🌍♻️