@echo off
chcp 65001 >nul
title Instalar Assistente Escavadeira
echo.
echo   ============================================
echo     INSTALADOR DO ASSISTENTE ESCAVADEIRA
echo   ============================================
echo.
echo   Instalando... (nao precisa de Python)
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar.ps1"
