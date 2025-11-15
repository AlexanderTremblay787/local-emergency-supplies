# Local Emergency Supplies Platform

A blockchain-based emergency supply management platform built on Stacks that coordinates community disaster preparedness through supply sharing and emergency resource distribution.

## Overview

The Local Emergency Supplies Platform facilitates community disaster preparedness by enabling transparent tracking of emergency supplies, coordinating distribution during crises, and managing preparedness education programs. The platform ensures accountable resource allocation and efficient emergency response coordination.

## Features

### Supply Inventory Management
- Emergency supply registration and tracking
- Storage location coordination
- Quantity and expiration monitoring
- Supply category management
- Real-time inventory updates

### Distribution Coordination
- Emergency distribution protocols
- Resource allocation systems
- Priority-based distribution
- Distribution point management
- Recipient tracking

### Disaster Preparedness
- Education and training programs
- Preparedness certification
- Emergency protocol documentation
- Community readiness assessment
- Drill and exercise coordination

### Emergency Communication
- Alert and notification systems
- Emergency coordination channels
- Status reporting
- Resource request management
- Community response coordination

## Smart Contracts

### emergency-supply-coordinator
The core contract manages all emergency operations including:
- Community emergency supply inventory and storage coordination
- Emergency distribution protocols and resource allocation
- Disaster preparedness education and training programs
- Emergency communication and coordination systems
- Supply donation and sharing management

## Technical Architecture

Built using:
- **Clarity** - Smart contract language for Stacks blockchain
- **Stacks Blockchain** - Layer-1 blockchain for Bitcoin
- **Clarinet** - Development environment and testing framework

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Stacks wallet

### Installation
```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd local-emergency-supplies

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing
```bash
# Run tests
clarinet test

# Interactive console
clarinet console
```

## Contract Functions

### Supply Management
- `register-supply` - Add emergency supplies to inventory
- `update-supply-quantity` - Modify supply quantities
- `track-expiration` - Monitor supply shelf life

### Distribution Functions
- `create-distribution-event` - Initialize emergency distribution
- `allocate-resources` - Assign supplies to recipients
- `record-distribution` - Track distribution completion

### Preparedness Functions
- `create-training-program` - Set up education initiatives
- `register-participant` - Enroll in preparedness programs
- `issue-certification` - Award preparedness certificates

### Communication Functions
- `send-alert` - Broadcast emergency notifications
- `submit-request` - Request emergency resources
- `update-status` - Report emergency status

## Use Cases

1. **Community Preparedness**: Coordinate disaster readiness programs
2. **Emergency Response**: Manage crisis supply distribution
3. **Resource Sharing**: Enable community supply pooling
4. **Training**: Facilitate preparedness education
5. **Crisis Communication**: Coordinate emergency response

## Security

- Smart contracts validated for security
- Principal-based authentication
- Distribution verification
- Transparent supply tracking
- Accountable resource allocation

## Contributing

Contributions are welcome! Please follow standard GitHub workflow:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Submit a pull request

## License

MIT License

## Contact

For questions and support, please open an issue in the GitHub repository.

## Acknowledgments

Built to strengthen community resilience and emergency preparedness through blockchain technology.
