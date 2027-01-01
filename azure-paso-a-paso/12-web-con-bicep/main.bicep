param region string = resourceGroup().location

resource plan 'Microsoft.Web/serverfarms@2025-03-01' = {
  name: 'plan-ensayo-f1'
  location: region
  kind: 'linux'
  sku: { name: 'F1' }
  properties: { reserved: true }
}

resource web 'Microsoft.Web/sites@2025-03-01' = {
  name: 'app-ensayo-albora'
  location: region
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: { linuxFxVersion: 'PYTHON|3.13' }
  }
}

resource almacen 'Microsoft.Storage/storageAccounts@2025-06-01' = {
  name: 'stalboraensayo'
  location: region
  kind: 'StorageV2'
  sku: { name: 'Standard_LRS' }
  properties: {
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
  }
}

resource blobs 'Microsoft.Storage/storageAccounts/blobServices@2025-06-01' = {
  parent: almacen
  name: 'default'
}

resource documentos 'Microsoft.Storage/storageAccounts/blobServices/containers@2025-06-01' = {
  parent: blobs
  name: 'documentos'
}
