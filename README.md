# MindLink

A Clarity smart contract protocol for tracking neurotechnology development, brain-computer interface (BCI) advancements, and neural symbiosis progression through tokenized incentives and decentralized verification.

## Overview

MindLink is a neurotechnology protocol built on the Stacks blockchain that enables researchers, developers, and contributors to record and verify milestones in brain-computer interface development, direct cognition technology, and neural symbiosis advancement. The protocol incentivizes innovation through a native fungible token (MIND) that rewards verified contributions to the field.

## Features

- **SIP-010 Compliant Fungible Token**: Native MIND token implementing the SIP-010 standard for interoperability
- **Milestone Tracking System**: Record and verify BCI development milestones across multiple technology categories
- **Decentralized Verification**: Authorized verifiers validate milestone achievements before token rewards are distributed
- **Contributor Reputation System**: Track individual researcher contributions, achievements, and reputation scores
- **Technology Category Management**: Organize advancements across predefined neurotechnology domains
- **Token Staking Mechanism**: Stake MIND tokens for governance participation with customizable lock periods
- **Neural Symbiosis Index**: Aggregate metric tracking overall protocol advancement
- **Protocol Governance**: Owner-controlled pause functionality and verifier management

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-010 Fungible Token
- **Token Name**: MindLink Token
- **Token Symbol**: MIND
- **Token Decimals**: 6
- **Contract Version**: 1.0.0

### Technology Categories

The protocol initializes with five core neurotechnology categories:

1. **BCI-Hardware**: Brain-computer interface hardware development
2. **Neural-Interface**: Neural interface technologies and protocols
3. **Cognition-Tech**: Direct cognition enhancement technologies
4. **Neural-Symbiosis**: Human-machine symbiosis advancements
5. **Direct-Mind-Control**: Direct mental control interface systems

## Installation

### Prerequisites

- Node.js v18 or higher
- Clarinet CLI tool
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MindLink
```

2. Install dependencies:
```bash
cd MindLink_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage and cost analysis:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Reading Token Information

```clarity
;; Get token name
(contract-call? .MindLink get-name)
;; Returns: (ok "MindLink Token")

;; Get token symbol
(contract-call? .MindLink get-symbol)
;; Returns: (ok "MIND")

;; Get token balance
(contract-call? .MindLink get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Recording a Milestone

```clarity
(contract-call? .MindLink record-milestone
    "First Neural Implant Success"
    "Successfully demonstrated bidirectional communication with visual cortex"
    "BCI-Hardware"
    u1000000) ;; Reward amount in microMIND
```

### Verifying a Milestone (Authorized Verifier Only)

```clarity
(contract-call? .MindLink verify-milestone u1)
;; Marks milestone as verified and mints reward tokens to contributor
```

### Staking Tokens

```clarity
;; Stake 1000 MIND tokens for 1440 blocks (~10 days)
(contract-call? .MindLink stake-tokens u1000000000 u1440)
```

### Unstaking Tokens

```clarity
;; Unstake after lock period expires
(contract-call? .MindLink unstake-tokens)
```

### Querying Protocol Statistics

```clarity
;; Get overall protocol statistics
(contract-call? .MindLink get-protocol-stats)

