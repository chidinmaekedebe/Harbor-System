# Maritime Port Operations Management System Contract

## Overview

A comprehensive blockchain-based smart contract platform for managing maritime port operations built on the Stacks blockchain using Clarity. This system provides end-to-end port management capabilities including berth allocation, vessel registration, cargo manifest tracking, booking reservations, and role-based access control with complete audit trails for regulatory compliance.

## Features

### Core Functionality

**Berth Management**
- Register and manage port berth infrastructure with detailed specifications
- Track berth availability, capacity, and operational status
- Allocate and deallocate berths to vessels
- Support for maintenance status and emergency releases
- Configurable hourly docking fees

**Vessel Management**
- Complete vessel registration with IMO numbers and specifications
- Track vessel dimensions, tonnage, and classification
- Monitor vessel operational status (docked, anchored, departed)
- Maintain arrival and departure timestamps
- Owner-based vessel access control

**Cargo Operations**
- Comprehensive cargo manifest creation and tracking
- Multi-stage cargo handling workflow (pending, loading, loaded, unloading, unloaded, cleared)
- Customs clearance integration
- Insurance value declarations
- Special handling instructions support
- Shipper and consignee tracking

**Booking System**
- Time-slot based berth reservations
- Automated fee calculation based on duration and berth rates
- Booking lifecycle management (pending, confirmed, active, completed, cancelled)
- Special requirements accommodation
- Validation of booking timeframes

**Access Control**
- Role-based port authority system
- Tiered permission levels
- Owner and authority-based administrative functions
- Authority activation/deactivation controls

**Audit Trail**
- Comprehensive operation logging
- Immutable audit records for all system operations
- Regulatory compliance support
- Timestamp tracking for all activities

## Architecture

### Data Structures

**Berth Records**
- Unique identifier, name, and classification
- Capacity limits and operational status
- Physical specifications (length, width, water depth)
- Fee structure and vessel assignments
- Creation and modification timestamps

**Vessel Records**
- Unique identifier and IMO number
- Owner principal and classification
- Dimensions (length, beam, draft)
- Gross tonnage and operational status
- Berth assignments and arrival/departure tracking

**Cargo Records**
- Description and classification
- Weight and volume measurements
- Shipper and consignee principals
- Associated vessel and handling status
- Customs clearance and insurance information
- Storage location tracking

**Booking Records**
- Reserved berth and vessel identifiers
- Booking principal and time slot
- Calculated fees and booking status
- Special requirements and timestamps

**Authority Records**
- Principal address and assigned role
- Permission tier and activation status
- Assignment timestamp

**Audit Records**
- Operation type and affected entity
- Executing principal and description
- Execution timestamp

### Status Codes

**Berth Status**
- 1: Available
- 2: Occupied
- 3: Maintenance

**Vessel Status**
- 1: Docked
- 2: Anchored
- 3: Departed

**Cargo Status**
- 1: Pending
- 2: Loading
- 3: Loaded
- 4: Unloading
- 5: Unloaded
- 6: Cleared

**Booking Status**
- 1: Pending
- 2: Confirmed
- 3: Active
- 4: Completed
- 5: Cancelled

## Functions

### Administrative Functions

**Berth Operations**
- `register-new-berth`: Create new berth infrastructure with specifications
- `modify-berth-status`: Update berth operational status
- `allocate-berth-to-vessel`: Assign vessel to berth
- `deallocate-berth-from-vessel`: Release berth and mark vessel as departed
- `force-emergency-berth-release`: Emergency berth release (owner only)

**Vessel Operations**
- `register-new-vessel`: Register vessel with complete specifications
- `modify-vessel-status`: Update vessel operational status

**Cargo Operations**
- `register-new-cargo`: Create cargo manifest entry
- `modify-cargo-status`: Update cargo handling status
- `approve-customs-clearance`: Mark cargo as customs cleared

**Booking Operations**
- `create-new-booking`: Create berth reservation
- `modify-booking-status`: Update booking lifecycle status

**Authority Management**
- `grant-port-authority`: Assign authority credentials
- `revoke-port-authority`: Remove authority credentials
- `toggle-authority-activation`: Enable/disable authority access

**Port Configuration**
- `configure-port-operations`: Set global operational status
- `initiate-emergency-shutdown`: Emergency shutdown of all operations
- `restore-normal-operations`: Resume normal operations

### Read-Only Functions

**Information Retrieval**
- `get-berth-information`: Retrieve complete berth details
- `get-vessel-information`: Retrieve complete vessel details
- `get-cargo-information`: Retrieve complete cargo details
- `get-booking-information`: Retrieve complete booking details
- `get-authority-information`: Retrieve authority credentials
- `get-audit-trail-entry`: Retrieve specific audit entry

**Status Checks**
- `get-port-statistics`: Comprehensive port metrics and counters
- `check-berth-availability`: Verify berth availability
- `verify-principal-authorization`: Check administrative authorization
- `get-berth-occupancy-details`: Berth occupancy and assignment info
- `get-vessel-location-details`: Vessel location and berth assignment
- `get-cargo-summary`: Cargo handling status summary

## Operational Limits

- Maximum berth capacity: 10,000 units
- Booking duration: 1-168 hours
- Maximum docking fee: 1,000,000 units
- Maximum dimensions: 50,000 meters
- Maximum cargo weight: 1,000,000,000 kg
- Maximum cargo volume: 10,000,000 cubic meters
- Maximum insurance coverage: 1,000,000,000,000 units

## Error Codes

- 100: Unauthorized access
- 101: Berth not found
- 102: Berth occupied
- 103: Berth vacant
- 104: Invalid vessel
- 105: Vessel already exists
- 106: Vessel not found
- 107: Cargo not found
- 108: Cargo already exists
- 109: Invalid status code
- 110: Berth already exists
- 111: Capacity exceeded
- 112: Invalid timeframe
- 113: Booking not found
- 114: Booking already exists
- 115: Invalid booking status
- 116: Invalid parameter
- 117: Invalid dimension
- 118: Invalid fee
- 119: Invalid weight
- 120: Invalid volume
- 121: Authority already exists
- 122: Authority not found

## Access Control

**Owner Permissions**
- All administrative functions
- Authority management
- Emergency operations
- Port configuration

**Authority Permissions**
- Berth management
- Vessel operations (administrative)
- Cargo approval
- Booking management

**Vessel Owner Permissions**
- Own vessel status updates
- Cargo registration
- Booking creation

**Public Permissions**
- Vessel registration
- Read-only information retrieval

## Security Features

- Role-based access control with hierarchical permissions
- Principal validation for sensitive operations
- Comprehensive input validation on all parameters
- Immutable audit trail for compliance
- Emergency shutdown capabilities
- Protection against invalid state transitions

## Compliance and Auditing

All operations are logged in the audit trail with:
- Operation type and timestamp
- Affected entity and entity type
- Executing principal
- Detailed operation description

This provides complete traceability for regulatory compliance and operational transparency.

## Usage Example

1. Owner registers berths with specifications
2. Vessel owners register their vessels
3. Booking is created for specific berth and time slot
4. Authority approves and confirms booking
5. Vessel arrives and berth is allocated
6. Cargo is registered and tracked through handling stages
7. Customs clearance is approved
8. Vessel departs and berth is deallocated
9. Booking is marked as completed