# Emoji Design IP Registry

A decentralized intellectual property registry smart contract for emoji and digital icon designs built on the Stacks blockchain using Clarity.

## Overview

The Emoji Design contract provides creators with a secure, on-chain solution for registering, managing, and transferring ownership of emoji and digital icon design intellectual property. By leveraging blockchain technology, creators can establish immutable proof of authorship and maintain transparent ownership records for their digital designs.

## Features

- **IP Registration**: Register emoji and icon designs with metadata including name, description, IPFS hash, and license type
- **Ownership Management**: Transfer design ownership while preserving original creator attribution
- **Duplicate Prevention**: Automatic validation to prevent registration of duplicate designs using IPFS hash verification
- **Metadata Updates**: Creators can update design information including name, description, and license type
- **Design Status Control**: Creators can activate or deactivate designs as needed
- **Creator Attribution**: Permanent on-chain record of original creator, independent of ownership transfers
- **Multi-Index Queries**: Efficiently retrieve designs by ID, IPFS hash, creator, or current owner
- **License Flexibility**: Support for various license types (e.g., CC0, MIT, proprietary)

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Maximum Designs per User**: 100 designs per creator/owner
- **Name Length**: Up to 50 ASCII characters
- **Description Length**: Up to 500 UTF-8 characters
- **IPFS Hash Length**: Up to 100 ASCII characters
- **License Type Length**: Up to 20 ASCII characters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) v14+ (optional, for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd emoji-design
```

2. Navigate to the contract directory:
```bash
cd emoji-design_contract
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a New Design

```clarity
(contract-call? .emoji-design register-design
    "Smiling Cat"
    u"A cute smiling cat emoji with whiskers and bright eyes"
    "QmX7fK5hG3jN2pL9mR4sT6vW8yZ1aB3cD5eF7gH9iJ0kL2"
    "CC0")
```

**Returns**: `(ok u1)` - The design ID

### Transfer Design Ownership

```clarity
(contract-call? .emoji-design transfer-design
    u1
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)
```

**Returns**: `(ok true)`

### Update Design Metadata

```clarity
(contract-call? .emoji-design update-design
    u1
    "Happy Cat"
    u"An improved version - a very happy cat emoji with animated whiskers"
    "CC-BY-4.0")
```

**Returns**: `(ok true)`

### Query Design Information

```clarity
;; Get design by ID
(contract-call? .emoji-design get-design u1)

;; Get design by IPFS hash
(contract-call? .emoji-design get-design-by-ipfs "QmX7fK5hG3jN2pL9mR4sT6vW8yZ1aB3cD5eF7gH9iJ0kL2")

;; Get all designs by creator
(contract-call? .emoji-design get-creator-designs 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get total design count
(contract-call? .emoji-design get-design-count)

;; Check if design is active
(contract-call? .emoji-design is-design-active u1)
```

### Deactivate/Reactivate a Design

```clarity
;; Deactivate
(contract-call? .emoji-design deactivate-design u1)

;; Reactivate
(contract-call? .emoji-design reactivate-design u1)
```

## Contract Functions Documentation

### Public Functions

#### `register-design`
Registers a new emoji or icon design to the blockchain.

**Parameters**:
- `name` (string-ascii 50): Design name
- `description` (string-utf8 500): Design description
- `ipfs-hash` (string-ascii 100): IPFS content identifier
- `license-type` (string-ascii 20): License type (e.g., "CC0", "MIT", "proprietary")

**Returns**: `(ok uint)` - The newly created design ID

**Errors**:
- `u104`: Invalid input (empty name or IPFS hash)
- `u102`: IPFS hash already registered

**Access**: Any principal

---

#### `transfer-design`
Transfers ownership of a design to a new owner.

**Parameters**:
- `design-id` (uint): The ID of the design to transfer
- `new-owner` (principal): The address of the new owner

**Returns**: `(ok true)` on success

**Errors**:
- `u101`: Design not found
- `u103`: Unauthorized (caller is not current owner)
- `u104`: Invalid input (new owner same as current owner)

**Access**: Current design owner only

---

#### `update-design`
Updates the metadata of an existing design.

**Parameters**:
- `design-id` (uint): The ID of the design to update
- `name` (string-ascii 50): New design name
- `description` (string-utf8 500): New description
- `license-type` (string-ascii 20): New license type

**Returns**: `(ok true)` on success

**Errors**:
- `u101`: Design not found
- `u103`: Unauthorized (caller is not the creator)
- `u104`: Invalid input (empty name)

**Access**: Original creator only

**Note**: IPFS hash and creator cannot be changed

---

#### `deactivate-design`
Marks a design as inactive.

**Parameters**:
- `design-id` (uint): The ID of the design to deactivate

**Returns**: `(ok true)` on success

**Errors**:
- `u101`: Design not found
- `u103`: Unauthorized (caller is not the creator)

**Access**: Original creator only

---

#### `reactivate-design`
Marks an inactive design as active.

**Parameters**:
- `design-id` (uint): The ID of the design to reactivate

**Returns**: `(ok true)` on success

**Errors**:
- `u101`: Design not found
- `u103`: Unauthorized (caller is not the creator)

**Access**: Original creator only

---

### Read-Only Functions

#### `get-design`
Retrieves complete design information by ID.

**Parameters**: `design-id` (uint)

**Returns**: `(ok (optional design-data))`

---

#### `get-design-by-ipfs`
Retrieves design information by IPFS hash.

**Parameters**: `ipfs-hash` (string-ascii 100)

**Returns**: `(ok (optional design-data))`

---

#### `get-design-count`
Returns the total number of registered designs.

**Returns**: `(ok uint)`

---

#### `get-creator-designs`
Returns list of design IDs created by a specific principal.

**Parameters**: `creator` (principal)

**Returns**: `(ok (optional (list 100 uint)))`

---

#### `get-owner-designs`
Returns list of design IDs currently owned by a specific principal.

**Parameters**: `owner` (principal)

**Returns**: `(ok (optional (list 100 uint)))`

---

#### `design-exists`
Checks whether a design with the given ID exists.

**Parameters**: `design-id` (uint)

**Returns**: `(ok bool)`

---

#### `is-ipfs-registered`
Checks if an IPFS hash has already been registered.

**Parameters**: `ipfs-hash` (string-ascii 100)

**Returns**: `(ok bool)`

---

#### `get-design-creator`
Returns the original creator of a design.

**Parameters**: `design-id` (uint)

**Returns**: `(ok (optional principal))`

---

#### `get-design-owner`
Returns the current owner of a design.

**Parameters**: `design-id` (uint)

**Returns**: `(ok (optional principal))`

---

#### `is-design-active`
Checks if a design is currently active.

**Parameters**: `design-id` (uint)

**Returns**: `(ok bool)` or error if design not found

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Design not found |
| u102 | err-already-registered | IPFS hash already registered |
| u103 | err-unauthorized | Caller not authorized for this operation |
| u104 | err-invalid-input | Invalid input parameters |
| u105 | err-transfer-failed | Transfer operation failed |

## Deployment Guide

### Local Deployment (Clarinet)

1. Update the deployment plan in `deployments/default.devnet-plan.yaml`:
```yaml
---
plan:
  batches:
    - id: 0
      transactions:
        - contract-publish:
            contract-name: emoji-design
            expected-sender: ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
            cost: 5000
```

2. Deploy to local devnet:
```bash
clarinet integrate
```

### Testnet Deployment

1. Configure your testnet account in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Thoroughly audit the contract code
2. Complete comprehensive testing on testnet
3. Configure mainnet deployment settings
4. Deploy using:
```bash
clarinet deploy --mainnet
```

**Important**: Ensure you have sufficient STX for deployment fees.

## Security Notes

### Access Control
- **Creator Privileges**: Only the original creator can update metadata, activate, or deactivate designs
- **Owner Privileges**: Only the current owner can transfer ownership
- **Immutable Fields**: Creator address and IPFS hash cannot be modified after registration

### Design Considerations
- **IPFS Hash Uniqueness**: Each IPFS hash can only be registered once, preventing duplicate claims
- **Ownership History**: The original creator is permanently recorded, even after ownership transfers
- **List Limits**: Each user is limited to 100 designs to prevent unbounded data growth
- **Input Validation**: All inputs are validated for length and content requirements

### Best Practices
1. **Store Design Files Securely**: Upload design files to IPFS through trusted gateways
2. **Verify IPFS Hashes**: Always verify IPFS hash integrity before registration
3. **License Clarity**: Use standard license identifiers (e.g., CC0, CC-BY-4.0, MIT)
4. **Ownership Transfers**: Verify recipient address carefully before transferring ownership
5. **Metadata Accuracy**: Ensure descriptions accurately represent the design

### Known Limitations
- Maximum 100 designs per creator/owner (constrained by Clarity list size limits)
- No built-in royalty or revenue sharing mechanisms
- No mechanism to remove designs from owner/creator lists after transfer
- IPFS content availability depends on IPFS network (consider pinning services)

## Data Structure

Each registered design contains:

```clarity
{
    name: (string-ascii 50),           // Design name
    description: (string-utf8 500),    // Detailed description
    creator: principal,                 // Original creator (immutable)
    owner: principal,                   // Current owner (transferable)
    ipfs-hash: (string-ascii 100),     // IPFS content identifier (immutable)
    created-at: uint,                   // Block height at creation
    license-type: (string-ascii 20),   // License identifier
    is-active: bool                     // Active status flag
}
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This smart contract is provided as-is. Review the LICENSE file for details.

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Review existing documentation
- Check Clarity language documentation: https://docs.stacks.co/clarity

## Version History

- **v1.0.0**: Initial release with core IP registry functionality
  - Design registration with IPFS integration
  - Ownership transfer capabilities
  - Metadata management
  - Creator attribution system
  - Active/inactive status controls
