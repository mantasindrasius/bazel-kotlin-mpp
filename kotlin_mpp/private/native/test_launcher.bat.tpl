@echo off
rem Runs a Kotlin/Native test program that lies next to this file.
setlocal
set "filter="
if defined TESTBRIDGE_TEST_ONLY set filter="--ktest_filter=%TESTBRIDGE_TEST_ONLY%"
"%~dp0%{program}" %filter% %*
exit /b %ERRORLEVEL%
