#Requires -RunAsAdministrator
<#
.SYNOPSIS
  Разрешает входящие порты TeamSpeak 6 Server в Windows Firewall.

.DESCRIPTION
  UDP 9987  — голос (обязательно)
  TCP 30033 — передача файлов (по желанию, но полезно)

  Запуск: правый клик → «Выполнить с помощью PowerShell»
  или в PowerShell от администратора:
    Set-ExecutionPolicy -Scope Process Bypass
    .\scripts\teamspeak-firewall.ps1
#>

$ErrorActionPreference = 'Stop'

function Upsert-TsRule {
    param(
        [Parameter(Mandatory)] [string] $Name,
        [Parameter(Mandatory)] [ValidateSet('UDP', 'TCP')] [string] $Protocol,
        [Parameter(Mandatory)] [int] $Port
    )

    $existing = Get-NetFirewallRule -DisplayName $Name -ErrorAction SilentlyContinue
    if ($existing) {
        Write-Host "Правило уже есть: $Name"
        return
    }

    New-NetFirewallRule `
        -DisplayName $Name `
        -Direction Inbound `
        -Protocol $Protocol `
        -LocalPort $Port `
        -Action Allow `
        -Profile Any `
        -Description "TeamSpeak 6 Server inbound $Protocol $Port" | Out-Null

    Write-Host "Создано: $Name ($Protocol $Port)"
}

Upsert-TsRule -Name 'TeamSpeak 6 Voice' -Protocol UDP -Port 9987
Upsert-TsRule -Name 'TeamSpeak 6 File Transfer' -Protocol TCP -Port 30033

Write-Host ''
Write-Host 'Текущие правила TeamSpeak 6:'
Get-NetFirewallRule -DisplayName 'TeamSpeak 6*' |
    Select-Object DisplayName, Enabled, Direction, Action |
    Format-Table -AutoSize

Write-Host 'Друзьям нужен внешний IP:9987, не 127.0.0.1.'
Write-Host 'Если у провайдера CG-NAT — проброс порта не поможет, используй Tailscale/ZeroTier.'
