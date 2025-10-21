Write-Host "Step 2: Creating folder structure..." -ForegroundColor Cyan
cd C:\Users\dell\OneDrive\Desktop\ad_test\yellowpages-frontend

$folders = @(
    "components/ui",
    "components/business", 
    "components/search",
    "lib",
    "types",
    "hooks",
    "utils"
)

foreach ($folder in $folders) {
    New-Item -ItemType Directory -Path $folder -Force
    Write-Host "Created folder: $folder" -ForegroundColor Green
}

Write-Host "Folder structure created" -ForegroundColor Green