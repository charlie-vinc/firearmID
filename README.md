# firearmID

A cryptographically secure, on-chain registry for firearm ownership tokens built on the Stacks blockchain, providing transparent compliance and regulatory verification.

## Overview

firearmID is a Clarity smart contract that establishes a decentralized, immutable registry for firearm ownership. The system leverages blockchain technology to create a transparent and auditable chain of custody for firearms, facilitating compliance with regulatory requirements while maintaining data integrity through cryptographic verification.

## Features

- **NFT-Based Ownership**: Each firearm is represented as a unique non-fungible token (NFT) with a distinct token ID
- **Comprehensive Metadata Storage**: Records serial numbers, manufacturer details, model, caliber, and registration information
- **Transfer History Tracking**: Maintains a complete, immutable audit trail of all ownership transfers
- **Authorized Verifier System**: Enables designated entities (law enforcement, regulatory bodies) to verify registrations and transfers
- **Emergency Controls**: Registry pause functionality for critical situations
- **Metadata Updates**: Authorized verifiers can update firearm information while preserving registration history
- **Compliance-Ready**: Built-in verification mechanisms for regulatory compliance

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Token Standard**: Non-Fungible Token (NFT)
- **Network**: Compatible with Stacks mainnet and testnet

### Data Structures

**Firearm Metadata**
```clarity
{
  serial-number: (string-ascii 64),
  manufacturer: (string-ascii 64),
  model: (string-ascii 64),
  caliber: (string-ascii 32),
  registration-date: uint,
  registered-by: principal,
  verified: bool
}
```

**Transfer History**
```clarity
{
  from: principal,
  to: principal,
  timestamp: uint,
  verified-by: (optional principal)
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v18 or higher)
- [Stacks CLI](https://docs.stacks.co/build-apps/references/stacks-cli) (optional, for deployment)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/firearmID.git
cd firearmID
```

2. Install dependencies:
```bash
cd firearmID_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Initialize the Contract

```clarity
(contract-call? .firearmID initialize)
```

### Register a New Firearm

```clarity
(contract-call? .firearmID register-firearm
  "SN123456789"           ;; serial-number
  "Smith & Wesson"        ;; manufacturer
  "M&P 9 Shield"          ;; model
  "9mm"                   ;; caliber
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM) ;; owner principal
```

### Transfer Firearm Ownership

```clarity
(contract-call? .firearmID transfer-firearm
  u1                      ;; token-id
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG) ;; recipient principal
```

### Verify a Transfer

```clarity
(contract-call? .firearmID verify-transfer
  u1                      ;; token-id
  u0)                     ;; transfer-index
```

### Query Firearm Information

```clarity
;; Get firearm metadata
(contract-call? .firearmID get-firearm-metadata u1)

;; Get current owner
(contract-call? .firearmID get-firearm-owner u1)

;; Get transfer history
(contract-call? .firearmID get-transfer-record u1 u0)

