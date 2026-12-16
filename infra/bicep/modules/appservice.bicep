param appServicePlanName string
param webAppName string
param location string
param tags object = {}
param linuxFxVersion string = 'DOTNETCORE|10.0'
param appServicePlanSkuName string = 'B1'
param appServicePlanSkuTier string = 'Basic'
param appServicePlanCapacity int = 1
param alwaysOn bool = false
param httpsOnly bool = true
param appSettings object = {}

resource appServicePlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: appServicePlanName
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: appServicePlanSkuName
    tier: appServicePlanSkuTier
    capacity: appServicePlanCapacity
  }
  properties: {
    reserved: true
  }
}

resource webApp 'Microsoft.Web/sites@2023-12-01' = {
  name: webAppName
  location: location
  tags: tags
  kind: 'app,linux'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlan.id
    siteConfig: {
      alwaysOn: alwaysOn
      appSettings: [for setting in items(appSettings): {
        name: setting.key
        value: string(setting.value)
      }]
      ftpsState: 'Disabled'
      http20Enabled: true
      linuxFxVersion: linuxFxVersion
      minTlsVersion: '1.2'
    }
    httpsOnly: httpsOnly
  }
}

output appServicePlanName string = appServicePlan.name
output webAppName string = webApp.name
output webAppDefaultHostName string = webApp.properties.defaultHostName
output webAppPrincipalId string = webApp.identity.principalId
