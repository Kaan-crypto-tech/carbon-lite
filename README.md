
# CarbonLite

## Overview

CarbonLite is a mobile application designed to help individuals understand, monitor, and reduce their personal carbon footprint through scientifically grounded calculations, consumption analysis, and personalized recommendations.

The project aims to bridge the gap between environmental awareness and meaningful behavioral change by transforming everyday consumption data into understandable environmental insights and actionable recommendations.

CarbonLite also incorporates a scientific research component intended for the TÜBİTAK 2204-D research project competition.

## Problem Statement

Individuals often lack accessible and reliable tools to understand the environmental impact of their daily activities.

Existing carbon footprint calculators frequently provide generalized estimates without sufficiently considering individual consumption patterns, behavioral differences, or regional conditions.

CarbonLite aims to address these limitations through a more transparent, personalized, and data-driven approach.

## Project Objectives

- Estimate individual carbon footprints using scientifically supported methodologies.
- Increase awareness of the environmental impact of daily activities.
- Identify major sources of individual greenhouse gas emissions.
- Provide practical and personalized emission reduction recommendations.
- Help users monitor their environmental impact over time.
- Investigate the effectiveness of personalized recommendations in encouraging sustainable behavior.

## Target Audience

CarbonLite is intended for individuals interested in understanding and reducing their environmental impact, with an initial focus on students and young adults.

## Planned Features

### Carbon Footprint Assessment

Users will complete structured questionnaires regarding their lifestyle, consumption habits, and daily activities.

The collected information will be used to estimate greenhouse gas emissions expressed in kilograms of carbon dioxide equivalent (kg CO2e).

### Consumption Categories

The application is planned to cover the following categories:

| Category | Scope |
|---|---|
| Food | Dietary habits, food quantities, purchasing habits, and food waste |
| Transportation | Travel distances, transportation methods, and vehicle usage |
| Energy | Household electricity, heating, and fuel consumption |
| Water | Personal and household water consumption |
| Waste | Waste generation, disposal, and recycling habits |
| Clothing | Clothing purchases, usage, and consumption habits |
| Digital | Device usage and digital activities where reliable estimation is possible |

The initial implementation may prioritize selected categories depending on scientific data availability and MVP requirements.

### Carbon Footprint Dashboard

Users will be able to visualize:

- Estimated total carbon footprint.
- Emissions by consumption category.
- Major emission sources.
- Historical emission trends.
- Changes in consumption habits.
- Progress toward personal sustainability goals.

### Personalized Recommendation System

CarbonLite will analyze individual consumption patterns to generate relevant and actionable recommendations.

Recommendations should consider:

- Estimated emission reduction potential.
- Individual consumption patterns.
- Practical feasibility.
- User preferences and constraints.
- Reliability of the underlying scientific evidence.

Recommendations must not rely on fabricated environmental statistics or unsupported assumptions.

### Machine Learning

Machine learning is a planned component of CarbonLite.

Its potential applications include:

- Consumption pattern recognition.
- User behavior analysis.
- Recommendation personalization.
- Prediction of future consumption patterns.
- Identification of effective emission reduction strategies.

Machine learning will only be introduced when sufficient and appropriate data becomes available.

Initial implementations should prioritize transparent calculation methods and rule-based recommendation systems.

Machine learning models must be evaluated against appropriate baseline methods.

## Scientific Methodology

CarbonLite aims to use scientifically supported emission factors and transparent calculation methodologies.

Carbon footprint estimates will generally follow the principle:

    Emissions = Activity Data × Emission Factor

Emission factors should include relevant metadata, such as:

- Source and reference.
- Publication year.
- Measurement unit.
- Geographical applicability.
- System boundaries.
- Uncertainty and limitations.

The calculation engine must distinguish measured information from estimated information.

Regional differences, incomplete user responses, uncertainty, and potential double counting should be considered during methodology development.

Unsupported emission factors must not be presented as scientifically validated values.

