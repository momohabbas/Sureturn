# Sureturn Smart Contract

A guaranteed return investment smart contract built on the Stacks blockchain using Clarity language. Sureturn allows users to deposit STX tokens and receive predetermined returns after a specified maturity period.

## Overview

Sureturn is a decentralized investment platform that provides guaranteed returns on STX deposits. The contract implements a time-locked deposit system where users can deposit STX tokens and withdraw them with predetermined returns after a maturity period.

### Key Benefits

- **Guaranteed Returns**: Fixed return rates ensure predictable investment outcomes
- **Transparent**: All operations are on-chain and publicly verifiable
- **Secure**: Built with comprehensive security measures and error handling
- **Flexible**: Owner-configurable parameters for return rates and maturity periods
- **Gas Efficient**: Optimized Clarity code for minimal transaction costs

## Features

### Core Functionality

- **Deposit System**: Users can deposit STX tokens with unique deposit IDs
- **Guaranteed Returns**: Predetermined return rates (default 10%)
- **Time-Locked Withdrawals**: Deposits mature after a specified period (default 24 hours)
- **Multi-Deposit Support**: Users can have multiple active deposits
- **Withdrawal Protection**: Prevents double withdrawals and premature access

### Administrative Features

- **Return Rate Management**: Owner can adjust return rates (0-100%)
- **Maturity Period Control**: Configurable maturity periods
- **Contract Pause/Unpause**: Emergency controls for contract operations
- **Fund Management**: Owner can fund contract for payouts
- **Emergency Withdrawals**: Admin emergency access for contract funds

### Analytics & Monitoring

- **Contract Statistics**: Total deposits, payouts, and configuration data
- **Deposit Tracking**: Individual deposit status and maturity information
- **User Analytics**: Deposit counts and history per user

## Contract Architecture

### Data Structures

```clarity
;; Deposit Information
{
  amount: uint,           // Original deposit amount
  deposit-block: uint,    // Block when deposit was made
  maturity-block: uint,   // Block when withdrawal becomes available
  withdrawn: bool,        // Withdrawal status
  return-amount: uint     // Total amount including returns
}
```

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR_UNAUTHORIZED | Caller lacks required permissions |
| u101 | ERR_INSUFFICIENT_BALANCE | Insufficient STX balance |
| u102 | ERR_INVALID_AMOUNT | Invalid amount parameter |
| u103 | ERR_DEPOSIT_NOT_FOUND | Deposit record not found |
| u104 | ERR_DEPOSIT_NOT_MATURE | Deposit hasn't reached maturity |
| u105 | ERR_ALREADY_WITHDRAWN | Deposit already withdrawn |
| u106 | ERR_CONTRACT_PAUSED | Contract operations paused |

