# CoffChain - Tokenized Coffee Origin Registry

## Overview

CoffChain is a blockchain-based system that provides complete traceability of coffee beans from farm to café. This decentralized platform enables transparent tracking of coffee's journey through the supply chain, ensuring authenticity, quality, and fair trade practices while building trust between producers, roasters, and consumers.

## Core Concepts

### ☕ Farm-to-Cup Traceability
- Complete coffee bean lifecycle tracking from cultivation to consumption
- Immutable records of origin, processing, and distribution
- Quality assurance and authenticity verification
- Direct connection between farmers and consumers

### 🌱 Origin Authentication
- Verified farm registrations with geographic coordinates
- Soil conditions, altitude, and climate data recording
- Harvest dates and processing methods documentation
- Certification tracking (organic, fair trade, etc.)

### 📦 Supply Chain Transparency
- Multi-stage tracking through processing, roasting, and distribution
- Real-time location updates and custody transfers
- Quality assessments at each supply chain stage
- Batch management and inventory tracking

## Smart Contract Architecture

### 1. Origin Registry Contract (`origin-registry.clar`)
The foundation contract that handles:
- **Farm Registration**: Verified coffee farm onboarding and certification
- **Bean Origin Tracking**: Detailed coffee variety and terroir information
- **Harvest Management**: Seasonal harvest recording and batch creation
- **Quality Certification**: Standards compliance and quality assessments

### 2. Supply Chain Contract (`supply-chain.clar`)
Specialized contract for supply chain management:
- **Batch Tracking**: Coffee batch movement through supply chain stages
- **Custody Transfers**: Secure ownership changes between supply chain actors
- **Processing Records**: Roasting, grinding, and packaging documentation
- **Final Distribution**: Café and retail endpoint tracking

## Key Features

### Farm and Origin Management
- **Verified Farms**: Authenticated coffee farms with geographic verification
- **Bean Varieties**: Detailed tracking of coffee species and cultivars
- **Terroir Documentation**: Soil, climate, and growing condition records
- **Harvest Tracking**: Seasonal production and quality metrics

### Supply Chain Stages
- **Green Beans**: Raw coffee bean tracking from harvest to export
- **Processing**: Washing, drying, and milling operation records
- **Roasting**: Roasting profiles, dates, and quality assessments
- **Distribution**: Café delivery and retail availability tracking

### Quality and Certification
- **Cupping Scores**: Professional coffee quality evaluations
- **Certifications**: Organic, Fair Trade, and specialty certifications
- **Testing Results**: Moisture content, defect rates, and chemical analysis
- **Traceability Reports**: Complete farm-to-cup journey documentation

## Contract Functions

### Origin Registry Functions
- `register-farm()`: Add new verified coffee farms to the registry
- `register-bean-variety()`: Document coffee varieties and characteristics
- `record-harvest()`: Log harvest data and create new batches
- `certify-quality()`: Record quality assessments and certifications
- `get-farm-info()`: Retrieve comprehensive farm information

### Supply Chain Functions
- `create-batch()`: Initialize new coffee batch for tracking
- `transfer-custody()`: Transfer batch ownership between supply chain actors
- `record-processing()`: Document processing steps and transformations
- `update-location()`: Track geographic movement of coffee batches
- `get-batch-history()`: Retrieve complete batch journey history

## Technical Implementation

### Data Structures
- **Farm Registry**: Farm profiles, certifications, and production data
- **Bean Varieties**: Coffee species, cultivars, and characteristic profiles
- **Harvest Batches**: Production lots with origin and quality data
- **Supply Chain Events**: Processing, transfers, and location updates
- **Quality Records**: Assessments, certifications, and testing results

### Blockchain Features
- **Immutable Records**: Permanent documentation of all supply chain events
- **Cryptographic Verification**: Secure authentication of all participants
- **Timestamp Accuracy**: Precise timing of all supply chain activities
- **Transparent Auditing**: Public verification of coffee origin claims

## Use Cases

### Coffee Farmers
- Register farms and document growing conditions
- Create harvest batches and track production
- Receive fair compensation through transparent pricing
- Build reputation through quality certifications

### Coffee Roasters
- Source coffee with verified origin and quality data
- Track green bean inventory and processing
- Document roasting profiles and quality control
- Provide transparency to downstream customers

### Coffee Shops and Retailers
- Verify coffee authenticity and origin claims
- Access complete supply chain documentation
- Provide customers with detailed coffee stories
- Support sustainable and ethical sourcing practices

### Coffee Consumers
- Trace coffee origin back to specific farms
- Verify organic and fair trade certifications
- Support farmers through transparent supply chains
- Make informed purchasing decisions

## Coffee Journey Stages

### Stage 1: Farm Origin
- **Cultivation**: Growing conditions, farming practices, and care
- **Harvesting**: Picking methods, timing, and initial processing
- **Initial Processing**: Washing, drying, and preparation for export
- **Farm Quality Control**: Initial cupping and defect assessment

