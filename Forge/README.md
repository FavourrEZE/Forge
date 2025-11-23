# Forge - Bitcoin-Powered Protocol for Decentralized Resource Distribution and Community Building

Forge is a decentralized resource allocation framework built on Stacks that enables communities to propose resource initiatives, engage in transparent decision-making, and execute collective resource distribution through immutable, Bitcoin-backed mechanisms.

## Overview

Forge leverages Stacks' Bitcoin-native architecture to create trustless resource allocation infrastructure for community-driven initiatives. Participants stake STX tokens to gain engagement influence, submit resource initiatives for community consideration, and collectively determine resource distribution through transparent engagement—all secured by Bitcoin finality.

## Features

**Stake-Based Engagement Influence**: Participants stake STX tokens to gain engagement influence proportional to their stake. One token equals one unit of engagement power on initiatives.

**Resource Initiative System**: Community members with sufficient stake (1M microSTX minimum) can submit resource initiatives with comprehensive description and classification for community engagement.

**Time-Bounded Allocation Periods**: Each initiative runs for approximately 7 days (~1008 blocks). Participants engage "endorse" or "reject" using their staked tokens. Results determined by majority consensus.

**Immutable Allocation Records**: All resource initiatives, engagements, and outcomes immutably recorded on the Stacks blockchain, ensuring transparency and preventing manipulation.

**Shared Resource Vault**: Community resource vaults accumulate and distribute funds based on approved initiatives, with all transactions permanently recorded on-chain.

**Flexible Participant Participation**: Participants maintain full control over their stakes, able to increase and decrease amounts based on involvement levels.

## Contract Functions

### Public Functions

`submit-resource-initiative (title description class)` - Submit a new resource initiative for community engagement. Requires minimum stake threshold.

`register-participant-stake (amount)` - Register STX tokens as stake to gain engagement influence and participation rights.

`engage-with-initiative (initiative-ref engagement-type)` - Engage "endorse" or "reject" on an active initiative.

`conclude-initiative-allocation (initiative-ref)` - Tally engagements and determine initiative outcome after allocation period expires.

`deregister-participant-stake (amount)` - Deregister staked STX tokens.

### Read-Only Functions

`get-initiative-details (initiative-ref)` - Retrieve initiative details and engagement totals.

`get-participant-engagement (initiative-ref participant)` - Check participant's engagement and stake used on an initiative.

`get-participant-stake (participant)` - View participant's staked tokens and participation history.

`get-total-staked` - View total STX staked in resource allocation.

`get-total-initiatives` - View total number of initiatives submitted.

## Getting Started

### Installation

1. Clone the repository:
```bash
git clone https://github.com/FavourrEZE/forge.git
cd forge
```

2. Install Stacks CLI:
```bash
brew install stacks-cli
```

3. Deploy the contract to Stacks testnet or mainnet.

### Basic Usage

**Step 1: Register Stake**
```
(contract-call? .forge register-participant-stake u1000000)
```

**Step 2: Submit Initiative**
```
(contract-call? .forge submit-resource-initiative 
  "Community Development Grant Program" 
  "Allocate resources to support grassroots community development projects" 
  "community-grant")
```

**Step 3: Engage**
```
(contract-call? .forge engage-with-initiative u0 "endorse")
```

**Step 4: Conclude**
```
(contract-call? .forge conclude-initiative-allocation u0)
```

## Architecture

**Smart Contract Foundation**: Resource allocation logic implemented in Clarity, enabling trustless initiative and engagement mechanics.

**Bitcoin Settlement Layer**: All resource decisions finalized on Stacks with Bitcoin-backed cryptographic assurance.

**Transparent Ledger**: Initiatives, engagements, and stakes permanently stored on-chain for complete auditability.

**Modular Components**: Clean separation of engagement, resource vault management, and stake tracking.

## Security Considerations

**Economic Barriers to Frivolous Initiatives**: Minimum stake requirement prevents spam and frivolous requests.

**Immutable Allocation Windows**: Fixed allocation periods prevent manipulation or surprise engagements.

**Complete Audit Trail**: All decisions permanently recorded, enabling full transparency and accountability.

**Access Control**: Only staking participants can engage or submit initiatives.

**Duplicate Engagement Prevention**: Engagement tracking prevents participants from engaging multiple times on single initiatives.

## Initiative Classes

**community-grant**: Community development and grassroots initiatives

**development-fund**: Technology and infrastructure development projects

**ecosystem-support**: Ecosystem growth and expansion initiatives

## Roadmap

- Engagement delegation and community representative systems
- Multi-signature approval for high-value initiatives
- Automated resource distribution and scheduling
- Bitcoin DeFi ecosystem integrations
- Community resource dashboard and portal
- Advanced engagement mechanisms (weighted voting, delegated engagement)

## Contributing

Contributions welcome! Submit issues and pull requests to enhance Forge.
