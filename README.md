# AI Model IP Registry

A decentralized intellectual property registry smart contract for artificial intelligence model architectures and training methods on the Stacks blockchain. This contract enables developers and researchers to register, manage, and transfer ownership of their AI innovations in a transparent and immutable manner.

## Overview

The AI Model IP Registry provides a secure and verifiable system for registering AI-related intellectual property, including model architectures and training methodologies. Each registration is permanently recorded on the blockchain with cryptographic hash verification to prevent duplicates and establish clear ownership provenance.

## Features

- **Decentralized IP Registration**: Register AI model architectures and training methods with immutable blockchain records
- **Hash-Based Verification**: SHA-256 hash storage ensures the integrity and uniqueness of registered models
- **Ownership Management**: Transfer ownership of registered IP with complete audit trail
- **Duplicate Prevention**: Automatic detection and rejection of duplicate registrations based on content hash
- **Owner Indexing**: Efficient lookup of models by owner address
- **Transfer History**: Complete historical record of all ownership transfers for each model
- **Model Status Control**: Activate or deactivate model registrations while maintaining ownership
- **Read-Only Queries**: Comprehensive public read functions for transparency and verification

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 2)
- **Epoch**: 2.5
- **Contract Name**: ai-model

### Data Structures

**AI Model Registry Entry**:
- `model-id`: Unique identifier (uint)
- `owner`: Principal address of the IP owner
- `model-name`: ASCII string (max 100 characters)
- `model-type`: "architecture" or "training-method" (max 50 characters)
- `description`: UTF-8 string (max 500 characters)
- `hash`: SHA-256 hash of model documentation (64 characters)
- `registration-block`: Block height at registration time
- `is-active`: Boolean status flag

**Transfer History Entry**:
- `from`: Previous owner principal
- `to`: New owner principal
- `transfer-block`: Block height at transfer time

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Model not found
- `u102`: Model already exists (duplicate hash)
- `u103`: Unauthorized operation
- `u104`: Invalid input parameters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v1.0.0 or higher)
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ai-model
```

2. Navigate to the contract directory:
```bash
cd ai-model_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a New AI Model

```clarity
(contract-call? .ai-model register-model
  "TransformerV2"
  "architecture"
  u"A novel transformer architecture with improved attention mechanisms and reduced computational complexity"
  "a3f5b9c7d2e1f8a6b4c9d7e2f1a8b5c3d9e6f2a7b4c1d8e5f3a9b6c2d7e4f1a8"
)
```

### Transfer Model Ownership

```clarity
(contract-call? .ai-model transfer-model
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
```

### Update Model Description

```clarity
(contract-call? .ai-model update-description
  u1
  u"Updated description with additional performance metrics and benchmarks"
)
```

### Query Model Details

```clarity
(contract-call? .ai-model get-model u1)
```

### Check Model by Hash

```clarity
(contract-call? .ai-model get-model-by-hash
  "a3f5b9c7d2e1f8a6b4c9d7e2f1a8b5c3d9e6f2a7b4c1d8e5f3a9b6c2d7e4f1a8"
)
```

### Verify Ownership

```clarity
(contract-call? .ai-model is-model-owner
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u1
)
```

### View Transfer History

```clarity
(contract-call? .ai-model get-transfer u1 u1)
```

## Contract Functions Documentation

### Public Functions

#### `register-model`
Registers a new AI model or training method in the IP registry.

**Parameters**:
- `model-name` (string-ascii 100): Name of the AI model
- `model-type` (string-ascii 50): Either "architecture" or "training-method"
- `description` (string-utf8 500): Detailed description of the model
- `hash` (string-ascii 64): SHA-256 hash of the model documentation

**Returns**: `(ok uint)` with the new model ID, or error code

**Validations**:
- Model name must not be empty
- Hash must not be empty
- Model type must be either "architecture" or "training-method"
- Hash must be unique (not previously registered)

#### `transfer-model`
Transfers ownership of a registered AI model to a new owner.

**Parameters**:
- `model-id` (uint): ID of the model to transfer
- `new-owner` (principal): Address of the new owner

**Returns**: `(ok true)` on success, or error code

**Authorization**: Only the current owner can transfer

#### `update-description`
Updates the description of a registered model.

**Parameters**:
- `model-id` (uint): ID of the model to update
- `new-description` (string-utf8 500): New description text

**Returns**: `(ok true)` on success, or error code

**Authorization**: Only the current owner can update

#### `deactivate-model`
Deactivates a model registration without deleting it.

