EqualDAO is a blockchain-based Decentralized Autonomous Organization (DAO) designed to fund gender equality initiatives. Built on the Stacks blockchain using Clarity smart contracts, it enables transparent, democratic funding decisions for projects promoting gender equity worldwide.

## Features

### Core Functionality
- **Democratic Governance**: Members vote on funding proposals with weighted voting power
- **Transparent Treasury**: All funds and transactions are publicly visible on-chain
- **Proposal System**: Submit detailed funding requests with categories and descriptions
- **Member Management**: Join the DAO and contribute to increase voting power
- **Automated Execution**: Approved proposals are automatically funded

### Key Mechanisms
- **Voting Period**: 144 blocks (~24 hours) for each proposal
- **Quorum Requirement**: 51% member participation needed
- **Approval Threshold**: 60% approval required for funding
- **Deposit System**: 1 STX deposit required to create proposals
- **Maximum Funding**: Up to 100 STX per individual proposal

## Smart Contract Architecture

### Data Structures

#### Members
- Membership status and voting power tracking
- Contribution history and rewards
- Democratic participation records

#### Proposals
- Comprehensive proposal metadata
- Voting statistics and outcomes  
- Execution status tracking
- Category-based organization

#### Treasury Management
- Automated balance tracking
- Contribution and funding history
- Transparent financial operations

## Getting Started

### Prerequisites
- [Clarinet CLI](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for interactions
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the project:
```bash
cd EqualDAO
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Guide

### For Members

#### 1. Join the DAO
```clarity
(contract-call? .equality-dao join-dao)
```

#### 2. Contribute to Treasury
```clarity
(contract-call? .equality-dao contribute-to-treasury u5000000) ;; 5 STX
```

#### 3. Create a Proposal
```clarity
(contract-call? .equality-dao create-proposal 
    "Women in Tech Scholarship"
    "Funding scholarship program for women entering technology careers"
    'SP1RECIPIENT...
    u10000000  ;; 10 STX
    "Education")
```

#### 4. Vote on Proposals
```clarity
(contract-call? .equality-dao vote-on-proposal u1 true) ;; Vote yes on proposal #1
```

#### 5. Execute Approved Proposals
```clarity
(contract-call? .equality-dao execute-proposal u1)
```

### Read-Only Functions

#### Check Member Information
```clarity
(contract-call? .equality-dao get-member-info 'SP1MEMBER...)
```

#### View Proposal Details
```clarity
(contract-call? .equality-dao get-proposal u1)
```

#### Monitor DAO Statistics
```clarity
(contract-call? .equality-dao get-dao-stats)
```

## Governance Model

### Proposal Categories
- **Education**: Scholarships, training programs, educational initiatives
- **Healthcare**: Women's health programs, medical access projects
- **Economic**: Entrepreneurship support, financial inclusion programs
- **Legal**: Legal aid, rights advocacy, policy support
- **Technology**: Digital inclusion, tech skills development

### Voting Process
1. **Proposal Creation**: Members submit detailed funding requests with 1 STX deposit
2. **Community Review**: 24-hour voting period for member evaluation
3. **Democratic Decision**: Weighted voting based on member contributions
4. **Automatic Execution**: Approved proposals receive funding automatically
5. **Transparency**: All decisions and transactions recorded on-chain

### Membership Benefits
- Voting rights on all funding proposals
- Proportional voting power based on contributions
- Participation in DAO governance decisions
- Access to proposal creation and execution

## Security Features

- **Emergency Pause**: Contract deployer can pause operations if needed
- **Deposit Requirements**: Prevents spam proposals through economic barriers
- **Voting Power Limits**: Balanced influence system prevents centralization
- **Execution Controls**: Multi-step verification before fund distribution

## Development

### Project Structure
```
EqualDAO/
├── contracts/
│   └── equality-dao.clar     # Main DAO contract
├── tests/
│   └── equality-dao.test.ts  # TypeScript tests
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml             # Project configuration
├── package.json              # Dependencies
└── README.md                 # This file
```

### Testing
```bash
# Run all tests
npm test

# Check contract syntax
clarinet check

# Console testing environment
clarinet console
```

## Contributing

We welcome contributions to improve EqualDAO! Please follow these guidelines:

1. **Fork the Repository**: Create your own fork for development
2. **Feature Branches**: Use descriptive branch names for new features
3. **Test Coverage**: Ensure all new code has appropriate tests
4. **Documentation**: Update README and inline documentation as needed
5. **Pull Requests**: Submit clear, detailed pull requests for review

## Roadmap

### Phase 1 (Current)
- ✅ Core DAO functionality
- ✅ Proposal and voting system
- ✅ Treasury management
- ✅ Member governance

### Phase 2 (Planned)
- Multi-signature proposal execution
- Reputation-based voting weights
- Grant milestone tracking
- Impact reporting system

### Phase 3 (Future)
- Cross-chain compatibility
- Integration with external funding sources
- Advanced analytics dashboard
- Mobile application interface

## License

This project is open source and available under the MIT License.

## Support

For questions, issues, or contributions:
- **GitHub Issues**: Report bugs and feature requests
- **Community Discussions**: Join our governance conversations
- **Documentation**: Comprehensive guides and tutorials

---

**EqualDAO - Democratizing Gender Equity Funding Through Blockchain Technology**

*Building a more equitable future, one proposal at a time.*