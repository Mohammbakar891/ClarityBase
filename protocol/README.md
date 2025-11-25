# ClarityBase

A decentralized database solution built on the Stacks blockchain, enabling developers to create, manage, and query structured data on-chain with built-in access control and schema management.

## Overview

ClarityBase provides a flexible, schema-based approach to storing structured data on the Stacks blockchain. It allows developers to define data schemas, create records, and manage permissions all within smart contracts, making it ideal for decentralized applications that require transparent and immutable data storage.

## Features

- **Schema Management**: Define custom data structures with typed fields
- **Record Management**: Create, read, and update records within schemas
- **Access Control**: Granular permissions system (read, write, admin)
- **Owner Control**: Schema owners have full control over their data structures
- **Active Status**: Toggle schema availability without losing data
- **Blockchain-Native**: All data stored immutably on the Stacks blockchain

## Smart Contract Architecture

### Data Structures

**Schemas**: Container for organizing related records
- Schema ID (auto-incremented)
- Name
- Owner (principal)
- Creation timestamp
- Active status

**Schema Fields**: Define the structure of records
- Field name
- Field type (string-ascii 20)
- Required flag
- Index position

**Records**: Individual data entries
- Unique record ID
- Owner (principal)
- JSON-encoded data (up to 1000 characters)
- Creation and update timestamps

**Permissions**: Access control per user per schema
- Read permission
- Write permission
- Admin permission

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js 16+ (for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone https://github.com/Mohammbakar891/ClarityBase.git
cd claritybase
```

2. Install dependencies:
```bash
clarinet install
```

3. Run tests:
```bash
clarinet test
```

4. Check contract:
```bash
clarinet check
```

## Usage

### Creating a Schema

```clarity
;; Create a new schema for storing user profiles
(contract-call? .claritybase create-schema "user-profiles")
;; Returns: (ok u1) - schema ID
```

### Adding Fields to Schema

```clarity
;; Add fields to define the structure
(contract-call? .claritybase add-schema-field u1 "username" "string" true u0)
(contract-call? .claritybase add-schema-field u1 "email" "string" true u1)
(contract-call? .claritybase add-schema-field u1 "bio" "string" false u2)
```

### Creating Records

```clarity
;; Create a new record (data should be JSON-encoded)
(contract-call? .claritybase create-record 
  u1 
  "user-001" 
  u"{\"username\":\"alice\",\"email\":\"alice@example.com\",\"bio\":\"Web3 developer\"}")
```

### Updating Records

```clarity
;; Update an existing record
(contract-call? .claritybase update-record 
  u1 
  "user-001" 
  u"{\"username\":\"alice\",\"email\":\"alice@example.com\",\"bio\":\"Senior Web3 developer\"}")
```

### Granting Permissions

```clarity
;; Grant write permissions to another user
(contract-call? .claritybase grant-permissions 
  u1 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  true  ;; can-read
  true  ;; can-write
  false ;; can-admin
)
```

### Querying Data

```clarity
;; Get schema information
(contract-call? .claritybase get-schema u1)

;; Get a specific record
(contract-call? .claritybase get-record u1 "user-001")

;; Check user permissions
(contract-call? .claritybase get-user-permissions u1 tx-sender)
```

## API Reference

### Read-Only Functions

- `get-schema(schema-id)` - Retrieve schema metadata
- `get-schema-field(schema-id, field-name)` - Get field definition
- `get-record(schema-id, record-id)` - Retrieve a record
- `get-user-permissions(schema-id, user)` - Check user permissions
- `get-schema-counter()` - Get total number of schemas
- `has-write-permission(schema-id, user)` - Check if user can write

### Public Functions

- `create-schema(name)` - Create a new schema
- `add-schema-field(schema-id, field-name, field-type, required, index)` - Add field to schema
- `create-record(schema-id, record-id, data)` - Create new record
- `update-record(schema-id, record-id, data)` - Update existing record
- `grant-permissions(schema-id, user, can-read, can-write, can-admin)` - Manage access
- `toggle-schema-status(schema-id)` - Enable/disable schema

## Error Codes

- `u100` - Owner only operation
- `u101` - Resource not found
- `u102` - Resource already exists
- `u103` - Unauthorized access
- `u104` - Invalid schema (inactive)

## Development

### Project Structure

```
claritybase/
├── contracts/
│   └── claritybase.clar
├── tests/
│   └── claritybase_test.ts
├── Clarinet.toml
└── README.md
```

## Use Cases

- **Decentralized Identity**: Store user profiles and credentials
- **Content Management**: Manage articles, posts, and media metadata
- **Supply Chain**: Track product information and provenance
- **Voting Systems**: Store proposals and voting records
- **NFT Metadata**: Manage extended NFT attributes
- **Data Marketplaces**: Catalog and organize data products

## Security Considerations

- All data is publicly readable on the blockchain
- Sensitive data should be encrypted off-chain before storage
- Permission checks are enforced at the contract level
- Schema owners have ultimate control over their schemas
- Maximum data size per record is 1000 UTF-8 characters