## Installation & Deployment

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- [Stacks CLI](https://docs.stacks.co/stacks-cli)
- Node.js and npm (for testing)

### Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd sureturn-contract
   ```

2. **Initialize Clarinet project**
   ```bash
   clarinet new sureturn
   cd sureturn
   ```

3. **Add the contract**
   ```bash
   # Copy the contract code to contracts/sureturn.clar
   cp ../sureturn.clar contracts/
   ```

4. **Configure Clarinet.toml**
   ```toml
   [contracts.sureturn]
   path = "contracts/sureturn.clar"
   ```

### Deployment

#### Testnet Deployment
```bash
clarinet deploy --testnet
```

#### Mainnet Deployment
```bash
clarinet deploy --mainnet
```

## Usage Guide

### For Users

#### Making a Deposit

1. **Check contract status**
   ```clarity
   (contract-call? .sureturn get-contract-stats)
   ```

2. **Make a deposit**
   ```clarity
   (contract-call? .sureturn make-deposit u1000000) ;; Deposit 1 STX
   ```

3. **Check deposit status**
   ```clarity
   (contract-call? .sureturn get-deposit tx-sender u1)
   ```

#### Withdrawing Returns

1. **Check if deposit is mature**
   ```clarity
   (contract-call? .sureturn is-deposit-mature tx-sender u1)
   ```

2. **Withdraw matured deposit**
   ```clarity
   (contract-call? .sureturn withdraw-deposit u1)
   ```

### For Contract Owners

#### Setting Return Rate
```clarity
(contract-call? .sureturn set-return-rate u15) ;; Set to 15%
```

#### Adjusting Maturity Period
```clarity
(contract-call? .sureturn set-maturity-period u288) ;; ~48 hours
```

#### Pausing Contract
```clarity
(contract-call? .sureturn pause-contract)
```

#### Funding Contract
```clarity
(contract-call? .sureturn fund-contract u10000000) ;; Fund with 10 STX
```

## API Reference

### Read-Only Functions

#### `get-deposit(depositor: principal, deposit-id: uint)`
Returns deposit information for a specific user and deposit ID.

**Returns**: `(optional deposit-info)`

#### `get-user-deposit-count(user: principal)`
Returns the total number of deposits made by a user.

**Returns**: `uint`

#### `get-contract-stats()`
Returns comprehensive contract statistics.

**Returns**: 
```clarity
{
  total-deposits: uint,
  total-payouts: uint,
  return-rate: uint,
  maturity-period: uint,
  contract-paused: bool
}
```

#### `get-return-rate()`
Returns the current return rate percentage.

**Returns**: `uint`

#### `get-maturity-period()`
Returns the current maturity period in blocks.

**Returns**: `uint`

#### `is-deposit-mature(depositor: principal, deposit-id: uint)`
Checks if a deposit has reached maturity.

**Returns**: `bool`

#### `calculate-deposit-return(amount: uint)`
Calculates the total return amount for a given deposit.

**Returns**: `uint`

### Public Functions

#### `make-deposit(amount: uint)`
Creates a new deposit with the specified STX amount.

**Parameters**:
- `amount`: STX amount in microSTX (1 STX = 1,000,000 microSTX)

**Returns**: `(response uint uint)` - Deposit ID on success

#### `withdraw-deposit(deposit-id: uint)`
Withdraws a matured deposit with returns.

**Parameters**:
- `deposit-id`: The ID of the deposit to withdraw

**Returns**: `(response uint uint)` - Return amount on success

### Admin Functions

#### `set-return-rate(new-rate: uint)`
Updates the return rate (owner only).

**Parameters**:
- `new-rate`: New return rate percentage (0-100)

#### `set-maturity-period(new-period: uint)`
Updates the maturity period (owner only).

**Parameters**:
- `new-period`: New maturity period in blocks

#### `pause-contract()` / `unpause-contract()`
Pauses or unpauses contract operations (owner only).

#### `fund-contract(amount: uint)`
Adds STX to contract for payouts (owner only).

#### `emergency-withdraw(amount: uint)`
Emergency withdrawal of contract funds (owner only).

## Security Considerations

### Smart Contract Security

1. **Access Control**: Admin functions are restricted to contract owner
2. **Reentrancy Protection**: State changes occur before external calls
3. **Integer Overflow**: Clarity provides built-in overflow protection
4. **Balance Validation**: All transfers include balance checks
5. **Double Spending**: Withdrawal flags prevent multiple withdrawals

### Operational Security

1. **Owner Key Management**: Secure storage of owner private keys
2. **Parameter Validation**: All inputs are validated before processing
3. **Emergency Controls**: Pause mechanism for emergency situations
4. **Fund Management**: Regular monitoring of contract balance vs. obligations

### Risk Factors

1. **Smart Contract Risk**: Code vulnerabilities or logic errors
2. **Economic Risk**: Insufficient contract funding for payouts
3. **Regulatory Risk**: Compliance with applicable financial regulations
4. **Technical Risk**: Stacks blockchain or infrastructure issues

## Testing

### Unit Testing

Run the test suite using Clarinet:

```bash
clarinet test
```

### Integration Testing

Test contract interactions:

```bash
clarinet console
```

Example test scenarios:
1. Normal deposit and withdrawal flow
2. Multiple deposits per user
3. Premature withdrawal attempts
4. Admin function access control
5. Contract pause/unpause functionality

### Test Coverage

Key test cases to verify:
- [ ] Successful deposits with various amounts
- [ ] Withdrawal restrictions before maturity
- [ ] Correct return calculations
- [ ] Admin-only function restrictions
- [ ] Contract pause/unpause behavior
- [ ] Edge cases and error conditions

## Example Usage Scenarios

### Scenario 1: Basic Investment Flow

```clarity
;; User deposits 5 STX
(contract-call? .sureturn make-deposit u5000000)

;; Wait for maturity period (144 blocks)
;; Check if mature
(contract-call? .sureturn is-deposit-mature tx-sender u1)

;; Withdraw with 10% return (5.5 STX total)
(contract-call? .sureturn withdraw-deposit u1)
```

### Scenario 2: Multiple Deposits

```clarity
;; Make multiple deposits
(contract-call? .sureturn make-deposit u2000000) ;; Deposit ID 1
(contract-call? .sureturn make-deposit u3000000) ;; Deposit ID 2
(contract-call? .sureturn make-deposit u1000000) ;; Deposit ID 3

;; Check total deposits for user
(contract-call? .sureturn get-user-deposit-count tx-sender)

;; Withdraw each deposit when mature
(contract-call? .sureturn withdraw-deposit u1)
(contract-call? .sureturn withdraw-deposit u2)
(contract-call? .sureturn withdraw-deposit u3)
```

### Scenario 3: Admin Configuration

```clarity
;; Increase return rate to 20%
(contract-call? .sureturn set-return-rate u20)

;; Extend maturity period to 48 hours
(contract-call? .sureturn set-maturity-period u288)

;; Fund contract for higher payouts
(contract-call? .sureturn fund-contract u100000000)
```

## Monitoring and Analytics

### Key Metrics to Track

1. **Total Volume**: Sum of all deposits and withdrawals
2. **Active Deposits**: Number of deposits awaiting maturity
3. **Return Distribution**: Analysis of payout amounts
4. **User Engagement**: Number of active users and repeat deposits
5. **Contract Health**: Balance ratio vs. outstanding obligations

### Dashboard Queries

```clarity
;; Get contract overview
(contract-call? .sureturn get-contract-stats)

;; Monitor user activity
(contract-call? .sureturn get-user-deposit-count 'SP...)

;; Check specific deposits
(contract-call? .sureturn get-deposit 'SP... u1)
```

## Troubleshooting

### Common Issues

1. **Insufficient Balance Error**
   - Ensure user has enough STX for deposit
   - Check contract has sufficient funds for withdrawals

2. **Deposit Not Found**
   - Verify correct depositor address and deposit ID
   - Check if deposit was actually created successfully

3. **Premature Withdrawal**
   - Confirm deposit has reached maturity block height
   - Use `is-deposit-mature` to check status

4. **Unauthorized Access**
   - Verify admin functions are called by contract owner
   - Check transaction sender matches owner address

### Support and Contact

For technical support, issues, or questions:
- Create an issue in the project repository
- Join the community Discord/Telegram
- Review the Stacks documentation

## Contributing

We welcome contributions to improve the Sureturn smart contract. Please follow these guidelines:

1. **Fork** the repository
2. **Create** a feature branch
3. **Write** comprehensive tests
4. **Submit** a pull request with detailed description

### Development Standards

- Follow Clarity best practices
- Include comprehensive error handling
- Add unit tests for new features
- Update documentation for API changes
- Maintain code formatting consistency