# ValidatorScore

A decentralized reputation oracle system for tracking and assessing validator performance on the Stacks blockchain. ValidatorScore provides transparent, stake-weighted reputation scoring based on uptime, consensus participation, and slashing events to support informed network security decisions.

## Overview

ValidatorScore is a Clarity smart contract that maintains a comprehensive reputation system for blockchain validators. The system tracks critical performance metrics and calculates weighted reputation scores to help network participants assess validator reliability and trustworthiness.

## Features

- **Comprehensive Validator Tracking**: Register and monitor validators with detailed performance metrics
- **Multi-Factor Reputation Scoring**: Combines uptime, consensus participation, and slashing history
- **Stake-Weighted Calculations**: Accounts for validator stake amounts in network-wide assessments
- **Historical Score Tracking**: Maintains epoch-based reputation history for trend analysis
- **Oracle Operator System**: Authorized operators can update validator metrics
- **Good Standing Verification**: Quick checks for validators meeting minimum reputation thresholds
- **Contract Pausability**: Emergency pause functionality for contract owner
- **Validator Lifecycle Management**: Support for activating and deactivating validators

## Technical Specifications

### Platform
- **Blockchain**: Stacks
- **Language**: Clarity 3.0
- **Contract Version**: 1.0.0

### Scoring Algorithm

The reputation score is calculated using a weighted formula:

```
Reputation Score = (Uptime Score × 40%) + (Consensus Score × 35%) + (Slashing Score × 25%)
```

**Component Calculations**:
- **Uptime Score**: `((total-blocks - missed-blocks) / total-blocks) × 100`
- **Consensus Score**: `(consensus-participations / total-opportunities) × 100`
- **Slashing Score**: `100 - min(slashing-count × 10, 100)`

**Good Standing Threshold**: Validators must maintain a reputation score of 70 or higher and remain active.

### Data Structures

**Validator Record**:
- `stake-amount`: Validator's staked amount
- `total-blocks`: Total blocks assigned to validator
- `missed-blocks`: Number of blocks missed
- `consensus-participations`: Successful consensus participations
- `total-consensus-opportunities`: Total consensus opportunities
- `slashing-count`: Number of slashing events
- `last-slashing-height`: Block height of most recent slashing
- `registration-height`: Block height when validator registered
- `reputation-score`: Current calculated reputation score (0-100)
- `is-active`: Validator active status

