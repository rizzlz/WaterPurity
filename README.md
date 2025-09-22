# WaterPurity

WaterPurity is a comprehensive supply chain tracking smart contract built on the Stacks blockchain for water quality verification and source transparency. This Clarity-based smart contract enables end-to-end tracking of water sources, quality testing, and distribution processes to ensure water safety and supply chain integrity.

## Features

- **Water Source Registration**: Register and manage water sources with location and operator information
- **Source Certification**: Authorize and certify water sources through contract owner verification
- **Batch Tracking**: Create and track individual water batches with volume and source linkage
- **Quality Testing**: Record comprehensive water quality metrics including pH, bacteria count, and chemical levels
- **Supply Chain Transparency**: Full traceability from source to distribution
- **Role-Based Access Control**: Separate authorization for testers, operators, and contract owner
- **Quality Standards Enforcement**: Automated quality approval based on configurable thresholds
- **Distribution Tracking**: Record distributor information and distribution timestamps

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Testing Framework**: Vitest with Clarinet SDK

### Smart Contract Architecture

The contract consists of three main data structures:

1. **Water Sources**: Store source information, location, operator, and certification status
2. **Water Batches**: Track individual water batches with quality metrics and distribution data
3. **Quality Tests**: Detailed test results including bacteria count, chemical levels, and turbidity

### Quality Standards

- Quality scores range from 1-100
- Minimum passing score: 70
- pH levels stored with 2-decimal precision (multiplied by 100)
- Comprehensive testing includes bacteria count, chemical levels, and turbidity measurements

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd WaterPurity
```

2. Navigate to the contract directory:
```bash
cd WaterPurity_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Deploying the Contract

```bash
clarinet deploy --testnet
```

### Contract Interactions

#### 1. Register a Water Source

```clarity
(contract-call? .WaterPurity register-water-source
  "Mountain Spring Water"
  "Rocky Mountains, Colorado"
  'SP1EXAMPLE...)
```

#### 2. Certify a Water Source

```clarity
(contract-call? .WaterPurity certify-water-source u1)
```

#### 3. Create a Water Batch

```clarity
(contract-call? .WaterPurity create-water-batch u1 u1000) ;; source-id: 1, volume: 1000L
```

#### 4. Record Quality Test

```clarity
(contract-call? .WaterPurity record-quality-test
  u1     ;; batch-id
  u85    ;; quality-score (1-100)
  u750   ;; ph-level (7.50 * 100)
  u5     ;; bacteria-count
  u2     ;; chemical-levels
  u1     ;; turbidity
)
```

#### 5. Record Distribution

```clarity
(contract-call? .WaterPurity record-distribution u1 'SP1DISTRIBUTOR...)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

- `register-water-source(name, location, operator)` - Register a new water source (Owner only)
- `certify-water-source(source-id)` - Certify a registered water source (Owner only)
- `authorize-tester(tester)` - Authorize a principal to conduct quality tests (Owner only)

#### Operational Functions

- `create-water-batch(source-id, volume)` - Create a new water batch (Operator or Owner)
- `record-quality-test(batch-id, quality-score, ph-level, bacteria-count, chemical-levels, turbidity)` - Record quality test results (Authorized testers or Owner)
- `record-distribution(batch-id, distributor)` - Record distribution information (Owner or original tester)

### Read-Only Functions

- `get-water-source(source-id)` - Retrieve water source information
- `get-water-batch(batch-id)` - Retrieve water batch information
- `get-quality-test(batch-id, test-id)` - Retrieve quality test results
- `is-authorized-tester(tester)` - Check if a principal is an authorized tester
- `is-authorized-operator(operator)` - Check if a principal is an authorized operator
- `get-next-source-id()` - Get the next available source ID
- `get-next-batch-id()` - Get the next available batch ID
- `is-quality-approved(batch-id)` - Check if a batch meets quality standards
- `get-supply-chain-info(batch-id)` - Get complete supply chain information for a batch

### Error Codes

- `u100` - ERR-NOT-AUTHORIZED: Caller not authorized for this operation
- `u101` - ERR-WATER-SOURCE-NOT-FOUND: Water source does not exist
- `u102` - ERR-INVALID-QUALITY-SCORE: Quality score must be between 1-100
- `u103` - ERR-BATCH-NOT-FOUND: Water batch does not exist
- `u104` - ERR-ALREADY-EXISTS: Resource already exists

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Setup

1. Authorize initial testers using `authorize-tester`
2. Register initial water sources using `register-water-source`
3. Certify trusted sources using `certify-water-source`

## Development

### Running Tests

```bash
npm test                    # Run all tests
npm run test:report        # Run tests with coverage and cost analysis
npm run test:watch         # Watch mode for development
```

### Testing Framework

The project uses Vitest with the Clarinet SDK for comprehensive testing:

- Unit tests for all contract functions
- Integration tests for complete workflows
- Cost analysis for gas optimization
- Coverage reporting

## Security Notes

### Access Control

- **Contract Owner**: Has administrative privileges including source registration, certification, and tester authorization
- **Authorized Operators**: Can create water batches for their assigned sources
- **Authorized Testers**: Can record quality test results for any batch
- **Public Read Access**: All supply chain data is publicly readable for transparency

### Best Practices

1. **Source Verification**: Always verify water source credentials before certification
2. **Tester Authorization**: Only authorize qualified and trusted testing laboratories
3. **Quality Standards**: Maintain strict quality thresholds (current: 70/100 minimum)
4. **Data Integrity**: Ensure accurate recording of all measurements and timestamps
5. **Regular Audits**: Periodically review authorized testers and operators

### Known Limitations

- Test results are immutable once recorded
- Only one test result per batch is currently supported
- pH levels limited to 2-decimal precision
- Contract owner has significant control privileges

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests for new features
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

This project is licensed under the ISC License.

---

**Version**: 1.0.0
**Last Updated**: 2024
**Blockchain**: Stacks
**Language**: Clarity 2.0