Detailed calculation methodologies will be documented separately.

## Research Component

CarbonLite is intended to support a scientific investigation into personalized carbon footprint assessment and sustainable behavior.

Potential research areas include:

- The effectiveness of personalized environmental recommendations.
- Changes in environmental awareness.
- Changes in consumption behavior.
- Differences between generalized and personalized recommendations.
- The potential contribution of machine learning to recommendation effectiveness.

The final research question, hypotheses, experimental design, evaluation metrics, and statistical methods have not yet been finalized.

Research involving human participants must follow applicable ethical requirements, institutional permissions, and informed consent procedures.

## Privacy and Data Protection

CarbonLite should follow privacy-by-design principles.

Core principles include:

- Collect only necessary user information.
- Clearly explain the purpose of data collection.
- Separate research participation from ordinary application usage.
- Obtain appropriate consent before collecting research data.
- Protect personal information.
- Implement appropriate access control mechanisms.
- Support applicable data access and deletion rights.
- Minimize identifiable information in research datasets.
- Never expose credentials or sensitive information in the source code.

Research data must be handled according to applicable legal and ethical requirements.

## Proposed Technology Stack

| Component | Technology |
|---|---|
| Mobile application | Flutter |
| Programming language | Dart |
| Backend | Python and FastAPI |
| Database | PostgreSQL through Supabase |
| Authentication | Supabase Auth |
| Machine learning | Python and Scikit-learn |
| Backend testing | Pytest |
| Frontend testing | Flutter Test |
| Version control | Git and GitHub |
| Development environment | VS Code and Linux |

The technology stack is subject to review during architecture planning.

## Development Roadmap

### Phase 0 — Development Environment

- Configure the Flutter development environment.
- Install Android development tools.
- Verify Flutter and Dart installations.
- Verify Android APK compilation.

Status: Completed.

### Phase 1 — Requirements and Research Planning

- Define functional and non-functional requirements.
- Establish MVP scope.
- Define the scientific research question.
- Establish research methodology.
- Identify relevant scientific sources.

### Phase 2 — System Architecture

- Design the application architecture.
- Define database schemas.
- Establish API contracts.
- Design authentication and authorization.
- Establish privacy and security requirements.

### Phase 3 — Carbon Footprint Calculation Engine

- Establish emission factor datasets.
- Implement category-specific calculation methods.
- Implement unit conversions.
- Validate calculation accuracy.
- Document scientific limitations.

### Phase 4 — Backend Development

- Implement authentication.
- Implement user profiles.
- Implement consumption data management.
- Implement calculation endpoints.
- Implement research consent management.

### Phase 5 — Mobile Application Development

- Develop the user interface.
- Implement questionnaires.
- Implement the carbon footprint dashboard.
- Integrate backend services.
- Implement data visualizations.

### Phase 6 — Recommendation System and Machine Learning

- Develop a rule-based recommendation system.
- Define recommendation evaluation metrics.
- Assess data availability.
- Develop machine learning models where justified.
- Compare performance against baseline methods.

### Phase 7 — Testing and Scientific Evaluation

- Perform functional testing.
- Perform security and privacy testing.
- Validate scientific calculations.
- Conduct approved research activities.
- Analyze research results.
- Prepare scientific documentation.

Research planning, ethical approvals, and scientific validation should be conducted throughout the development process rather than postponed until the final phase.

## Development Principles

- Scientific accuracy
- Transparency and reproducibility
- Modular architecture
- Maintainable code
- User-centered design
- Data security and privacy
- Automated testing
- Evidence-based recommendations
- Responsible use of artificial intelligence

## Project Status

CarbonLite is currently in the planning and early development stage.

The Flutter and Android development environments have been successfully configured, and a test Android APK has been compiled.

The application architecture, scientific methodology, and MVP requirements are currently being defined.

## Project Founder and Main Contributor

[Kaan Çaman](https://github.com/Kaan-crypto-tech)

## License

The project license has not yet been determined.
