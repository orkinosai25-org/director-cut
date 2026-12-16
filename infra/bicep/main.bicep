targetScope = 'resourceGroup'

@description('Base app name used in resource naming.')
param appName string = 'socialvideotor'

@description('Deployment environment name.')
param environmentName string

@description('Azure region for all resources.')
param location string = resourceGroup().location

@description('Linux runtime stack for the App Service web app.')
param linuxFxVersion string = 'DOTNETCORE|10.0'

@description('App Service plan SKU name.')
param appServicePlanSkuName string = 'B1'

@description('App Service plan SKU tier.')
param appServicePlanSkuTier string = 'Basic'

@description('App Service plan instance count.')
param appServicePlanCapacity int = 1

@description('Enable Always On for the App Service web app.')
param alwaysOn bool = false

@description('Retention in days for Log Analytics.')
param logAnalyticsRetentionInDays int = 30

@description('Optional override for the App Service plan name.')
param appServicePlanName string = ''

@description('Optional override for the web app name.')
param webAppName string = ''

@description('Optional override for the storage account name.')
param storageAccountName string = ''

@description('Optional override for the Key Vault name.')
param keyVaultName string = ''

@description('Optional override for the Log Analytics workspace name.')
param logAnalyticsWorkspaceName string = ''

@description('Optional override for the Application Insights name.')
param applicationInsightsName string = ''

@description('Tags applied to all resources.')
param tags object = {}

@description('Video processing settings for the .NET app.')
param videoProcessing object = {
  storageProvider: 'Local'
  storageRootPath: '/home/site/data/uploads'
  tempDirectory: '/home/site/temp'
  maxUploadSizeBytes: 524288000
  ffmpegPath: 'ffmpeg'
  ffprobePath: 'ffprobe'
  mediaToolTimeoutSeconds: 120
  workerConcurrency: 1
}

@description('Direct upload settings for Azure Blob Storage.')
param directUpload object = {
  rawUploadsContainer: 'raw-uploads'
  processedClipsContainer: 'processed-clips'
  sasExpirationMinutes: 15
  connectionStringSecretName: 'direct-upload-connection-string'
}

var compactAppName = substring(replace(toLower(appName), '-', ''), 0, min(length(replace(toLower(appName), '-', '')), 12))
var sanitizedEnvironment = replace(toLower(environmentName), '-', '')
var uniqueSuffix = substring(uniqueString(resourceGroup().id, appName, environmentName), 0, 6)
var resolvedAppServicePlanName = empty(appServicePlanName) ? '${appName}-${environmentName}-plan' : appServicePlanName
var resolvedWebAppName = empty(webAppName) ? '${appName}-${environmentName}-${uniqueSuffix}' : webAppName
var resolvedStorageAccountName = empty(storageAccountName) ? substring('${compactAppName}${sanitizedEnvironment}${uniqueSuffix}', 0, 24) : toLower(storageAccountName)
var resolvedKeyVaultName = empty(keyVaultName) ? substring('${compactAppName}-${sanitizedEnvironment}-kv-${uniqueSuffix}', 0, 24) : toLower(keyVaultName)
var resolvedLogAnalyticsWorkspaceName = empty(logAnalyticsWorkspaceName) ? '${appName}-${environmentName}-logs' : logAnalyticsWorkspaceName
var resolvedApplicationInsightsName = empty(applicationInsightsName) ? '${appName}-${environmentName}-appi' : applicationInsightsName
var aspNetCoreEnvironment = toLower(environmentName) == 'prod' ? 'Production' : 'Development'
var appSettings = {
  APPLICATIONINSIGHTS_CONNECTION_STRING: observability.outputs.applicationInsightsConnectionString
  ASPNETCORE_ENVIRONMENT: aspNetCoreEnvironment
  DirectUpload__AzureBlobConnectionString: '@Microsoft.KeyVault(SecretUri=${keyVault.outputs.vaultUri}secrets/${directUpload.connectionStringSecretName})'
  DirectUpload__RawUploadsContainer: string(directUpload.rawUploadsContainer)
  DirectUpload__SasExpirationMinutes: string(directUpload.sasExpirationMinutes)
  VideoProcessing__FfmpegPath: string(videoProcessing.ffmpegPath)
  VideoProcessing__FfprobePath: string(videoProcessing.ffprobePath)
  VideoProcessing__MaxUploadSizeBytes: string(videoProcessing.maxUploadSizeBytes)
  VideoProcessing__MediaToolTimeoutSeconds: string(videoProcessing.mediaToolTimeoutSeconds)
  VideoProcessing__StorageProvider: string(videoProcessing.storageProvider)
  VideoProcessing__StorageRootPath: string(videoProcessing.storageRootPath)
  VideoProcessing__TempDirectory: string(videoProcessing.tempDirectory)
  VideoProcessing__WorkerConcurrency: string(videoProcessing.workerConcurrency)
  WEBSITES_ENABLE_APP_SERVICE_STORAGE: 'true'
}
var keyVaultSecretsUserRoleDefinitionId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '4633458b-17de-408a-b874-0445c86b69e6')

