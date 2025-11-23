# AssessorScore

A decentralized reputation oracle smart contract for tracking insurance claim assessor performance on the Stacks blockchain. AssessorScore provides transparent, immutable tracking of assessment accuracy, dispute rates, and settlement fairness with oracular baseline comparisons.

## Overview

AssessorScore enables insurance companies, regulatory bodies, and consumers to evaluate claim assessor performance objectively. By tracking key metrics on-chain, the system creates accountability and incentivizes fair, accurate claim assessments.

## Features

- **Assessor Registration and Management**: Register and manage insurance claim assessors with on-chain profiles
- **Claim Assessment Recording**: Track individual claim assessments with amounts and approvals
- **Dispute Tracking**: Record and resolve disputes with detailed outcome tracking
- **Performance Metrics**: Monitor accuracy scores, dispute rates, and fairness scores (precision to 0.01%)
- **Oracle Integration**: Support for authorized oracles to submit updates and validations
- **Baseline Comparisons**: Compare assessor performance against industry oracle baselines
- **Good Standing Verification**: Automated compliance checking against minimum performance thresholds
- **Comprehensive Reporting**: Generate detailed assessor performance reports
- **Access Control**: Owner-controlled registration and oracle authorization

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Clarity Version**: 3

### Performance Thresholds

All scores use a scale of 10,000 for precision (e.g., 8500 = 85.00%)

- **Minimum Accuracy Score**: 7000 (70%)
- **Minimum Fairness Score**: 7000 (70%)
- **Maximum Dispute Rate**: 3000 (30%)

### Oracle Baselines (Default)

- **Baseline Accuracy**: 8500 (85%)
- **Baseline Fairness**: 8000 (80%)
- **Baseline Dispute Rate**: 1500 (15%)

### Data Structures

#### Assessor Profile
```clarity
{
    registered: bool,
    registration-block: uint,
    total-claims-assessed: uint,
    active: bool
}
```

#### Assessor Metrics
```clarity
{
    accuracy-score: uint,
    dispute-rate: uint,
    fairness-score: uint,
    total-disputes: uint,
    resolved-disputes: uint,
    favorable-resolutions: uint,
    last-updated: uint
}
```

#### Claim Assessment
```clarity
{
    assessment-date: uint,
    claim-amount: uint,
    approved-amount: uint,
    disputed: bool,
    dispute-resolved: bool,
    resolution-outcome: (optional bool),
    accuracy-rating: (optional uint)
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface)
- Node.js 14+ (for testing and deployment scripts)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AssessorScore
```

2. Navigate to the contract directory:
```bash
cd AssessorScore_contract
```

3. Verify the contract:
```bash
clarinet check
```

4. Run tests (if test suite exists):
```bash
clarinet test
```

## Usage Examples

### Registering an Assessor

Only the contract owner can register new assessors:

```clarity
(contract-call? .AssessorScore register-assessor 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Recording a Claim Assessment

Authorized oracles or the contract owner can record assessments:

```clarity
(contract-call? .AssessorScore record-assessment
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; assessor
    u100000                                        ;; claim-amount
    u75000)                                        ;; approved-amount
```

### Recording a Dispute

```clarity
(contract-call? .AssessorScore record-dispute
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; assessor
    u1)                                            ;; claim-id
```

### Resolving a Dispute

```clarity
(contract-call? .AssessorScore resolve-dispute
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; assessor
    u1                                             ;; claim-id
    true                                           ;; favorable-to-claimant
    u7500)                                         ;; accuracy-rating (75%)
```

### Updating Assessor Metrics

```clarity
(contract-call? .AssessorScore update-metrics
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; assessor
    u8200                                          ;; accuracy-score (82%)
    u1800                                          ;; dispute-rate (18%)
    u7800)                                         ;; fairness-score (78%)