;; Get contributor statistics
(contract-call? .MindLink get-contributor-stats 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get technology category information
(contract-call? .MindLink get-tech-category "BCI-Hardware")

;; Get neural symbiosis index
(contract-call? .MindLink get-neural-symbiosis-index)
```

## Contract Functions Documentation

### Public Functions

#### SIP-010 Standard Functions

**transfer**
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34)))))
```
Transfer MIND tokens from sender to recipient. Only the sender can initiate their own transfers.

**get-name**
```clarity
(define-read-only (get-name))
```
Returns the token name: "MindLink Token"

**get-symbol**
```clarity
(define-read-only (get-symbol))
```
Returns the token symbol: "MIND"

**get-decimals**
```clarity
(define-read-only (get-decimals))
```
Returns the number of decimals: 6

**get-balance**
```clarity
(define-read-only (get-balance (account principal)))
```
Returns the MIND token balance for the specified account.

**get-total-supply**
```clarity
(define-read-only (get-total-supply))
```
Returns the total circulating supply of MIND tokens.

**get-token-uri**
```clarity
(define-read-only (get-token-uri))
```
Returns the URI for token metadata.

#### Protocol Functions

**mint**
```clarity
(define-public (mint (amount uint) (recipient principal)))
```
Mint new MIND tokens. Only callable by contract owner.

**record-milestone**
```clarity
(define-public (record-milestone
    (title (string-ascii 100))
    (description (string-ascii 500))
    (category (string-ascii 50))
    (reward-amount uint)))
```
Record a new neurotechnology development milestone. Updates contributor statistics and category metrics.

**verify-milestone**
```clarity
(define-public (verify-milestone (milestone-id uint)))
```
Verify a recorded milestone and distribute token rewards. Only callable by authorized verifiers.

**stake-tokens**
```clarity
(define-public (stake-tokens (amount uint) (lock-period uint)))
```
Stake MIND tokens for governance participation. Minimum lock period: 144 blocks (~1 day).

**unstake-tokens**
```clarity
(define-public (unstake-tokens))
```
Withdraw staked tokens after the lock period expires.

**add-verifier**
```clarity
(define-public (add-verifier (verifier principal)))
```
Add an authorized milestone verifier. Only callable by contract owner.

**remove-verifier**
```clarity
(define-public (remove-verifier (verifier principal)))
```
Remove an authorized verifier. Only callable by contract owner.

**set-protocol-paused**
```clarity
(define-public (set-protocol-paused (paused bool)))
```
Pause or unpause the protocol. Only callable by contract owner.

**init-tech-category**
```clarity
(define-public (init-tech-category (category (string-ascii 50))))
```
Initialize a new technology category. Only callable by contract owner.

### Read-Only Functions

**get-milestone**
```clarity
(define-read-only (get-milestone (milestone-id uint)))
```
Retrieve details for a specific milestone.

**get-contributor-stats**
```clarity
(define-read-only (get-contributor-stats (contributor principal)))
```
Get statistics for a specific contributor including total contributions, verified milestones, and reputation score.

**get-tech-category**
```clarity
(define-read-only (get-tech-category (category (string-ascii 50))))
```
Get information about a technology category including total milestones and advancement level.

**is-authorized-verifier**
```clarity
(define-read-only (is-authorized-verifier (address principal)))
```
Check if an address is an authorized milestone verifier.

**get-stake-info**
```clarity
(define-read-only (get-stake-info (staker principal)))
```
Get staking information for an address including amount staked and unlock height.

**get-protocol-stats**
```clarity
(define-read-only (get-protocol-stats))
```
Get overall protocol statistics including total milestones, contributions, and neural symbiosis index.

**get-neural-symbiosis-index**
```clarity
(define-read-only (get-neural-symbiosis-index))
```
Get the current neural symbiosis index value.

**is-protocol-paused**
```clarity
(define-read-only (is-protocol-paused))
```
Check if the protocol is currently paused.

## Deployment Guide

### Local Deployment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .MindLink get-protocol-stats)
```

### Testnet Deployment

1. Configure your testnet deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Configure mainnet deployment settings

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Verify contract deployment on Stacks Explorer

### Post-Deployment Steps

1. **Add Authorized Verifiers**: Call `add-verifier` to authorize trusted addresses for milestone verification

2. **Initialize Custom Categories** (Optional): Use `init-tech-category` to add additional technology categories

3. **Set Token URI**: Ensure token metadata is available at the specified URI

4. **Mint Initial Supply** (Optional): Distribute initial token allocations if needed

## Error Codes

The contract defines the following error codes:

- `u100` - err-owner-only: Function can only be called by contract owner
- `u101` - err-not-authorized: Caller is not authorized for this action
- `u102` - err-invalid-amount: Invalid amount specified (must be > 0)
- `u103` - err-insufficient-balance: Account has insufficient token balance
- `u104` - err-milestone-exists: Milestone already exists or is already verified
- `u105` - err-milestone-not-found: Specified milestone ID does not exist
- `u106` - err-invalid-parameters: Invalid parameters provided to function

## Security Notes

### Access Control

- **Owner-Only Functions**: Minting, verifier management, protocol pause, and category initialization are restricted to the contract owner
- **Verifier Authorization**: Only authorized verifiers can verify milestones and trigger reward distribution
- **Sender Validation**: Token transfers include sender authentication to prevent unauthorized transfers

### Staking Security

- **Minimum Lock Period**: 144 blocks (~1 day) prevents flash-loan style attacks
- **Unlock Height Verification**: Tokens cannot be unstaked before the specified unlock height
- **Contract Custody**: Staked tokens are held by the contract itself using `as-contract`

### Input Validation

- All public functions validate inputs including:
  - Amount greater than zero checks
  - String length validations
  - Balance sufficiency checks
  - Parameter presence validations

### Protocol Controls

- **Pause Mechanism**: Contract owner can pause milestone recording during emergencies
- **Immutable Constants**: Critical parameters like token name, symbol, and decimals are immutable
- **Verifier Management**: Dynamic verifier list allows for revocation of compromised verifiers

### Best Practices

1. **Thoroughly audit verifier addresses** before authorization
2. **Monitor milestone verification patterns** for unusual activity
3. **Implement multi-signature wallet** for contract owner address
4. **Regular security audits** before mainnet deployment
5. **Test all functions extensively** on testnet before production use
6. **Keep token metadata URI** available and secure
7. **Document governance procedures** for protocol pause scenarios

### Known Limitations

- Contract owner has significant privileges; consider DAO governance for decentralization
- No built-in dispute resolution mechanism for milestone verification
- Token supply can be increased indefinitely by owner (consider implementing a cap)
- Reputation scores are not capped and grow indefinitely

## License

ISC

## Contributing

Contributions to the MindLink protocol are welcome. Please ensure all changes include:

- Comprehensive test coverage
- Updated documentation
- Security consideration notes
- Gas optimization analysis

## Contact

For questions, issues, or contributions, please refer to the project repository.

---

Built with Clarity on Stacks blockchain.