;; Get transfer count
(contract-call? .firearmID get-transfer-count u1)
```

### Administrative Functions

```clarity
;; Add authorized verifier
(contract-call? .firearmID add-verifier
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Remove authorized verifier
(contract-call? .firearmID remove-verifier
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Pause registry (emergency)
(contract-call? .firearmID set-registry-paused true)

;; Unpause registry
(contract-call? .firearmID set-registry-paused false)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
Initializes the contract and sets the contract owner as the first authorized verifier.
- **Authorization**: Contract owner only
- **Returns**: `(response bool uint)`

#### `register-firearm`
Registers a new firearm in the system and mints an NFT to the designated owner.
- **Parameters**:
  - `serial-number` (string-ascii 64): Unique firearm serial number
  - `manufacturer` (string-ascii 64): Manufacturer name
  - `model` (string-ascii 64): Firearm model
  - `caliber` (string-ascii 32): Caliber/ammunition type
  - `owner` (principal): Address of the firearm owner
- **Authorization**: Contract owner or authorized verifiers
- **Returns**: `(response uint uint)` - Token ID on success

#### `transfer-firearm`
Transfers ownership of a firearm to a new owner and records the transfer history.
- **Parameters**:
  - `token-id` (uint): ID of the firearm token
  - `recipient` (principal): Address of the new owner
- **Authorization**: Current token owner
- **Returns**: `(response bool uint)`

#### `verify-transfer`
Marks a transfer as verified by an authorized entity for compliance purposes.
- **Parameters**:
  - `token-id` (uint): ID of the firearm token
  - `transfer-index` (uint): Index of the transfer to verify
- **Authorization**: Contract owner or authorized verifiers
- **Returns**: `(response bool uint)`

#### `add-verifier`
Adds a principal to the list of authorized verifiers.
- **Parameters**:
  - `verifier` (principal): Address to authorize
- **Authorization**: Contract owner only
- **Returns**: `(response bool uint)`

#### `remove-verifier`
Removes a principal from the list of authorized verifiers.
- **Parameters**:
  - `verifier` (principal): Address to deauthorize
- **Authorization**: Contract owner only
- **Returns**: `(response bool uint)`

#### `set-registry-paused`
Pauses or unpauses the registry for emergency situations.
- **Parameters**:
  - `paused` (bool): True to pause, false to unpause
- **Authorization**: Contract owner only
- **Returns**: `(response bool uint)`

#### `update-metadata`
Updates firearm metadata while preserving registration information.
- **Parameters**:
  - `token-id` (uint): ID of the firearm token
  - `serial-number` (string-ascii 64): Updated serial number
  - `manufacturer` (string-ascii 64): Updated manufacturer
  - `model` (string-ascii 64): Updated model
  - `caliber` (string-ascii 32): Updated caliber
- **Authorization**: Contract owner or authorized verifiers
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-firearm-metadata`
Retrieves comprehensive metadata for a firearm.
- **Parameters**: `token-id` (uint)
- **Returns**: `(optional metadata)`

#### `get-firearm-owner`
Returns the current owner of a firearm token.
- **Parameters**: `token-id` (uint)
- **Returns**: `(response (optional principal) uint)`

#### `get-transfer-record`
Retrieves a specific transfer record from the history.
- **Parameters**: `token-id` (uint), `transfer-index` (uint)
- **Returns**: `(optional transfer-record)`

#### `get-transfer-count`
Returns the total number of transfers for a firearm.
- **Parameters**: `token-id` (uint)
- **Returns**: `uint`

#### `is-authorized-verifier`
Checks if a principal is an authorized verifier.
- **Parameters**: `verifier` (principal)
- **Returns**: `bool`

#### `get-last-token-id`
Returns the ID of the most recently registered firearm.
- **Returns**: `(response uint uint)`

#### `is-registry-paused`
Checks if the registry is currently paused.
- **Returns**: `(response bool uint)`

#### `get-contract-owner`
Returns the contract owner address.
- **Returns**: `(response principal uint)`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action restricted to contract owner |
| u101 | `err-not-token-owner` | Caller is not the token owner |
| u102 | `err-token-exists` | Token already exists |
| u103 | `err-token-not-found` | Token does not exist |
| u104 | `err-not-authorized` | Caller is not authorized |
| u105 | `err-transfer-restricted` | Transfer is restricted |
| u106 | `err-invalid-data` | Invalid input data |

## Deployment Guide

### Deploy to Testnet

1. Configure your Clarinet settings:
```toml
# Clarinet.toml
[project]
name = "firearmID"

[contracts.firearmID]
path = "contracts/firearmID.clar"
```

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Deploy to Mainnet

1. Review and test thoroughly on testnet
2. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully
4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment

After deploying, you should:
1. Call `initialize` to set up the contract owner as the first authorized verifier
2. Add any additional authorized verifiers (law enforcement, regulatory bodies)
3. Test basic operations (register, transfer, query)
4. Document the deployed contract address

## Security Notes

### Access Control
- **Contract Owner**: Has supreme authority over the contract, can manage verifiers and pause the registry
- **Authorized Verifiers**: Can register firearms, verify transfers, and update metadata
- **Token Owners**: Can only transfer their own firearms

### Best Practices
1. **Authorized Verifiers**: Only add trusted entities with proper vetting procedures
2. **Registry Pause**: Use the pause function only for emergency situations
3. **Metadata Validation**: All registration data is validated for non-empty strings
4. **Transfer Verification**: Important transfers should be verified by authorized entities
5. **Private Keys**: Secure storage of keys for authorized verifier accounts is critical

### Audit Considerations
- Review all authorized verifier additions
- Monitor transfer patterns for anomalies
- Regular verification of high-value or suspicious transfers
- Periodic review of the complete transfer history

### Known Limitations
- Once registered, firearms cannot be deleted from the registry (by design)
- Serial numbers are not automatically verified for uniqueness
- No built-in mechanism for lost/destroyed firearms
- Transfer history is append-only and cannot be modified

## Development

### Project Structure
```
firearmID/
├── firearmID_contract/
│   ├── contracts/
│   │   └── firearmID.clar          # Main contract
│   ├── tests/                      # Unit tests
│   ├── package.json
│   └── tsconfig.json
└── README.md
```

### Testing
The project uses Vitest with Clarinet SDK for testing:
- Run all tests: `npm test`
- Generate coverage report: `npm run test:report`
- Watch mode: `npm run test:watch`

### Contributing
Contributions are welcome. Please:
1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

ISC

## Disclaimer

This smart contract is provided as-is for educational and development purposes. Users should:
- Conduct thorough security audits before production use
- Ensure compliance with local, state, and federal regulations
- Consult legal counsel regarding firearm registry requirements
- Implement additional security measures as needed for production environments

The developers are not responsible for any misuse or regulatory non-compliance related to this software.

## Support

For issues, questions, or contributions, please open an issue on the GitHub repository.

## Acknowledgments

Built with:
- [Stacks Blockchain](https://www.stacks.co/)
- [Clarity Language](https://clarity-lang.org/)
- [Clarinet](https://github.com/hirosystems/clarinet)
