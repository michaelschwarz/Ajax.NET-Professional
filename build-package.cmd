@echo off
setlocal

set "ROOT=%~dp0"
set "SOLUTION=%ROOT%AjaxPro\AjaxPro.sln"
set "NUSPEC=%ROOT%AjaxNetProfessional.nuspec"
set "NUGET_EXE=%ROOT%nuget.exe"

if not exist "%NUGET_EXE%" (
    echo ERROR: nuget.exe was not found in the repository root.
    exit /b 1
)

set "BUILD_TOOL=%MSBUILD_EXE%"
if not defined BUILD_TOOL (
    where msbuild.exe >nul 2>nul
    if not errorlevel 1 set "BUILD_TOOL=msbuild.exe"
)

if not defined BUILD_TOOL (
    set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
    if exist "%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" (
        for /f "usebackq tokens=*" %%I in (`"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products Microsoft.VisualStudio.Product.Community Microsoft.VisualStudio.Product.Professional Microsoft.VisualStudio.Product.Enterprise Microsoft.VisualStudio.Product.BuildTools -requires Microsoft.Component.MSBuild -find MSBuild\Current\Bin\MSBuild.exe`) do set "BUILD_TOOL=%%I"
    )
)

if not defined BUILD_TOOL (
    echo ERROR: Could not find Visual Studio MSBuild. Set MSBUILD_EXE or add msbuild.exe to PATH.
    exit /b 1
)

pushd "%ROOT%"
if errorlevel 1 (
    echo ERROR: Could not access the repository directory.
    exit /b 1
)

"%BUILD_TOOL%" "%SOLUTION%" /t:Build /p:Configuration=Release "/p:Platform=Any CPU" /m
if errorlevel 1 (
    echo ERROR: Release build failed. Check that the Visual Studio installation has the required framework references.
    popd
    exit /b 1
)

if not exist "AjaxPro\bin\Release_net35\AjaxPro.2.dll" (
    echo ERROR: Expected .NET 3.5 Release assembly was not produced.
    popd
    exit /b 1
)
if not exist "AjaxPro\bin\Release_net48\AjaxPro.2.dll" (
    echo ERROR: Expected .NET 4.8 Release assembly was not produced.
    popd
    exit /b 1
)

if not exist "artifacts" mkdir "artifacts"
"%NUGET_EXE%" pack "%NUSPEC%" -OutputDirectory "%ROOT%artifacts"
if errorlevel 1 (
    echo ERROR: NuGet package creation failed.
    popd
    exit /b 1
)

echo Package created in "%ROOT%artifacts".
popd
exit /b 0
