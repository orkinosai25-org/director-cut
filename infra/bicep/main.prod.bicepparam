using './main.bicep'

param appName = 'socialvideotor'
param environmentName = 'prod'
param appServicePlanSkuName = 'P1v3'
param appServicePlanSkuTier = 'PremiumV3'
param appServicePlanCapacity = 1
param alwaysOn = true
param logAnalyticsRetentionInDays = 60
param tags = {
  environment: 'prod'
  managedBy: 'github-actions'
  workload: 'socialvideotor'
}
param videoProcessing = {
  storageProvider: 'Local'
  storageRootPath: '/home/site/data/uploads'
  tempDirectory: '/home/site/temp'
  maxUploadSizeBytes: 524288000
  ffmpegPath: 'ffmpeg'
  ffprobePath: 'ffprobe'
  mediaToolTimeoutSeconds: 180
  workerConcurrency: 2
}
param directUpload = {
  rawUploadsContainer: 'raw-uploads'
  processedClipsContainer: 'processed-clips'
  sasExpirationMinutes: 15
  connectionStringSecretName: 'direct-upload-connection-string'
}
