# Copilot Instructions

## Project Overview

This repository is a sandbox environment for Azure container services. It hosts infrastructure-as-code and application code for testing, development, and learning Azure container workloads.

## Architecture

The Azure Container Apps will have the following requirements:
- 1 Azure Container App Environment (public networking, no VNet integration)
- 1 workload profile running dedicated D4 SKU
- 5 Azure Container Apps (app-1 through app-5) using placeholder image `mcr.microsoft.com/k8se/quickstart:latest`
- There are no requirements to the container image, this is for testing/learning only
- 1 Azure Container Registry (ACR) for storing container images
- 1 Log Analytics workspace for monitoring the Container Apps Environment
- Location is Sweden Central

## Code Stack
- Use Bicep for deployment (Azure Verified Modules where available)
- Use Azure CLI for deployment
- Bicep files are stored in `infra/` at the repo root
- Parameter file: `main.dev.bicepparam` for dev environment

