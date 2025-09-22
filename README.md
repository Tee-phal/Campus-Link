# Campus Link - University Asset Tokenization with Student Governance

Campus Link is a decentralized smart contract system built on the Stacks blockchain that enables universities to tokenize their assets while empowering students with governance rights. This innovative platform bridges traditional university asset management with modern blockchain technology, creating a transparent and democratic system for asset-backed tokens.

## Overview

Campus Link transforms physical and digital university assets into fungible tokens, allowing students to participate in governance decisions through a democratic voting system. Students can propose new assets for tokenization, vote on proposals, and trade asset-backed tokens with fellow students.

## Key Features

### 🏛️ University Asset Tokenization
- Convert university assets (buildings, equipment, intellectual property) into fungible tokens
- Each asset is backed by real university value
- Transparent asset management through blockchain technology

### 🗳️ Student-Driven Governance
- Registered students can propose new assets for tokenization
- Democratic voting system with time-bound proposals
- Proposals require majority approval to be executed
- 24-hour voting periods (144 blocks) for fair participation

### 🪙 Fungible Token Economy
- Campus tokens represent fractional ownership of university assets
- Peer-to-peer trading between registered students
- Transparent balance tracking and transaction history

### 👥 Student Registration System
- University-controlled student registration
- Only verified students can participate in governance
- Batch registration support for efficient onboarding

## Smart Contract Architecture

### Core Components

#### Data Structures
- **Students Map**: Tracks registered students eligible for governance
- **Assets Map**: Stores tokenized asset information and metadata
- **Proposals Map**: Manages governance proposals with voting data
- **Student Balances Map**: Tracks token holdings per student per asset
- **Votes Map**: Records individual voting choices and timestamps

#### Token System
- **Campus Token**: Fungible token representing asset ownership
- Automatic minting upon proposal execution
- Transfer functionality between registered students

## How It Works

### 1. Student Registration
```clarity
;; University registers students (batch or individual)
(register-student student-principal)
(register-students (list student1 student2 student3))
```

### 2. Asset Proposal Process
```clarity
;; Student proposes a new asset for tokenization
(propose-asset "Library Building" "Main campus library facility" u100000 u1000)
```

### 3. Democratic Voting
```clarity
;; Students vote on proposals within 24-hour window
(vote-on-proposal u1 true)  ;; Vote in favor
(vote-on-proposal u1 false) ;; Vote against
```

### 4. Proposal Execution
```clarity
;; Execute approved proposals to create assets and mint tokens
(execute-proposal u1 u1000)
```

### 5. Token Trading
```clarity
;; Transfer tokens between students
(transfer-tokens recipient-principal u1 u100)
```

## Function Reference

### Public Functions

#### Governance Functions
- `register-student(student)` - Register a single student (University only)
- `register-students(student-list)` - Batch register students (University only)
- `propose-asset(name, description, value, tokens-to-issue)` - Create asset proposal
- `vote-on-proposal(proposal-id, vote-for)` - Vote on active proposal
- `execute-proposal(proposal-id, tokens-to-issue)` - Execute approved proposal

#### Token Functions
- `transfer-tokens(recipient, asset-id, amount)` - Transfer tokens between students

### Read-Only Functions

#### Query Functions
- `is-student(student)` - Check if address is registered student
- `get-asset(asset-id)` - Retrieve asset information
- `get-student-balance(student, asset-id)` - Get student's asset token balance
- `get-proposal(proposal-id)` - Get proposal details and voting status
- `get-vote(proposal-id, voter)` - Get individual vote record
- `get-total-assets()` - Get total number of tokenized assets
- `get-next-proposal-id()` - Get next proposal ID
- `get-contract-owner()` - Get university contract owner address

#### Token Query Functions
- `get-total-supply()` - Get total campus token supply
- `get-balance(account)` - Get campus token balance for account

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Insufficient permissions |
| u101 | ERR-ALREADY-EXISTS | Resource already exists |
| u102 | ERR-NOT-FOUND | Resource not found |
| u103 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance |
| u104 | ERR-INVALID-AMOUNT | Invalid amount specified |
| u105 | ERR-VOTING-PERIOD-ENDED | Voting period has ended |
| u106 | ERR-ALREADY-VOTED | User has already voted |
| u107 | ERR-NOT-STUDENT | Address not registered as student |
| u108 | ERR-PROPOSAL-NOT-ACTIVE | Proposal is not active |

## Usage Examples

### University Setup
```clarity
;; Deploy contract (University becomes owner)
;; Register students for participation
(register-students (list 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
                         'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5
                         'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG))
```

### Student Governance
```clarity
;; Student proposes tokenizing the campus gym
(propose-asset "Campus Gymnasium" 
               "Modern fitness facility with Olympic-grade equipment" 
               u500000 
               u5000)

;; Students vote on the proposal
(vote-on-proposal u1 true)

;; Execute after voting period if approved
(execute-proposal u1 u5000)
```

### Token Trading
```clarity
;; Transfer gym tokens to another student
(transfer-tokens 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5 u1 u100)
```

## Governance Model

### Proposal Lifecycle
1. **Creation**: Registered student creates proposal
2. **Voting Period**: 144 blocks (~24 hours) for community voting
3. **Execution**: Proposals with majority approval can be executed
4. **Asset Creation**: Approved proposals generate tokenized assets

### Voting Mechanics
- One vote per registered student per proposal
- Simple majority required for approval
- Time-bound voting prevents manipulation
- Transparent voting records on-chain

## Security Considerations

### Access Control
- University maintains exclusive student registration rights
- Only registered students can participate in governance
- Proposal execution requires majority approval

### Economic Security
- Token transfers restricted to registered students
- Balance checks prevent overdrafts
- Immutable voting records ensure transparency

## Deployment Instructions

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment
- University administrative access

### Deployment Steps
1. Clone the repository
2. Install dependencies: `npm install`
3. Test the contract: `clarinet test`
4. Deploy to testnet: `clarinet deploy`
5. Register initial students
6. Begin governance operations

## Testing

Run comprehensive tests using Clarinet:
```bash
clarinet test
```

Test coverage includes:
- Student registration functionality
- Proposal creation and voting
- Token minting and transfers
- Error condition handling
- Access control verification

## Roadmap

### Phase 1 (Current)
- ✅ Basic asset tokenization
- ✅ Student governance system
- ✅ Token trading functionality

### Phase 2 (Planned)
- 🔄 Multi-signature proposal execution
- 🔄 Dividend distribution mechanisms
- 🔄 Asset valuation oracles

### Phase 3 (Future)
- ⏳ Cross-university asset trading
- ⏳ DeFi integration capabilities
- ⏳ Mobile application interface

## Contributing

We welcome contributions from the community! Please see our contribution guidelines and submit pull requests for review.

### Development Setup
1. Fork the repository
2. Create feature branch
3. Write comprehensive tests
4. Submit pull request
