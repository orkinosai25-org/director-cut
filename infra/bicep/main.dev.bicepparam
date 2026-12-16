using './main.bicep'

param appName = 'socialvideotor'
param environmentName = 'dev'
param appServicePlanSkuName = 'B1'
param appServicePlanSkuTier = 'Basic'
param appServicePlanCapacity = 1
param alwaysOn = false
param logAnalyticsRetentionInDays = 30
param tags = {
  environment: 'dev'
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
  mediaToolTimeoutSeconds: 120
  workerConcurrency: 1
}
param directUpload = {
  rawUploadsContainer: 'raw-uploads'
  processedClipsContainer: 'processed-clips'
  sasExpirationMinutes: 15
  connectionStringSecretName: 'direct-upload-connection-string'
}
