targetScope = 'resourceGroup'

// ──────────────────────────────────────────────
// Parameters
// ──────────────────────────────────────────────

@description('Environment name (dev, prod)')
param environment string

@description('Azure region for all resources')
param location string

@description('Project name used in resource naming')
param projectName string

@description('Number of container apps to deploy')
@minValue(1)
@maxValue(10)
param containerAppCount int = 5

@description('Container image for the apps')
param containerImage string = 'mcr.microsoft.com/k8se/quickstart:latest'

// ──────────────────────────────────────────────
// Variables
// ──────────────────────────────────────────────

var nameSuffix = '${projectName}-${environment}'
var containerAppNames = [for i in range(1, containerAppCount): 'app-${i}']

// ──────────────────────────────────────────────
// 1. Log Analytics Workspace
// ──────────────────────────────────────────────

module logAnalytics 'br/public:avm/res/operational-insights/workspace:0.15.0' = {
  name: 'law-${nameSuffix}'
  params: {
    name: 'law-${nameSuffix}'
    location: location
    skuName: 'PerGB2018'
  }
}

// ──────────────────────────────────────────────
// 2. Azure Container Registry
// ──────────────────────────────────────────────

module acr 'br/public:avm/res/container-registry/registry:0.12.0' = {
  name: 'acr-${nameSuffix}'
  params: {
    name: 'acr${replace(nameSuffix, '-', '')}'
    location: location
    acrSku: 'Basic'
  }
}

// ──────────────────────────────────────────────
// 3. Container Apps Environment
// ──────────────────────────────────────────────

module containerAppEnv 'br/public:avm/res/app/managed-environment:0.13.1' = {
  name: 'cae-${nameSuffix}'
  params: {
    name: 'cae-${nameSuffix}'
    location: location
    zoneRedundant: false
    publicNetworkAccess: 'Enabled'
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsWorkspaceResourceId: logAnalytics.outputs.resourceId
    }
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
      {
        name: 'Dedicated-D4'
        workloadProfileType: 'D4'
        minimumCount: 1
        maximumCount: 3
      }
    ]
  }
}

// ──────────────────────────────────────────────
// 4. Container Apps (app-1 through app-5)
// ──────────────────────────────────────────────

module containerApps 'br/public:avm/res/app/container-app:0.21.0' = [
  for (appName, index) in containerAppNames: {
    name: '${appName}-${nameSuffix}'
    params: {
      name: '${appName}-${nameSuffix}'
      environmentResourceId: containerAppEnv.outputs.resourceId
      workloadProfileName: 'Dedicated-D4'
      ingressTargetPort: 80
      ingressExternal: true
      containers: [
        {
          name: appName
          image: containerImage
          resources: {
            cpu: '0.5'
            memory: '1Gi'
          }
        }
      ]
      scaleSettings: {
        minReplicas: 1
        maxReplicas: 3
      }
    }
  }
]

// ──────────────────────────────────────────────
// Outputs
// ──────────────────────────────────────────────

@description('Log Analytics Workspace resource ID')
output logAnalyticsWorkspaceId string = logAnalytics.outputs.resourceId

@description('ACR name')
output acrName string = acr.outputs.name

@description('ACR login server')
output acrLoginServer string = acr.outputs.loginServer

@description('Container Apps Environment name')
output containerAppEnvName string = containerAppEnv.outputs.name

@description('Container Apps Environment resource ID')
output containerAppEnvResourceId string = containerAppEnv.outputs.resourceId

@description('Container Apps Environment default domain')
output containerAppEnvDefaultDomain string = containerAppEnv.outputs.defaultDomain

@description('Container App names')
output containerAppNames array = [for (appName, index) in containerAppNames: containerApps[index].outputs.name]

@description('Container App FQDNs')
output containerAppFqdns array = [for (appName, index) in containerAppNames: containerApps[index].outputs.fqdn]
