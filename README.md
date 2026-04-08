# Azure Container Apps Sandbox

A sandbox environment for learning and testing Azure Container Apps, deployed with Bicep using [Azure Verified Modules (AVM)](https://azure.github.io/Azure-Verified-Modules/).

## Architecture

![Azure Container Apps](https://img.shields.io/badge/Azure-Container%20Apps-blue)
![Bicep](https://img.shields.io/badge/IaC-Bicep-orange)
![AVM](https://img.shields.io/badge/Modules-Azure%20Verified%20Modules-green)

| Resource | Description |
|---|---|
| **Log Analytics Workspace** | Monitoring backend for the Container Apps Environment |
| **Azure Container Registry** | Basic SKU registry for storing container images |
| **Container Apps Environment** | Hosts the container apps with Consumption + Dedicated (D4) workload profiles |
| **5 × Container Apps** | `app-1` through `app-5` running on the D4 dedicated workload profile |

### Key decisions

- **Public networking** — no VNet integration (simple sandbox setup)
- **Dedicated D4 workload profile** — guaranteed compute for testing
- **Placeholder image** — `mcr.microsoft.com/k8se/quickstart:latest` (Microsoft quickstart)
- **Location** — Sweden Central (configurable via parameters)

## Prerequisites

- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) (v2.60+)
- [Bicep CLI](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/install) (v0.25+)
- An Azure subscription with permissions to create resources

## Deployment

### 1. Login to Azure

```bash
az login
az account set --subscription "<your-subscription-id>"
```

### 2. Create a resource group

```bash
az group create \
  --name rg-containersandbox-dev \
  --location swedencentral
```

### 3. Deploy the infrastructure

```bash
az deployment group create \
  --resource-group rg-containersandbox-dev \
  --template-file infra/main.bicep \
  --parameters infra/main.dev.bicepparam
```

### Custom parameters

You can override any parameter at deploy time:

```bash
az deployment group create \
  --resource-group rg-containersandbox-dev \
  --template-file infra/main.bicep \
  --parameters infra/main.dev.bicepparam \
  --parameters projectName='myproject' location='westeurope' containerAppCount=3
```

| Parameter | Default | Description |
|---|---|---|
| `environment` | `dev` | Environment name (dev, prod) |
| `location` | `swedencentral` | Azure region |
| `projectName` | `containersandbox` | Used in resource naming |
| `containerAppCount` | `5` | Number of container apps (1–10) |
| `containerImage` | `mcr.microsoft.com/k8se/quickstart:latest` | Container image for all apps |

## Clean up

Remove all deployed resources:

```bash
az group delete --name rg-containersandbox-dev --yes --no-wait
```

## Project structure

```
├── .github/
│   ├── agents/                  # Copilot agent definitions
│   └── copilot-instructions.md  # Project instructions for Copilot
├── infra/
│   ├── main.bicep               # Bicep template (all resources)
│   └── main.dev.bicepparam      # Dev environment parameters
└── README.md
```

## AVM modules used

| Resource | Module | Version |
|---|---|---|
| Log Analytics Workspace | `avm/res/operational-insights/workspace` | `0.15.0` |
| Container Registry | `avm/res/container-registry/registry` | `0.12.0` |
| Container Apps Environment | `avm/res/app/managed-environment` | `0.13.1` |
| Container Apps | `avm/res/app/container-app` | `0.21.0` |

## License

This project is provided as-is for learning and testing purposes.
