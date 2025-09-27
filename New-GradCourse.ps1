<#
.SYNOPSIS
Creates a structured folder hierarchy for a graduate school course.

.DESCRIPTION
This script defines the New-CourseStructure function. Once dot-sourced, 
you can call New-CourseStructure directly from the command line, and it 
will create a course folder structure with the specified number of modules.

.PARAMETER CourseName
The name of the main course folder (e.g., 'HE6123'). PowerShell will prompt 
you for this value if it is not provided.

.PARAMETER Path
The parent directory where the new course folder will be created. 
Defaults to the current working directory ($PWD).

.PARAMETER ModuleCount
The number of 'Module N' folders to create. Defaults to 10.

.EXAMPLE
# After loading the function (dot-sourcing), run as a command.
# PowerShell will prompt you for -CourseName.
New-CourseStructure

.EXAMPLE
# Create a course with 12 modules in the current directory.
New-CourseStructure -CourseName "PH7200" -ModuleCount 12

.EXAMPLE
# Create a course in a specific, non-default location with 10 modules.
New-CourseStructure -CourseName "CS5001" -Path "D:\SchoolProjects\CurrentSemester"

.NOTES
To use this as a native command, you must dot-source this script 
into your PowerShell session or profile.
#>

function New-CourseStructure {
    # CmdletBinding enables advanced function features, like automatic prompting 
    # for mandatory parameters and handling parameter sets.
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [string]$CourseName,

        [Parameter(Position=1)]
        # Updated: Defaults to the current working directory path.
        [string]$Path = (Get-Location).Path,

        [int]$ModuleCount = 10
    )

    # --- Configuration ---
    $SubFolders = @("Readings", "Assignments")

    Write-Host "--- Course Structure Generator ---" -ForegroundColor Cyan
    Write-Host "Course Name: $CourseName" -ForegroundColor Yellow
    Write-Host "Target Path: $Path" -ForegroundColor Yellow
    Write-Host "Module Count: $ModuleCount`n" -ForegroundColor Yellow
    
    # Check if the target path exists, if not, create it
    # Note: When using (Get-Location).Path, this check usually passes unless a custom path is provided
    if (-not (Test-Path -Path $Path -PathType Container)) {
        Write-Host "Creating base directory: '$Path'" -ForegroundColor Yellow
        try {
            New-Item -Path $Path -ItemType Directory | Out-Null
        } catch {
            Write-Error "Could not create base path '$Path'. Please check permissions. Error: $($_.Exception.Message)"
            exit 1
        }
    }

    # Calculate final course directory path
    $CoursePath = Join-Path -Path $Path -ChildPath $CourseName
    
    # 1. Create the main course folder
    Write-Host "Creating course: $CourseName at '$CoursePath'" -ForegroundColor Green
    try {
        New-Item -Path $CoursePath -ItemType Directory | Out-Null
    } catch {
        Write-Error "Could not create course folder. Error: $($_.Exception.Message)"
        exit 1
    }

    # 2. Loop and create module structure
    for ($i = 1; $i -le $ModuleCount; $i++) {
        $ModuleName = "Module $i"
        $ModulePath = Join-Path -Path $CoursePath -ChildPath $ModuleName
        
        Write-Host "  -> Creating $ModuleName..." -ForegroundColor DarkGray
        New-Item -Path $ModulePath -ItemType Directory | Out-Null
        
        # Create subfolders inside the module
        foreach ($SubFolder in $SubFolders) {
            Write-Host "    -> Adding $SubFolder" -ForegroundColor Gray
            New-Item -Path $ModulePath -Name $SubFolder -ItemType Directory | Out-Null
        }
    }

    Write-Host "`nSuccessfully created $ModuleCount modules for $CourseName!" -ForegroundColor Green
    Write-Host "Open folder: $CoursePath" -ForegroundColor Green
}

# NOTE: The final New-CourseStructure invocation has been removed so the script only 
# defines the function when it is loaded (dot-sourced).