**Parameters**:
- `model-id` (uint): ID of the model to deactivate

**Returns**: `(ok true)` on success, or error code

**Authorization**: Only the current owner can deactivate

#### `reactivate-model`
Reactivates a previously deactivated model.

**Parameters**:
- `model-id` (uint): ID of the model to reactivate

**Returns**: `(ok true)` on success, or error code

**Authorization**: Only the current owner can reactivate

### Read-Only Functions

#### `get-model`
Retrieves complete details for a registered model.

**Parameters**: `model-id` (uint)

**Returns**: `(ok (optional model-data))`

#### `get-model-by-hash`
Finds a model ID by its content hash.

**Parameters**: `hash` (string-ascii 64)

**Returns**: `(ok (optional {model-id: uint}))`

#### `is-model-owner`
Checks if a principal owns a specific model.

**Parameters**:
- `owner` (principal)
- `model-id` (uint)

**Returns**: `(ok bool)`

#### `get-total-models`
Returns the total number of registered models.

**Returns**: `(ok uint)`

#### `owner-has-model`
Verifies if an owner has a specific model in their index.

**Parameters**:
- `owner` (principal)
- `model-id` (uint)

**Returns**: `(ok bool)`

#### `get-transfer`
Retrieves transfer history for a specific transfer event.

**Parameters**:
- `model-id` (uint)
- `transfer-id` (uint)

**Returns**: `(ok (optional transfer-data))`

#### `get-transfer-count`
Gets the total number of transfers for a model.

**Parameters**: `model-id` (uint)

**Returns**: `(ok (optional {count: uint}))`

#### `get-contract-owner`
Returns the principal address of the contract deployer.

**Returns**: `(ok principal)`

## Deployment Guide

### Deploy to Devnet

1. Start a local devnet:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deployments apply -p deployments/default.devnet-plan.yaml
```

### Deploy to Testnet

1. Configure your testnet settings in `settings/Testnet.toml`

2. Update deployment plan for testnet

3. Deploy:
```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml --network testnet
```

### Deploy to Mainnet

1. Ensure thorough testing on testnet

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Review and update deployment plan

4. Deploy:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml --network mainnet
```

**Important**: Always audit the contract and test extensively before mainnet deployment.

## Security Notes

### Best Practices

- **Hash Verification**: Always verify the SHA-256 hash of your model documentation matches the hash you register
- **Ownership Verification**: Confirm ownership before transferring models using `is-model-owner`
- **Immutability**: Model names, types, and hashes cannot be changed after registration
- **Private Key Security**: Protect your Stacks wallet private keys; they control your registered IP
- **Description Updates**: Only descriptions can be updated; use this feature carefully

### Security Considerations

- **No Centralized Control**: The contract has no admin functions to modify or delete registrations after deployment
- **Permanent Records**: All registrations and transfers are permanent and cannot be deleted
- **Owner Responsibility**: Only the current owner can transfer, update, or deactivate their models
- **Hash Uniqueness**: The contract prevents duplicate registrations based on hash, ensuring each documented model can only be registered once
- **Transfer Audit Trail**: Complete transfer history provides transparency and ownership provenance

### Known Limitations

- Model names and hashes cannot be modified after registration
- Deactivation does not delete the model from the registry
- No mechanism for dispute resolution or IP challenges
- Contract does not validate the actual content behind the hash
- Maximum string lengths are enforced (name: 100, type: 50, description: 500, hash: 64)

## Development

### Project Structure

```
ai-model/
├── ai-model_contract/
│   ├── contracts/
│   │   └── ai-model.clar          # Main contract
│   ├── settings/
│   │   ├── Devnet.toml             # Devnet configuration
│   │   ├── Testnet.toml            # Testnet configuration
│   │   └── Mainnet.toml            # Mainnet configuration
│   ├── Clarinet.toml               # Project configuration
│   ├── package.json                # Node dependencies
│   └── tsconfig.json               # TypeScript config
└── README.md                       # This file
```

### Testing

Create comprehensive tests for:
- Model registration with valid and invalid inputs
- Duplicate hash prevention
- Ownership transfers
- Description updates
- Activation/deactivation cycles
- Read-only function queries
- Error condition handling

### Contributing

Contributions are welcome. Please ensure:
- Code follows Clarity best practices
- All tests pass
- Documentation is updated
- Security implications are considered

## License

Please refer to the LICENSE file in the repository.

## Support

For issues, questions, or contributions, please open an issue in the project repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.