module observability './modules/observability.bicep' = {
  name: 'observability'
  params: {
    applicationInsightsName: resolvedApplicationInsightsName
    location: location
    logAnalyticsWorkspaceName: resolvedLogAnalyticsWorkspaceName
    retentionInDays: logAnalyticsRetentionInDays
    tags: tags
  }
}

module storage './modules/storage.bicep' = {
  name: 'storage'
  params: {
    location: location
    processedClipsContainerName: directUpload.processedClipsContainer
    rawUploadsContainerName: directUpload.rawUploadsContainer
    storageAccountName: resolvedStorageAccountName
    tags: tags
  }
}

module keyVault './modules/keyvault.bicep' = {
  name: 'keyVault'
  params: {
    keyVaultName: resolvedKeyVaultName
    location: location
    tags: tags
  }
}

module secrets './modules/secrets.bicep' = {
  name: 'secrets'
  params: {
    directUploadConnectionStringSecretName: directUpload.connectionStringSecretName
    keyVaultName: keyVault.outputs.keyVaultName
    storageAccountName: storage.outputs.storageAccountName
  }
}

module appService './modules/appservice.bicep' = {
  name: 'appService'
  params: {
    alwaysOn: alwaysOn
    appServicePlanCapacity: appServicePlanCapacity
    appServicePlanName: resolvedAppServicePlanName
    appServicePlanSkuName: appServicePlanSkuName
    appServicePlanSkuTier: appServicePlanSkuTier
    appSettings: appSettings
    linuxFxVersion: linuxFxVersion
    location: location
    tags: union(tags, {
      environment: environmentName
      workload: appName
    })
    webAppName: resolvedWebAppName
  }
}

resource keyVaultResource 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: resolvedKeyVaultName
}

resource keyVaultSecretsUserAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resolvedKeyVaultName, resolvedWebAppName, keyVaultSecretsUserRoleDefinitionId)
  scope: keyVaultResource
  properties: {
    principalId: appService.outputs.webAppPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: keyVaultSecretsUserRoleDefinitionId
  }
}

output appServicePlanName string = appService.outputs.appServicePlanName
output applicationInsightsName string = observability.outputs.applicationInsightsName
output keyVaultName string = keyVault.outputs.keyVaultName
output logAnalyticsWorkspaceName string = observability.outputs.logAnalyticsWorkspaceName
output rawUploadsContainerName string = storage.outputs.rawUploadsContainerName
output processedClipsContainerName string = storage.outputs.processedClipsContainerName
output storageAccountName string = storage.outputs.storageAccountName
output webAppDefaultHostName string = appService.outputs.webAppDefaultHostName
output webAppName string = appService.outputs.webAppName
