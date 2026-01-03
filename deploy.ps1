# Auto Poster Hub - Deployment Script
# =====================================

$SERVER_IP = Read-Host "Enter VPS IP Address"
$SERVER_PATH = "/home/web/KUWICK.SITE/public_html"

Write-Host "Starting deployment process..." -ForegroundColor Green

# 1. Compress Backend
Write-Host "`nCompressing Backend files..." -ForegroundColor Yellow
Compress-Archive -Path ".\server\*" -DestinationPath ".\backend.zip" -Force

# 2. Compress Frontend
Write-Host "Compressing Frontend files..." -ForegroundColor Yellow
$frontendFiles = @(
    ".\App.tsx",
    ".\index.tsx",
    ".\main.tsx",
    ".\index.css",
    ".\index.html",
    ".\package.json",
    ".\vite.config.ts",
    ".\tsconfig.json",
    ".\types.ts",
    ".\vite-env.d.ts",
    ".\components",
    ".\services"
)
Compress-Archive -Path $frontendFiles -DestinationPath ".\frontend.zip" -Force

# 3. Upload files to server
Write-Host "`nUploading files to server..." -ForegroundColor Yellow
Write-Host "Password: A7mad979@1995" -ForegroundColor Cyan

& scp -o StrictHostKeyChecking=no backend.zip "root@${SERVER_IP}:${SERVER_PATH}/"
& scp -o StrictHostKeyChecking=no frontend.zip "root@${SERVER_IP}:${SERVER_PATH}/"

# 4. Upload and execute deployment script
Write-Host "`nExecuting deployment on server..." -ForegroundColor Yellow

& scp -o StrictHostKeyChecking=no deploy-server.sh "root@${SERVER_IP}:/tmp/"
& ssh -o StrictHostKeyChecking=no "root@${SERVER_IP}" "chmod +x /tmp/deploy-server.sh; /tmp/deploy-server.sh; rm /tmp/deploy-server.sh"

# 5. Cleanup local files
Write-Host "`nCleaning up..." -ForegroundColor Yellow
Remove-Item backend.zip -ErrorAction SilentlyContinue
Remove-Item frontend.zip -ErrorAction SilentlyContinue

Write-Host "`nDeployment completed successfully!" -ForegroundColor Green
Write-Host "Website: https://kuwick.site" -ForegroundColor Cyan
Write-Host "Backend API: http://$SERVER_IP:5000" -ForegroundColor Cyan