### Stage 2: Green Bean Trading
- **Export Preparation**: Sorting, grading, and packaging for shipment
- **International Transport**: Shipping documentation and logistics
- **Import and Warehousing**: Receiving, storage, and inventory management
- **Pre-roast Quality Check**: Final assessment before roasting

### Stage 3: Roasting and Processing
- **Roast Profiling**: Temperature curves, timing, and roast development
- **Quality Assessment**: Post-roast cupping and sensory evaluation
- **Packaging**: Bagging, labeling, and preparation for distribution
- **Batch Documentation**: Roast date, profile, and quality metrics

### Stage 4: Distribution and Retail
- **Wholesale Distribution**: Delivery to cafés and retail partners
- **Café Preparation**: Grinding, brewing, and service preparation
- **Consumer Purchase**: Final sale and consumption tracking
- **Feedback Collection**: Quality reviews and consumer satisfaction

## Quality Standards

### Specialty Coffee Association (SCA) Standards
- Cupping score tracking (80+ for specialty grade)
- Defect rate monitoring and classification
- Moisture content and water activity measurements
- Bean size and uniformity assessments

### Certification Programs
- **Organic Certification**: Chemical-free farming verification
- **Fair Trade**: Ethical labor and pricing standards
- **Rainforest Alliance**: Environmental sustainability practices
- **Bird Friendly**: Shade-grown and habitat conservation

### Quality Metrics
- **Physical Quality**: Bean size, color uniformity, defect rates
- **Sensory Quality**: Aroma, flavor, acidity, body, and finish
- **Processing Quality**: Moisture content, water activity, and stability
- **Packaging Quality**: Freshness preservation and contamination prevention

## Economic Benefits

### For Farmers
- Direct market access and fair pricing
- Premium payments for quality and certifications
- Reduced dependency on intermediaries
- Brand building and reputation development

### For Supply Chain
- Reduced fraud and quality disputes
- Streamlined documentation and compliance
- Enhanced customer trust and loyalty
- Premium pricing for traceable products

### For Consumers
- Confidence in origin and quality claims
- Support for sustainable farming practices
- Connection to coffee farming communities
- Enhanced coffee experience and appreciation

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for testing
- Coffee industry knowledge helpful

### Installation
1. Clone this repository
2. Navigate to the project directory
3. Run `clarinet check` to validate contracts
4. Use `clarinet test` to run the test suite

### Basic Usage

#### For Coffee Farms
1. Register your farm with location and certification details
2. Document your coffee varieties and growing conditions
3. Record harvest data and create traceable batches
4. Maintain quality records and certifications

#### For Supply Chain Actors
1. Register as a processor, roaster, or distributor
2. Receive coffee batches and update custody records
3. Document processing steps and quality assessments
4. Transfer custody to next supply chain stage

#### For Consumers and Retailers
1. Look up coffee batch information using product codes
2. Verify origin claims and certification status
3. Access complete farm-to-cup journey documentation
4. Support sustainable and ethical coffee sourcing

## Sustainability Impact

### Environmental Benefits
- Promotes sustainable farming practices
- Encourages shade-grown and organic cultivation
- Reduces packaging waste through accurate tracking
- Supports reforestation and habitat conservation

### Social Impact
- Ensures fair compensation for coffee farmers
- Promotes ethical labor practices throughout supply chain
- Builds direct relationships between producers and consumers
- Supports rural community development

### Economic Sustainability
- Creates premium markets for quality coffee
- Reduces price volatility through transparent pricing
- Enables direct trade relationships
- Supports small-scale farmer livelihoods

## Technical Specifications

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Data Storage**: On-chain immutable records
- **Geographic Tracking**: GPS coordinate integration
- **Quality Standards**: SCA and international certification compliance

## Future Enhancements

### Advanced Features
- IoT sensor integration for real-time monitoring
- AI-powered quality prediction and optimization
- Carbon footprint tracking and offset programs
- Dynamic pricing based on quality and certifications

### Platform Integration
- E-commerce marketplace integration
- Mobile app for farmers and consumers
- API development for third-party applications
- Integration with existing coffee trading platforms

## Contributing

This is an open-source project. Contributions are welcome through:
- Smart contract improvements and optimizations
- Integration with coffee industry standards
- User interface and experience enhancements
- Documentation and educational content

## License

MIT License - see LICENSE file for details

---

*CoffChain: Connecting coffee lovers to the source, one bean at a time*

## Contact

For more information about implementing CoffChain in your coffee supply chain:
- **GitHub**: [Repository Link]
- **Email**: info@coffchain.org
- **Twitter**: @CoffChain
- **Discord**: [Community Server]

---

*Supporting sustainable coffee through blockchain transparency*