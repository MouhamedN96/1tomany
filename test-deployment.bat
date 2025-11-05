@echo off
REM ============================================
REM MCP Hub - Pre-Deployment Validation (Windows)
REM ============================================

setlocal enabledelayedexpansion

set TESTS_PASSED=0
set TESTS_FAILED=0
set WARNINGS=0

echo.
echo ============================================
echo   MCP Hub - Pre-Deployment Validation
echo ============================================
echo.

REM ============================================
REM 1. FILE STRUCTURE VALIDATION
REM ============================================
echo 1. Validating File Structure...
echo ----------------------------------------

call :check_file "docker-compose.yml"
call :check_file "docker-compose.prod.yml"
call :check_file ".env.template"
call :check_file "gateway\server.js"
call :check_file "gateway\package.json"
call :check_file "nginx\nginx.conf"
call :check_file "README.md"

call :check_dir "gateway"
call :check_dir "nginx"
call :check_dir "config"
call :check_dir "scripts"
call :check_dir "agent"

echo.

REM ============================================
REM 2. DOCKER VALIDATION
REM ============================================
echo 2. Validating Docker...
echo ----------------------------------------

docker --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call :pass "Docker is installed"
    docker --version
) else (
    call :fail "Docker is not installed"
)

docker info >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call :pass "Docker is running"
) else (
    call :fail "Docker is not running"
)

docker-compose --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call :pass "Docker Compose is installed"
    docker-compose --version
) else (
    call :fail "Docker Compose is not installed"
)

REM Validate docker-compose syntax
docker-compose config >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call :pass "docker-compose.yml syntax is valid"
) else (
    call :fail "docker-compose.yml has syntax errors"
)

echo.

REM ============================================
REM 3. ENVIRONMENT CONFIGURATION
REM ============================================
echo 3. Validating Environment...
echo ----------------------------------------

if exist ".env" (
    call :pass ".env file exists"

    findstr /C:"CHANGE_ME" .env >nul 2>&1
    if %ERRORLEVEL% EQU 0 (
        call :warn ".env contains placeholder passwords"
    ) else (
        call :pass "No placeholder passwords found"
    )
) else (
    call :warn ".env file not found"
    echo    Run: copy .env.template .env
)

echo.

REM ============================================
REM 4. PORT AVAILABILITY
REM ============================================
echo 4. Checking Port Availability...
echo ----------------------------------------

call :check_port 3100 "MCP Gateway"
call :check_port 5432 "PostgreSQL"
call :check_port 27017 "MongoDB"
call :check_port 6379 "Redis"
call :check_port 47334 "MindsDB"

echo.

REM ============================================
REM 5. DEPENDENCIES
REM ============================================
echo 5. Checking Dependencies...
echo ----------------------------------------

curl --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call :pass "curl is installed"
) else (
    call :warn "curl is not installed"
)

git --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call :pass "git is installed"
) else (
    call :warn "git is not installed"
)

node --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call :pass "Node.js is installed"
    node --version
) else (
    call :warn "Node.js is not installed (needed for agent)"
)

echo.

REM ============================================
REM SUMMARY
REM ============================================
echo.
echo ============================================
echo            Test Summary
echo ============================================
echo.
echo Passed:   !TESTS_PASSED!
echo Failed:   !TESTS_FAILED!
echo Warnings: !WARNINGS!
echo.

if !TESTS_FAILED! EQU 0 (
    if !WARNINGS! EQU 0 (
        echo ============================================
        echo   ALL CHECKS PASSED!
        echo   Ready for deployment!
        echo ============================================
        echo.
        echo Next steps:
        echo   1. Test locally: start.bat
        echo   2. Deploy to cloud: See CLOUD_DEPLOYMENT.md
        echo.
    ) else (
        echo ============================================
        echo   CHECKS PASSED WITH WARNINGS
        echo   Review warnings before deployment
        echo ============================================
        echo.
    )
) else (
    echo ============================================
    echo   SOME CHECKS FAILED
    echo   Fix issues before deployment
    echo ============================================
    echo.
)

pause
exit /b !TESTS_FAILED!

REM ============================================
REM HELPER FUNCTIONS
REM ============================================

:pass
set /a TESTS_PASSED+=1
echo [PASS] %~1
exit /b

:fail
set /a TESTS_FAILED+=1
echo [FAIL] %~1
exit /b

:warn
set /a WARNINGS+=1
echo [WARN] %~1
exit /b

:check_file
if exist "%~1" (
    call :pass "Found: %~1"
) else (
    call :fail "Missing: %~1"
)
exit /b

:check_dir
if exist "%~1" (
    call :pass "Directory exists: %~1"
) else (
    call :fail "Missing directory: %~1"
)
exit /b

:check_port
netstat -an | findstr ":%~1.*LISTENING" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    call :warn "Port %~1 (%~2) is in use"
) else (
    call :pass "Port %~1 (%~2) is available"
)
exit /b
