# Android — Godot 4.8

O protótipo usa Godot 4.8 e o preset `Android` em `export_presets.cfg`.
O APK de depuração foi instalado e aberto em um Galaxy SM-S711B (Android 16,
arm64-v8a). Este procedimento é para testes; a distribuição comercial exige
assinatura de lançamento e validação de produto.

## Ambiente neste computador

- Godot: `%LOCALAPPDATA%\Programs\Godot\4.8` (comando `godot` no terminal)
- SDK: `%LOCALAPPDATA%\Android\Sdk`
- Java: `C:\Program Files\Android\Android Studio\jbr`
- Templates: `%APPDATA%\Godot\export_templates\4.8.stable`

No Godot, os caminhos do SDK e do Java ficam em **Editor > Configurações do
Editor > Exportar > Android**. O preset do projeto seleciona apenas `arm64-v8a`.

## Gerar e instalar o APK de teste

Abra um PowerShell na raiz do projeto e execute:

```powershell
$adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
godot --headless --path . --editor --quit
godot --headless --path . --export-debug Android .\build\Sintia_debug.apk
& $adb devices
& $adb install -r .\build\Sintia_debug.apk
& $adb shell monkey -p com.mipiwa.sintia 1
```

`adb devices` precisa mostrar `device`. No Galaxy, habilite a depuração USB e
autorize este computador. O aplicativo aparece como **Sintia**.

## Verificação automatizada

```powershell
godot --headless --path . --quit-after 180 res://tests/Smoke.tscn
```

O resultado esperado contém `SMOKE_OK`. O teste restaura o save anterior.

## Antes de distribuir

- Definir o identificador definitivo do pacote e a conta publicadora.
- Criar e guardar uma chave de assinatura de lançamento fora do repositório.
- Gerar um AAB de lançamento com essa chave e testar em aparelhos adicionais.
- Substituir arte e animações provisórias, completar conteúdo, áudio e interface.
- Validar desempenho, acessibilidade, privacidade e regras da loja escolhida.