```

### Checking Good Standing Status

```clarity
(contract-call? .AssessorScore is-in-good-standing
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Getting Comprehensive Assessor Report

```clarity
(contract-call? .AssessorScore get-assessor-report
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Comparing Performance to Baseline

```clarity
(contract-call? .AssessorScore compare-to-baseline
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**register-assessor**
- **Access**: Contract owner only
- **Parameters**: `assessor: principal`
- **Description**: Registers a new assessor with initial metrics set to zero
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-already-exists`

**deactivate-assessor**
- **Access**: Contract owner only
- **Parameters**: `assessor: principal`
- **Description**: Deactivates an assessor, preventing new assessments
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-not-found`

**add-oracle**
- **Access**: Contract owner only
- **Parameters**: `oracle: principal`
- **Description**: Authorizes an oracle to submit updates
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

**remove-oracle**
- **Access**: Contract owner only
- **Parameters**: `oracle: principal`
- **Description**: Revokes oracle authorization
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

**update-baselines**
- **Access**: Contract owner only
- **Parameters**: `accuracy: uint`, `fairness: uint`, `dispute-rate: uint`
- **Description**: Updates the oracle baseline metrics for industry comparison
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-invalid-value`

#### Assessment and Dispute Functions

**record-assessment**
- **Access**: Contract owner or authorized oracle
- **Parameters**: `assessor: principal`, `claim-amount: uint`, `approved-amount: uint`
- **Description**: Records a new claim assessment
- **Returns**: `(ok claim-id)` - the unique claim ID
- **Errors**: `err-unauthorized`, `err-assessor-not-registered`, `err-invalid-value`

**record-dispute**
- **Access**: Contract owner or authorized oracle
- **Parameters**: `assessor: principal`, `claim-id: uint`
- **Description**: Marks a claim assessment as disputed
- **Returns**: `(ok true)` on success
- **Errors**: `err-unauthorized`, `err-not-found`, `err-already-exists`

**resolve-dispute**
- **Access**: Contract owner or authorized oracle
- **Parameters**: `assessor: principal`, `claim-id: uint`, `favorable-to-claimant: bool`, `accuracy-rating: uint`
- **Description**: Resolves a dispute with outcome and accuracy rating
- **Returns**: `(ok true)` on success
- **Errors**: `err-unauthorized`, `err-not-found`, `err-invalid-value`, `err-already-exists`

**update-metrics**
- **Access**: Contract owner or authorized oracle
- **Parameters**: `assessor: principal`, `accuracy-score: uint`, `dispute-rate: uint`, `fairness-score: uint`
- **Description**: Updates calculated performance metrics for an assessor
- **Returns**: `(ok true)` on success
- **Errors**: `err-unauthorized`, `err-not-found`, `err-invalid-value`

### Read-Only Functions

**get-assessor**
- **Parameters**: `assessor: principal`
- **Returns**: Assessor profile or none
- **Description**: Retrieves assessor registration data

**get-assessor-metrics**
- **Parameters**: `assessor: principal`
- **Returns**: Assessor metrics or none
- **Description**: Retrieves performance metrics for an assessor

**get-claim-assessment**
- **Parameters**: `assessor: principal`, `claim-id: uint`
- **Returns**: Claim assessment details or none
- **Description**: Retrieves specific claim assessment data

**get-assessor-claim-count**
- **Parameters**: `assessor: principal`
- **Returns**: `(ok uint)` - total number of claims assessed
- **Description**: Returns the total claim count for an assessor

**is-in-good-standing**
- **Parameters**: `assessor: principal`
- **Returns**: `(ok bool)` - true if all metrics meet minimum thresholds
- **Description**: Checks if assessor meets minimum performance standards

**compare-to-baseline**
- **Parameters**: `assessor: principal`
- **Returns**: Comparison report with deltas and boolean indicators
- **Description**: Compares assessor metrics to oracle baselines

**get-oracle-baselines**
- **Parameters**: None
- **Returns**: Current oracle baseline values
- **Description**: Retrieves the current industry baseline metrics

**get-total-assessors**
- **Parameters**: None
- **Returns**: `(ok uint)` - total registered assessors
- **Description**: Returns the total number of registered assessors

**is-oracle-authorized**
- **Parameters**: `oracle: principal`
- **Returns**: `bool` - true if oracle is authorized
- **Description**: Checks oracle authorization status

**get-assessor-report**
- **Parameters**: `assessor: principal`
- **Returns**: Comprehensive report including profile, metrics, and comparisons
- **Description**: Generates a complete performance report for an assessor

### Error Codes

- **u100** (`err-owner-only`): Action requires contract owner privileges
- **u101** (`err-not-found`): Requested entity not found
- **u102** (`err-already-exists`): Entity already exists (duplicate)
- **u103** (`err-invalid-value`): Invalid parameter value
- **u104** (`err-unauthorized`): Caller lacks required authorization
- **u105** (`err-assessor-not-registered`): Assessor not registered in system

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify the contract on the Stacks Explorer

### Post-Deployment Steps

1. **Add Authorized Oracles**: Call `add-oracle` for each trusted oracle address
2. **Register Initial Assessors**: Use `register-assessor` for existing assessors
3. **Set Baseline Metrics**: Update `oracle-baseline-*` values if needed using `update-baselines`
4. **Document Contract Address**: Record the deployed contract address for integration

### Integration Checklist

- [ ] Deploy contract to target network
- [ ] Authorize oracle addresses
- [ ] Register initial assessors
- [ ] Configure baseline metrics
- [ ] Test read-only functions
- [ ] Test assessment recording
- [ ] Test dispute workflow
- [ ] Verify access controls
- [ ] Set up monitoring/alerts
- [ ] Document API endpoints for off-chain integration

## Security Considerations

### Access Control

- **Owner Privileges**: Only the contract owner can register assessors, add/remove oracles, and update baselines
- **Oracle Authorization**: Assessment recording and metric updates require owner or authorized oracle status
- **Immutable Assessments**: Once recorded, assessment data cannot be deleted, only updated through official dispute resolution

### Best Practices

1. **Oracle Management**:
   - Only authorize trusted, verified oracle addresses
   - Regularly audit oracle activity
   - Implement multi-signature oracle consensus off-chain before submitting updates

2. **Assessor Validation**:
   - Verify assessor identity before registration
   - Monitor for unusual patterns in assessor metrics
   - Deactivate assessors showing suspicious activity

3. **Metric Integrity**:
   - Ensure accurate-rating values are properly validated (0-10000 range)
   - Verify approved amounts never exceed claim amounts
   - Cross-reference on-chain data with off-chain records

4. **Dispute Resolution**:
   - Implement clear dispute resolution procedures off-chain
   - Ensure impartial review of disputed claims
   - Document resolution rationale for transparency

### Known Limitations

- **No Metric Calculation On-Chain**: Metrics must be calculated off-chain by oracles and submitted via `update-metrics`
- **No Time-Based Metric Decay**: Historical poor performance affects scores indefinitely unless manually recalculated
- **Single Owner Model**: Contract uses single-owner pattern; consider multi-sig for production
- **No Emergency Pause**: Contract lacks emergency pause functionality

### Audit Recommendations

Before production deployment, consider:

1. Professional smart contract security audit
2. Formal verification of critical functions
3. Penetration testing of oracle integration points
4. Review of economic incentives and game theory
5. Load testing with realistic transaction volumes

## Use Cases

### Insurance Companies

- Monitor claim assessor performance across portfolios
- Identify top-performing assessors for premium cases
- Detect patterns of unfair or inaccurate assessments
- Demonstrate regulatory compliance through transparent metrics

### Regulatory Bodies

- Audit assessor performance across multiple insurers
- Identify industry-wide trends in claim handling
- Enforce minimum performance standards
- Investigate consumer complaints with on-chain evidence

### Consumers and Claimants

- Research assessor track records before claim assignment
- Verify fair treatment based on historical data
- Support dispute claims with on-chain performance evidence
- Compare individual assessor performance to industry baselines

### Assessment Firms

- Demonstrate assessor quality to potential clients
- Track internal performance metrics transparently
- Identify training needs based on accuracy and fairness scores
- Build reputation through verified on-chain performance

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project is licensed under the MIT License. See the LICENSE file for details.

## Support

For questions, issues, or feature requests:

- Open an issue on the GitHub repository
- Review existing documentation in the `/docs` directory
- Contact the development team

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for decentralized reputation tracking in the insurance industry.
