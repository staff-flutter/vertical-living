# PowerShell script to replace Navigator.pushReplacement with Navigator.push
# This prevents navigation context errors by maintaining navigation stack

Write-Host "Starting navigation replacement in Flutter project..." -ForegroundColor Green

# Get all Dart files in the project
$dartFiles = Get-ChildItem -Path "." -Recurse -Filter "*.dart" | Where-Object { 
    $_.FullName -notmatch "\\build\\" -and 
    $_.FullName -notmatch "\\.dart_tool\\" -and
    $_.FullName -notmatch "\\android\\" -and
    $_.FullName -notmatch "\\ios\\" -and
    $_.FullName -notmatch "\\windows\\" -and
    $_.FullName -notmatch "\\linux\\" -and
    $_.FullName -notmatch "\\macos\\"
}

$totalFiles = $dartFiles.Count
$modifiedFiles = 0
$totalReplacements = 0

Write-Host "Found $totalFiles Dart files to process..." -ForegroundColor Yellow

foreach ($file in $dartFiles) {
    $content = Get-Content $file.FullName -Raw
    $originalContent = $content
    
    # Replace Navigator.pushReplacement with Navigator.push
    $content = $content -replace "Navigator\.pushReplacement\s*\(", "Navigator.push("
    
    # Replace context.pushReplacement with context.push (if using go_router)
    $content = $content -replace "context\.pushReplacement\s*\(", "context.push("
    
    # Count replacements in this file
    $fileReplacements = 0
    if ($content -ne $originalContent) {
        # Count how many replacements were made
        $originalMatches = ([regex]::Matches($originalContent, "pushReplacement")).Count
        $newMatches = ([regex]::Matches($content, "pushReplacement")).Count
        $fileReplacements = $originalMatches - $newMatches
        
        # Write the modified content back to file
        Set-Content -Path $file.FullName -Value $content -NoNewline
        $modifiedFiles++
        $totalReplacements += $fileReplacements
        
        Write-Host "Modified: $($file.Name) - $fileReplacements replacements" -ForegroundColor Cyan
    }
}

Write-Host "`nReplacement Summary:" -ForegroundColor Green
Write-Host "- Total files processed: $totalFiles" -ForegroundColor White
Write-Host "- Files modified: $modifiedFiles" -ForegroundColor White
Write-Host "- Total replacements made: $totalReplacements" -ForegroundColor White

if ($totalReplacements -gt 0) {
    Write-Host "`nAll Navigator.pushReplacement calls have been replaced with Navigator.push" -ForegroundColor Green
    Write-Host "This should prevent navigation context errors by maintaining the navigation stack." -ForegroundColor Green
    Write-Host "`nNote: Review the changes to ensure they don't break your app's intended navigation flow." -ForegroundColor Yellow
} else {
    Write-Host "`nNo pushReplacement calls found to replace." -ForegroundColor Yellow
}

Write-Host "`nScript completed!" -ForegroundColor Green