Write-Host "Fixing tsconfig.json..." -ForegroundColor Yellow
cd C:\Users\dell\OneDrive\Desktop\ad_test\yellowpages-frontend

# Create a clean, valid tsconfig.json
$cleanTsConfig = @'
{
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
}
'@

# Write with proper encoding
[System.IO.File]::WriteAllText("$PWD\tsconfig.json", $cleanTsConfig, [System.Text.Encoding]::UTF8)

Write-Host "Fixed tsconfig.json with valid JSON" -ForegroundColor Green

# Test if it's valid JSON
try {
    $test = Get-Content "tsconfig.json" -Raw | ConvertFrom-Json
    Write-Host "✅ tsconfig.json is now valid JSON" -ForegroundColor Green
} catch {
    Write-Host "❌ tsconfig.json is still invalid: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "Restarting development server..." -ForegroundColor Cyan
npm run dev