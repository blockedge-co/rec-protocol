# REC Token System: How It Works and Usage Guide

## System Overview

The REC (Renewable Energy Certificate) Token system is designed for trading and offsetting carbon from renewable energy sources. It features a complex yet efficient management structure.

## System Architecture

### 1. Project Token (ERC20) - Project-Level Token
- **Each project** has separate ERC20 tokens **by vintage year**
- Example: Bac Ha Hydropower Project
  - Year 2022: BACHES30001-22
  - Year 2023: BACHES30001-23
  - Year 2024: BACHES30001-24

### 2. BatchCERT (ERC721) - Batch-Level Certificate
- **Single contract** supporting all projects and years
- NFT storing certificate data for each batch
- Used for minting Project Tokens

### 3. REC Pool Token (ERC20) - Trading Token
- **Single token** aggregated from all projects and years
- Used for trading on exchanges
- Obtained by depositing Project Tokens into the pool

## System Workflow

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   REC Project   │    │   BatchCERT     │    │ Project Token   │
│ (Real Energy)   │───▶│    (ERC721)     │───▶│    (ERC20)      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                                       │
                                                       ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Offsetting    │◀───│   REC Pool      │◀───│   REC Token     │
│   (Offset)      │    │   (Burn)        │    │   (Exchange)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## Detailed Workflow

### Phase 1: Certificate Issuance and Carbon Unit Creation

#### Step 1: Project Registration
When renewable energy projects (such as hydropower plants, solar farms) actually generate electricity, the system will:
- Create ERC20 tokens and record project data on the blockchain
- Token names will be project codes and production year (e.g., BACHES30001-22 for year 2022)
- Prepare for certificate issuance

#### Step 2: Certificate and Carbon Unit Issuance
After verification and certification of electricity production, the system will:
- Issue tamper-proof digital certificates (ERC721)
- Create carbon units (tokens) based on electricity production volume (Mint ERC20 tokens)

**Results:**
- Digital certificates verifying clean energy production
- Carbon units that can be used for offsetting or trading
- Verifiable and transparent data

### Phase 2: Pool Entry for Trading

#### Step 3: Depositing Project Tokens into Pool
```
Project Token (BACHES30001-22) ──┐
Project Token (SOLAR001-23)   ───┼──▶ REC Pool ──▶ REC Token
Project Token (WIND002-24)    ───┘
```

**Process:**
1. Project Token holders deposit tokens into the pool
2. Pool receives Project Tokens and issues REC Tokens
3. REC Tokens can be traded on exchanges

### Phase 3: Exchange Trading

#### Step 4: REC Token Trading
- REC Tokens are traded on exchanges
- Prices are determined by market forces
- Buyers receive REC Tokens for offsetting purposes

### Phase 4: Carbon Offsetting

#### Step 5: Burning REC Tokens for Offsetting
```
REC Token ──▶ Pool (Burn) ──▶ Project Token ──▶ Offsetting Complete
```

**Process:**
1. Those seeking to offset bring REC Tokens to burn in the pool
2. Pool burns REC Tokens and returns Project Tokens proportionally
3. Project Tokens are burned for actual offsetting
4. Receive carbon offset certificates

## Real-World Usage Example

### Scenario: Company A needs to offset 500 tCO2

#### Step 1: Purchase REC Tokens
```
Company A ──▶ Exchange ──▶ Buy 500 REC Tokens
```

#### Step 2: Use for Offsetting
```
500 REC Tokens ──▶ Pool ──▶ Burn ──▶ Receive Project Tokens back
```

#### Step 3: Offsetting Complete
```
Project Token ──▶ Burn ──▶ Offset Certificate ──▶ Company A
```

## System Benefits

### 1. Transparency
- All transactions recorded on blockchain
- Every step is verifiable
- Tamper-proof system

### 2. Flexibility
- Separate tokens by vintage year
- Supports multiple projects
- Easy trading capabilities

### 3. Efficiency
- Pool aggregates tokens from multiple projects
- Increases market liquidity
- Reduces transaction costs

### 4. Good Governance
- Separate management by vintage year
- Track each batch certificate
- Prevents double spending

## Summary

This REC Token system provides a balance between management complexity and ease of use, with clearly separated responsibilities for each component:

- **Project Token**: Manages REC at project and year level
- **BatchCERT**: Manages certificates and minting
- **REC Pool**: Aggregates tokens for trading
- **REC Token**: Token for trading and offsetting

This system makes carbon credit trading more efficient and transparent, ready to support the growth of the carbon market in the future.