@echo off
chcp 65001 >nul
title Assistente Escavadeira
echo.
echo   Abrindo o assistente (modo rapido, sem instalar)...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0servidor.ps1"