**Error Codes**:
- `u100`: Not authorized
- `u101`: Validator not found
- `u102`: Validator already exists
- `u103`: Invalid parameters
- `u104`: Score calculation failed

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (optional, for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ValidatorScore
```

2. Navigate to the contract directory:
```bash
cd ValidatorScore_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run Clarinet checks:
```bash
clarinet check
```

5. Start the Clarinet console:
```bash
clarinet console
```

## Usage Examples

### Register a New Validator

```clarity
(contract-call? .ValidatorScore register-validator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1000000)
```

### Record Block Production

```clarity
(contract-call? .ValidatorScore record-block-production 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Record Missed Block

```clarity
(contract-call? .ValidatorScore record-missed-block 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Record Consensus Participation

```clarity
;; Successful participation
(contract-call? .ValidatorScore record-consensus-participation 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true)

;; Missed participation
(contract-call? .ValidatorScore record-consensus-participation 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM false)
```

### Record Slashing Event

```clarity
(contract-call? .ValidatorScore record-slashing 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Query Validator Information

```clarity
;; Get full validator details
(contract-call? .ValidatorScore get-validator-info 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get reputation score
(contract-call? .ValidatorScore get-reputation-score 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Check good standing status
(contract-call? .ValidatorScore is-good-standing 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get uptime percentage
(contract-call? .ValidatorScore get-uptime-percentage 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get consensus participation rate
(contract-call? .ValidatorScore get-consensus-rate 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Update Validator Stake

```clarity
(contract-call? .ValidatorScore update-stake 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u2000000)
```

### Save Reputation Snapshot

```clarity
(contract-call? .ValidatorScore save-reputation-snapshot 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1)
```

### Get Stake-Weighted Network Average

```clarity
(contract-call? .ValidatorScore get-stake-weighted-average
  (list 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
        'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG))
```

### Oracle Operator Management (Owner Only)

```clarity
;; Add oracle operator
(contract-call? .ValidatorScore add-oracle-operator 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Remove oracle operator
(contract-call? .ValidatorScore remove-oracle-operator 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Pause contract
(contract-call? .ValidatorScore set-contract-active false)

;; Resume contract
(contract-call? .ValidatorScore set-contract-active true)
```

### Validator Lifecycle Management

```clarity
;; Deactivate validator
(contract-call? .ValidatorScore deactivate-validator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Reactivate validator
(contract-call? .ValidatorScore reactivate-validator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### Validator Management

**`register-validator`**
```clarity
(define-public (register-validator (validator principal) (stake-amount uint)) (response bool uint))
```
Registers a new validator with an initial stake amount. Only authorized oracle operators can register validators.

**`update-stake`**
```clarity
(define-public (update-stake (validator principal) (new-stake uint)) (response bool uint))
```
Updates the stake amount for an existing validator.

**`deactivate-validator`**
```clarity
(define-public (deactivate-validator (validator principal)) (response bool uint))
```
Marks a validator as inactive without removing their record.

**`reactivate-validator`**
```clarity
(define-public (reactivate-validator (validator principal)) (response bool uint))
```
Reactivates a previously deactivated validator.

#### Metric Recording

**`record-block-production`**
```clarity
(define-public (record-block-production (validator principal)) (response uint uint))
```
Records successful block production. Increments total blocks and recalculates reputation score.

**`record-missed-block`**
```clarity
(define-public (record-missed-block (validator principal)) (response uint uint))
```
Records a missed block. Increments both missed blocks and total blocks, then recalculates reputation score.

**`record-consensus-participation`**
```clarity
(define-public (record-consensus-participation (validator principal) (participated bool)) (response uint uint))
```
Records consensus participation outcome. Increments opportunities and conditionally increments participations.

**`record-slashing`**
```clarity
(define-public (record-slashing (validator principal)) (response uint uint))
```
Records a slashing event. Increments slashing count, updates last slashing height, and recalculates reputation score.

#### History and Snapshots

**`save-reputation-snapshot`**
```clarity
(define-public (save-reputation-snapshot (validator principal) (epoch uint)) (response bool uint))
```
Saves the current reputation score to historical records for a specific epoch.

#### Access Control

**`add-oracle-operator`**
```clarity
(define-public (add-oracle-operator (operator principal)) (response bool uint))
```
Authorizes a new oracle operator. Only contract owner can call this function.

**`remove-oracle-operator`**
```clarity
(define-public (remove-oracle-operator (operator principal)) (response bool uint))
```
Revokes oracle operator authorization. Only contract owner can call this function.

**`set-contract-active`**
```clarity
(define-public (set-contract-active (active bool)) (response bool uint))
```
Pauses or resumes contract operations. Only contract owner can call this function.

### Read-Only Functions

**`get-validator-info`**
```clarity
(define-read-only (get-validator-info (validator principal)) (optional {...}))
```
Returns complete validator record including all metrics and current reputation score.

**`get-reputation-score`**
```clarity
(define-read-only (get-reputation-score (validator principal)) (response uint uint))
```
Returns the current reputation score for a validator.

**`is-good-standing`**
```clarity
(define-read-only (is-good-standing (validator principal)) (response bool uint))
```
Checks if validator meets the minimum reputation threshold (70) and is active.

**`get-uptime-percentage`**
```clarity
(define-read-only (get-uptime-percentage (validator principal)) (response uint uint))
```
Calculates and returns uptime percentage based on blocks produced vs. missed.

**`get-consensus-rate`**
```clarity
(define-read-only (get-consensus-rate (validator principal)) (response uint uint))
```
Calculates and returns consensus participation rate as a percentage.

**`get-historical-score`**
```clarity
(define-read-only (get-historical-score (validator principal) (epoch uint)) (optional {...}))
```
Retrieves historical reputation score for a specific validator and epoch.

**`is-authorized-oracle`**
```clarity
(define-read-only (is-authorized-oracle (operator principal)) bool)
```
Checks if a principal is an authorized oracle operator.

**`get-contract-active`**
```clarity
(define-read-only (get-contract-active) bool)
```
Returns whether the contract is currently active or paused.

**`get-total-validators`**
```clarity
(define-read-only (get-total-validators) uint)
```
Returns the total number of registered validators.

**`get-stake-weighted-average`**
```clarity
(define-read-only (get-stake-weighted-average (validators-list (list 100 principal))) (response uint uint))
```
Calculates the stake-weighted average reputation score across a list of validators.

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `ValidatorScore_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
cd ValidatorScore_contract
clarinet integrate
```

3. Deploy the contract:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and update mainnet configuration in `ValidatorScore_contract/settings/Mainnet.toml`

2. Ensure thorough testing has been completed on testnet

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Steps

1. Verify contract deployment on explorer

2. Add authorized oracle operators:
```clarity
(contract-call? .ValidatorScore add-oracle-operator 'SP...)
```

3. Register initial validators

4. Begin monitoring and metric collection

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove oracle operators and pause the contract
- **Oracle Operators**: Authorized principals who can update validator metrics and register new validators
- **Public Read Access**: All query functions are publicly accessible for transparency

### Best Practices

1. **Oracle Operator Management**:
   - Only authorize trusted operators with proven reliability
   - Regularly audit operator activity
   - Immediately revoke access for compromised operators

2. **Metric Recording**:
   - Implement automated monitoring to ensure timely and accurate metric updates
   - Use multiple independent oracle sources when possible
   - Validate data before recording to prevent erroneous reputation impacts

3. **Contract Upgrades**:
   - This contract does not include upgrade mechanisms
   - Plan migration strategies before deployment
   - Consider implementing a successor contract pattern if needed

4. **Emergency Response**:
   - Use `set-contract-active` to pause operations if issues are detected
   - Maintain secure backup of contract owner private keys
   - Establish incident response procedures

### Known Limitations

1. **List Size Constraints**: The `get-stake-weighted-average` function accepts a maximum of 100 validators
2. **Score Granularity**: Reputation scores are integers (0-100), limiting precision
3. **No Built-in Dispute Resolution**: Manual intervention required for disputed metrics
4. **Centralized Oracle Trust**: System relies on authorized oracle operators for data accuracy

### Audit Recommendations

Before production deployment, consider:
- Third-party security audit of smart contract code
- Penetration testing of oracle infrastructure
- Economic analysis of potential attack vectors
- Formal verification of scoring algorithm correctness

## Testing

### Run Unit Tests

```bash
cd ValidatorScore_contract
clarinet test
```

### Test Coverage Areas

- Validator registration and lifecycle
- Metric recording accuracy
- Reputation score calculations
- Access control enforcement
- Edge cases and error handling
- Historical snapshot functionality
- Stake-weighted averaging

## License

This project's license should be specified by the repository owner.

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## Support

For issues, questions, or contributions, please open an issue in the project repository.

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for decentralized validator reputation management.
