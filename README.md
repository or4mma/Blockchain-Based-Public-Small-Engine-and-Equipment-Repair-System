# Blockchain-Based Public Small Engine and Equipment Repair System

A decentralized system for managing small engine and equipment repair services using Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides a comprehensive solution for managing:
- Small engine repair licensing and permits
- Equipment rental coordination
- Parts availability tracking
- Seasonal service scheduling
- Safety training compliance

## Smart Contracts

### 1. Repair Licensing Contract (`repair-licensing.clar`)
Issues and manages permits for lawn mower, chainsaw, and generator repair services.

**Features:**
- License registration and renewal
- Service type authorization
- License status tracking
- Fee management

### 2. Equipment Rental Contract (`equipment-rental.clar`)
Manages rental of construction and landscaping equipment.

**Features:**
- Equipment registration
- Rental booking system
- Availability tracking
- Rental history

### 3. Parts Tracking Contract (`parts-tracking.clar`)
Monitors inventory of replacement parts for small engines and equipment.

**Features:**
- Parts inventory management
- Stock level monitoring
- Supplier tracking
- Reorder notifications

### 4. Seasonal Scheduling Contract (`seasonal-scheduling.clar`)
Coordinates pre-season maintenance for lawn care and snow removal equipment.

**Features:**
- Seasonal service scheduling
- Maintenance reminders
- Service history tracking
- Peak season management

### 5. Safety Compliance Contract (`safety-compliance.clar`)
Ensures repair technicians follow safety protocols for dangerous equipment.

**Features:**
- Safety certification tracking
- Training record management
- Compliance monitoring
- Incident reporting

## Data Types

### License Types
- \`lawn-mower\`: Lawn mower repair services
- \`chainsaw\`: Chainsaw repair and maintenance
- \`generator\`: Generator repair and servicing
- \`general\`: General small engine repair

### Equipment Categories
- \`construction\`: Construction equipment
- \`landscaping\`: Landscaping tools and equipment
- \`seasonal\`: Seasonal equipment (snow blowers, etc.)

### Safety Levels
- \`basic\`: Basic safety training
- \`advanced\`: Advanced safety protocols
- \`hazmat\`: Hazardous materials handling

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation

1. Clone the repository
2. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

3. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

4. Deploy contracts:
   \`\`\`bash
   clarinet deploy
   \`\`\`

## Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
npm run test
\`\`\`

Tests cover:
- Contract deployment
- Function calls and responses
- Error handling
- Edge cases
- Integration scenarios

## Usage Examples

### Registering a Repair License
\`\`\`clarity
(contract-call? .repair-licensing register-license "lawn-mower" u1000000)
\`\`\`

### Booking Equipment Rental
\`\`\`clarity
(contract-call? .equipment-rental book-equipment u1 u7 u500000)
\`\`\`

### Adding Parts to Inventory
\`\`\`clarity
(contract-call? .parts-tracking add-parts "spark-plug" u100 u50000)
\`\`\`

## Error Codes

- \`ERR-NOT-AUTHORIZED\` (u100): Caller not authorized
- \`ERR-INVALID-INPUT\` (u101): Invalid input parameters
- \`ERR-NOT-FOUND\` (u102): Resource not found
- \`ERR-ALREADY-EXISTS\` (u103): Resource already exists
- \`ERR-INSUFFICIENT-FUNDS\` (u104): Insufficient payment
- \`ERR-EXPIRED\` (u105): License or booking expired
- \`ERR-UNAVAILABLE\` (u106): Equipment unavailable
- \`ERR-LOW-STOCK\` (u107): Parts stock too low

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## License

MIT License - see LICENSE file for details
