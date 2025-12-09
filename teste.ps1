# ================================
# TESTE DE HARDWARE - WINDOWS
# Automático, Semi-automático e Guiado
# ================================

# Caminho do relatório
$Desktop = [Environment]::GetFolderPath("Desktop")
$ReportPath = Join-Path $Desktop "Relatorio_Teste_Hardware.txt"
$Report = @()

function Add-Report($msg) {
    $Report += "$((Get-Date).ToString('HH:mm:ss')) - $msg"
}

function Test-Automatico {

    Clear-Host
    Write-Host "=== TESTE AUTOMÁTICO + SEMI-AUTOMÁTICO ===`n"

    Add-Report "Início do teste automático"

    # ---------------------------
    # TECLADO
    # ---------------------------
    Write-Host "`n🟦 Testando teclado..."
    $keyboard = Get-PnpDevice -Class Keyboard -ErrorAction SilentlyContinue

    if ($keyboard) {
        Write-Host "✔ Teclado detectado"
        Add-Report "Teclado detectado"
    } else {
        Write-Host "❌ Nenhum teclado detectado! (Pode ser falha ou driver)"
        Add-Report "Teclado não detectado"
    }

    Write-Host "➡ Pressione QUALQUER tecla para confirmar funcionamento..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    Add-Report "Entrada de teclado: OK"


    # ---------------------------
    # MOUSE
    # ---------------------------
    Write-Host "`n🟦 Testando mouse..."
    $mouse = Get-PnpDevice | Where-Object { $_.FriendlyName -like "*mouse*" }

    if ($mouse) {
        Write-Host "✔ Mouse detectado"
        Add-Report "Mouse detectado"
    } else {
        Write-Host "❌ Nenhum mouse detectado"
        Add-Report "Mouse não detectado"
    }

    Write-Host "➡ Mova o mouse... detectando movimento."
    $pos1 = [System.Windows.Forms.Cursor]::Position
    Start-Sleep -Milliseconds 1200
    $pos2 = [System.Windows.Forms.Cursor]::Position

    if ($pos1 -ne $pos2) {
        Write-Host "✔ Movimento detectado"
        Add-Report "Movimento do mouse: OK"
    } else {
        Write-Host "❌ Nenhum movimento detectado"
        Add-Report "Movimento do mouse: FALHOU"
    }


    # ---------------------------
    # TOUCHPAD
    # ---------------------------
    Write-Host "`n🟦 Testando Touchpad..."
    $tpad = Get-PnpDevice | Where-Object { $_.FriendlyName -like "*Touchpad*" -or $_.FriendlyName -like "*Trackpad*" }

    if ($tpad) {
        Write-Host "✔ Touchpad detectado"
        Add-Report "Touchpad detectado"
    } else {
        Write-Host "⚠ Nenhum touchpad detectado (normal em PCs desktop)"
        Add-Report "Touchpad não encontrado"
    }


    # ---------------------------
    # CÂMERA
    # ---------------------------
    Write-Host "`n🟦 Testando câmera..."
    $camera = Get-PnpDevice -Class Camera -ErrorAction SilentlyContinue

    if ($camera) {
        Write-Host "✔ Câmera detectada"
        Add-Report "Câmera detectada"
    } else {
        Write-Host "❌ Nenhuma câmera detectada"
        Add-Report "Câmera não detectada"
    }


    # ---------------------------
    # PORTAS USB
    # ---------------------------
    Write-Host "`n🟦 Testando portas USB..."
    $usb = Get-PnpDevice | Where-Object { $_.InstanceId -like "USB*" }

    if ($usb.Count -gt 0) {
        Write-Host "✔ Dispositivos USB encontrados: $($usb.Count)"
        Add-Report "Portas USB ativas com $($usb.Count) dispositivos"
    } else {
        Write-Host "❌ Nenhum dispositivo USB ativo"
        Add-Report "Nenhum USB ativo"
    }


    # ---------------------------
    # HDMI / Vídeo
    # ---------------------------
    Write-Host "`n🟦 Testando saídas de vídeo (HDMI/DisplayPort)..."

    $video = Get-CimInstance Win32_VideoController

    foreach ($v in $video) {
        Write-Host "✔ Adaptador encontrado: $($v.Name)"
        Add-Report "Vídeo detectado: $($v.Name)"
    }

    Write-Host "`n➡ Conecte um monitor HDMI e pressione ENTER para validar."
    Read-Host

    # ---------------------------
    Add-Report "Teste automático finalizado"
    Write-Host "`n✔ Teste automático concluído!"
    Write-Host "Relatório salvo em: $ReportPath"

    $Report | Out-File -FilePath $ReportPath -Encoding UTF8
}



function Test-Guiado {
    Clear-Host
    Write-Host "=== TESTE GUIADO ==="

    Add-Report "Início do teste guiado"

    Write-Host "`n➡ Pressione qualquer tecla para testar teclado."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    Add-Report "Teclado OK"

    Write-Host "`n➡ Mova o mouse agora."
    $pos1 = [System.Windows.Forms.Cursor]::Position
    Start-Sleep -Milliseconds 1200
    $pos2 = [System.Windows.Forms.Cursor]::Position

    if ($pos1 -ne $pos2) {
        Write-Host "✔ Mouse OK"
        Add-Report "Mouse OK"
    } else {
        Write-Host "❌ Mouse não se moveu!"
        Add-Report "Mouse FALHOU"
    }

    Write-Host "`n➡ Toque no touchpad (se existir) e pressione Enter"
    Read-Host
    Add-Report "Touchpad testado (manual)"

    Write-Host "`n➡ Olhe para a luz da webcam. Pressione Enter para confirmar se acendeu."
    Read-Host
    Add-Report "Webcam OK (manual)"

    Write-Host "`n➡ Conecte algo na USB e pressione Enter"
    Read-Host
    Add-Report "USB testado (manual)"

    Write-Host "`n➡ Conecte HDMI e pressione Enter"
    Read-Host
    Add-Report "HDMI testado (manual)"

    Add-Report "Teste guiado finalizado"
    Write-Host "`n✔ Teste guiado concluído!"

    $Report | Out-File $ReportPath -Encoding UTF8
    Write-Host "Relatório salvo em: $ReportPath"
}



function Menu {
    while ($true) {
        Clear-Host
        Write-Host "===== TESTE DE HARDWARE ====="
        Write-Host "1 - Teste Automático + Semi-automático"
        Write-Host "2 - Teste Guiado"
        Write-Host "3 - Sair"
        $op = Read-Host "Escolha uma opção"

        switch ($op) {
            "1" { Test-Automatico }
            "2" { Test-Guiado }
            "3" { exit }
            default { Write-Host "Opção inválida!" }
        }

        Write-Host "`nPressione Enter para voltar ao menu."
        Read-Host
    }
}

Menu
