Write-Host "Nuclear fix for tsconfig.json..." -ForegroundColor Red
cd C:\Users\dell\OneDrive\Desktop\ad_test\yellowpages-frontend

# Completely remove the current tsconfig.json
Remove-Item -Force tsconfig.json -ErrorAction SilentlyContinue

# Create a fresh tsconfig.json using .NET methods to avoid encoding issues
$cleanContent = '{
  "compilerOptions": {
    "target": "es5",
    "lib": ["dom", "dom.iterable", "es6"],
    "allowJs": true,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "incremental": true,
    "plugins": [
      {
        "name": "next"
      }
    ],
    "baseUrl": ".",
    "paths": {
      "@/*": ["./*"]
    }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", ".next/types/**/*.ts"],
  "exclude": ["node_modules"]
}'

# Write with ASCII encoding to avoid any BOM issues
[System.IO.File]::WriteAllText("$PWD\tsconfig.json", $cleanContent, [System.Text.Encoding]::ASCII)

Write-Host "Created fresh tsconfig.json" -ForegroundColor Green

# Verify the file is pure ASCII
$bytes = [System.IO.File]::ReadAllBytes("$PWD\tsconfig.json")
Write-Host "File size: $($bytes.Length) bytes" -ForegroundColor White
Write-Host "First 10 bytes (hex): $([BitConverter]::ToString($bytes[0..9]))" -ForegroundColor White

# Test JSON parsing
try {
    $content = [System.IO.File]::ReadAllText("$PWD\tsconfig.json")
    $parsed = $content | ConvertFrom-Json
    Write-Host "✅ tsconfig.json is valid JSON" -ForegroundColor Green
} catch {
    Write-Host "❌ JSON parsing failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "File content preview:" -ForegroundColor Yellow
    Get-Content tsconfig.json -Encoding Byte | Select-Object -First 20
}

Write-Host "Restarting development server..." -ForegroundColor Cyan
npm run dev