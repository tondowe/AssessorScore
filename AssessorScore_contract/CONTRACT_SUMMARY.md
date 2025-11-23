# AssessorScore Smart Contract

## Overview
The AssessorScore contract is an insurance claim assessor reputation oracle that tracks assessment accuracy, dispute rates, and settlement fairness with baseline comparisons.

## Key Features

### 1. Assessor Management
- Register new assessors (owner only)
- Deactivate assessors (owner only)
- Track registration date and total claims assessed
- Active/inactive status tracking

### 2. Performance Metrics (scored out of 10,000 for precision)
- **Accuracy Score**: Measures how accurate assessments are
- **Dispute Rate**: Percentage of claims that are disputed
- **Fairness Score**: Settlement fairness rating
- Tracks total disputes, resolved disputes, and favorable resolutions

### 3. Oracle System
- Authorized oracles can submit data updates
- Contract owner can add/remove oracles
- Oracle baseline comparisons:
  - Default accuracy baseline: 85% (8500/10000)
  - Default fairness baseline: 80% (8000/10000)
  - Default dispute rate baseline: 15% (1500/10000)

### 4. Claim Assessment Tracking
- Record individual claim assessments
- Track claim amounts and approved amounts
- Dispute recording and resolution
- Accuracy ratings post-resolution

### 5. Good Standing Requirements
- Minimum accuracy score: 70% (7000/10000)
- Minimum fairness score: 70% (7000/10000)
- Maximum dispute rate: 30% (3000/10000)

## Public Functions

### Admin Functions (Owner Only)
- `register-assessor`: Register a new assessor
- `deactivate-assessor`: Deactivate an existing assessor
- `add-oracle`: Authorize an oracle
- `remove-oracle`: Remove oracle authorization
- `update-baselines`: Update oracle baseline metrics

### Oracle/Owner Functions
- `record-assessment`: Record a new claim assessment
- `record-dispute`: Mark an assessment as disputed
- `resolve-dispute`: Resolve a dispute with outcome
- `update-metrics`: Update assessor performance metrics

## Read-Only Functions
- `get-assessor`: Get assessor profile
- `get-assessor-metrics`: Get performance metrics
- `get-claim-assessment`: Get specific claim details
- `get-assessor-claim-count`: Get total claims by assessor
- `is-in-good-standing`: Check if assessor meets minimum standards
- `compare-to-baseline`: Compare assessor to oracle baselines
- `get-oracle-baselines`: Get current baseline values
- `get-total-assessors`: Get total registered assessors
- `is-oracle-authorized`: Check if address is authorized oracle
- `get-assessor-report`: Get comprehensive assessor report

## Error Codes
- `u100`: Owner only operation
- `u101`: Not found
- `u102`: Already exists
- `u103`: Invalid value
- `u104`: Unauthorized
- `u105`: Assessor not registered

## Compilation Status
✅ Contract compiles successfully with Clarity 3
⚠️ 14 warnings about unchecked data (expected and acceptable with authorization checks)

## Next Steps
1. Write TypeScript unit tests using Clarinet JS SDK
2. Test all public functions
3. Deploy to testnet for integration testing
4. Set up oracle data feeds
