# Guia de Desenvolvimento — Exportar Sintia para Android (Galaxy via USB)

> **Guia histórico para Godot 4.3.** O projeto foi atualizado para Godot 4.8.
> Para exportar a versão atual, use [ANDROID_4_8.md](ANDROID_4_8.md).

Este guia ensina, passo a passo, como configurar o ambiente no Windows para exportar o **Sintia** (Godot 4.3) como APK e instalá-lo em um Samsung Galaxy via cabo USB.

> **Contexto do projeto:** o `project.godot` já está configurado (autoload `GameManager`, cena principal `Assets/Scenes/Main.tscn`, input de toque ativado via `emulate_touch_from_mouse`) e a pasta `export_presets/` já contém os presets `android_debug_export_preset.cfg` (saída: `build/Sintia_debug.apk`) e `android_release_export_preset.cfg` (saída: `build/Sintia_release.apk`). Você **não** precisa criar presets de exportação — apenas apontar o Godot para o SDK.

---

## Visão geral do processo

1. Instalar o Godot 4.3
2. Instalar o Android Studio (que traz SDK, NDK e JDK)
3. Apontar o Godot para o SDK/NDK
4. Ativar a Depuração USB no Galaxy
5. Exportar o APK no Godot
6. Instalar o APK no celular via `adb install`
7. Verificar se o jogo rodou
8. Solucionar problemas comuns

---

## 1. Instalação do Godot 4.x

O projeto usa Godot **4.3** (veja `config/features` no `project.godot`). Baixe a versão 4.3 ou superior.

### 1.1 Download

- Acesse https://godotengine.org/download/windows/
- Baixe a **Godot Engine — .NET desativado (versão padrão)**. O Sintia é um projeto GDScript puro (não usa C#), então a versão padrão basta. Se quiser a versão .NET, também funciona, mas exige instalar o SDK do .NET.
- Você terá um único executável compactado, algo como `Godot_v4.3-stable_win64.exe.zip`.

### 1.2 Extração

1. Crie a pasta `C:\Godot\`
2. Extraia o ZIP em `C:\Godot\`
3. Renomeie o executável para `Godot.exe` (opcional, facilita a vida)

### 1.3 Versão headless (opcional)

A versão **headless** (sem janela) serve para exportar por linha de comando em CI/CD, sem abrir o editor:

- Baixe `Godot_v4.3-stable_win64_console.exe` ou use a flag `--headless`:

```
C:\Godot\Godot.exe --headless --path C:\_mipiwa\Sintia --export-debug "Android" C:\_mipiwa\Sintia\build\Sintia_debug.apk
```

Para o dia a dia, você usará o editor normal.

### 1.4 Verificação

Abra o projeto:

```
C:\Godot\Godot.exe --path C:\_mipiwa\Sintia
```

Se o editor abrir com o projeto Sintia carregado, o Godot está pronto.

---

## 2. Instalação do Android Studio e configuração do SDK/NDK

O Godot não precisa do Android Studio em si, mas precisa do **SDK**, do **NDK**, do **JDK 17** e das **build tools** — e o Android Studio instala tudo isso de uma vez.

### 2.1 Download e instalação do Android Studio

1. Baixe em https://developer.android.com/studio
2. Execute o instalador e aceite o padrão (instala em `%LOCALAPPDATA%\Android\Sdk` por padrão, ex.: `C:\Users\SEU_USUARIO\AppData\Local\Android\Sdk`)
3. Anote esse caminho do SDK — você vai usá-lo nos passos seguintes.

### 2.2 Instalar os componentes que o Godot exige

Abra o Android Studio → **More Actions → SDK Manager** (ou `Tools → SDK Manager`) e instale:

- **SDK Platforms**: Android SDK Platform **34** (ou 33 — o Godot 4.3 funciona com ambas; a API 34 é a padrão das templates do Godot 4.3)
- **SDK Tools** (marque a caixa "Show Package Details"):
  - **Android SDK Build-Tools 34.0.0**
  - **Android SDK Platform-Tools**
  - **Android SDK Command-line Tools (latest)**
  - **NDK (Side by side)** → **26.1.10909125** (r26 é a versão recomendada pelo Godot 4.3; qualquer NDK 23+ geralmente funciona)
  - **Android SDK Tools (obsoleta)** — não é obrigatória

### 2.3 JDK

O Godot 4.3 exige **JDK 17**. O Android Studio já embute um (em `C:\Program Files\Android\Android Studio\jbr`), e é esse caminho que você apontará ao Godot. Se preferir um JDK separado, instale o [Temurin 17](https://adoptium.net/).

### 2.4 Templates de exportação do Godot (uma vez por versão do Godot)

No Godot: **Editor → Gerenciar Modelos de Exportação (Manage Export Templates)** → **Baixar e Instalar**. Sem isso, o Godot não consegue exportar para nenhuma plataforma.

---

## 3. Configuração do Android SDK/NDK no Godot

No Godot, abra **Editor → Configurações do Editor → Exportar → Android** (em inglês: *Editor → Editor Settings → Export → Android*). Preencha:

| Campo | Valor de exemplo |
|---|---|
| Java SDK Path | `C:\Program Files\Android\Android Studio\jbr` |
| Android SDK Path | `C:\Users\SEU_USUARIO\AppData\Local\Android\Sdk` |
| Debug Keystore | deixe vazio — o Godot gera `debug.keystore` automaticamente no primeiro uso (o preset de debug do projeto já aponta para `user://debug.keystore`) |

> Os campos "Keystore" dos presets de exportação ficam no **Projeto → Exportar**; o preset de debug do Sintia já está com `androiddebugkey` / `android` (keystore de debug padrão). Não mexa neles a menos que vá publicar na Play Store.

Depois, em **Projeto → Exportar**, confira se o preset **Android** aparece sem erros (ícone de alerta vermelho indica campo ausente na configuração do editor).

---

## 4. Ativação da Depuração USB no Galaxy

### 4.1 Desbloquear as Opções do desenvolvedor

1. No Galaxy, abra **Configurações → Sobre o telefone → Informações do software**
2. Toque **7 vezes** em **Número da versão / Versão do build (Build number)**
3. Confirme com o PIN/padrima do aparelho — aparecerá "Modo de desenvolvedor ativado"

### 4.2 Ativar a Depuração USB

1. **Configurações → Opções do desenvolvedor**
2. Ative **Depuração USB (USB debugging)**
3. (Opcional, ajuda em instalações) Ative também **Instalar via USB** e **Depuração USB (Configurações de segurança)** se aparecerem

### 4.3 Conectar e autorizar o PC

1. Conecte o Galaxy ao PC com o cabo USB (use cabo de dados, não só de carga)
2. No celular, selecione o modo USB **Transferência de arquivos / MTP**
3. Uma caixa **"Permitir depuração USB?"** aparecerá — marque **Sempre permitir deste computador** e toque em **Permitir**
4. No PC, confirme que o aparelho foi detectado:

```
adb devices
```

Saída esperada:

```
List of devices attached
R58Nxxxxxxx    device
```

> Se o `adb` não for reconhecido no terminal, adicione ao PATH: `C:\Users\SEU_USUARIO\AppData\Local\Android\Sdk\platform-tools` — ou use o caminho completo do executável.

---

## 5. Exportar o APK no Godot

1. No Godot: **Projeto → Exportar...**
2. Selecione o preset **Android** (Debug ou Release)
   - **Debug**: usa o preset `android_debug_export_preset.cfg` → gera `build/Sintia_debug.apk`. É o correto para testes.
   - **Release**: usa `android_release_export_preset.cfg` → gera `build/Sintia_release.apk`. Exige configurar um keystore próprio (só necessário para distribuição).
3. Confira o campo **Export Path** (deve estar `C:/_mipiwa/Sintia/build/Sintia_debug.apk`); crie a pasta `build` se não existir
4. Clique em **Exportar Projeto** (mantenha "Exportar com depuração" marcado para o preset Debug)
5. Aguarde — o Godot compila o APK. Ao final, o arquivo estará em `C:\_mipiwa\Sintia\build\Sintia_debug.apk`

Alternativa por linha de comando (com o editor fechado):

```
C:\Godot\Godot.exe --path C:\_mipiwa\Sintia --export-debug "Android" C:\_mipiwa\Sintia\build\Sintia_debug.apk
```

---

## 6. Instalar o APK no Galaxy via USB

Com o celular conectado e autorizado (passo 4.3):

```
adb install -r C:\_mipiwa\Sintia\build\Sintia_debug.apk
```

- `-r` reinstala preservando os dados, se o jogo já estiver instalado
- Saída esperada: `Success`

Se quiser instalar e já abrir o jogo:

```
adb install -r C:\_mipiwa\Sintia\build\Sintia_debug.apk && adb shell monkey -p <package_name> 1
```

> O nome do pacote (`package_name`) está no preset de exportação (`package/unique_name` em **Projeto → Exportar → Android**). Ajuste conforme o valor configurado.

Instalar arrastando o arquivo também funciona: copie `Sintia_debug.apk` para o celular no Explorador de Arquivos (modo MTP) e abra o APK no próprio celular (aceite "Instalar app desconhecido" quando pedido).

---

## 7. Verificar se o jogo rodou no Galaxy

1. No Galaxy, procure o ícone do **Sintia** na gaveta de apps e toque para abrir
2. Pela linha de comando, acompanhe os logs em tempo real:

```
adb logcat -s godot
```

Logs normais incluem linhas como `Godot Engine v4.3.stable.official...` e mensagens do `GameManager`. Se aparecer uma exceção Java ou crash nativo, veja a seção 8.

3. Para verificar se o processo está vivo:

```
adb shell pidof <package_name>
```

Um número na saída = o jogo está rodando.

4. Se o app fechar sozinho, capture o stack trace:

```
adb logcat *:E | findstr /i "sintia godot androidruntime"
```

---

## 8. Solução de problemas comuns

### 8.1 "SDK não encontrado" / campos com alerta em Projeto → Exportar → Android

- Confira o caminho em **Editor → Configurações → Exportar → Android → Android SDK Path**. Deve apontar para a raiz do SDK, **não** para `platform-tools` ou `build-tools`
- Confira o **Java SDK Path**: deve ser um JDK **17** (o JBR do Android Studio resolve)
- Instale as **Templates de exportação** (passo 2.4) — sem elas o preset Android nem aparece
- Reinstale os componentes do SDK Manager listados no passo 2.2 (Build-Tools 34, Platform-Tools, NDK 26)

### 8.2 O APK não instala (`INSTALL_FAILED_*`)

| Mensagem | Causa provável | Solução |
|---|---|---|
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Versão anterior assinada com outra chave | Desinstale antes: `adb uninstall <package_name>` |
| `INSTALL_PARSE_FAILED_NO_CERTIFICATES` | APK sem assinatura | Use o preset **Debug** (que já tem keystore de debug configurado) ou configure um keystore no preset Release |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` | Sem espaço | Libere espaço no celular |
| `Failed to install` sem detalhe | Depuração USB desativada / não autorizado | Rode `adb devices` — deve aparecer `device`, não `unauthorized` ou vazio |
| Cabo não transfere | Cabo só de carga | Troque por um cabo de dados |

### 8.3 O jogo instala mas não abre (fecha na hora)

- Veja o log: `adb logcat -s godot` e procure por `FATAL EXCEPTION` ou `SIGSEGV`
- **API de destino**: se o celular exige versões recentes do Android, exporte com **Minimum SDK** compatível (no preset: `min_sdk` — 21 é seguro para a maioria dos Galaxys) e **Target SDK** 33+
- **Arquitetura**: no preset de exportação, em *Architectures*, garanta que **arm64-v8a** está marcado (todos os Galaxy modernos são arm64); ativar `armeabi-v7a` também cobre aparelhos antigos
- **Permissões**: o preset já pede `INTERNET` e `WRITE_EXTERNAL_STORAGE`; se o jogo travar ao iniciar por falta de rede (autoloads que acessam rede), teste com Wi-Fi/dados ligados
- **Texturas**: se a tela ficar preta, confirme no preset que o formato de textura é padrão (ETC2/ASTC); o Galaxy usa ETC2/ASTC
- Reinstale limpo: desinstale o app, exporte de novo e instale novamente

### 8.4 `adb` não é reconhecido no terminal

Adicione ao PATH do Windows:
`C:\Users\SEU_USUARIO\AppData\Local\Android\Sdk\platform-tools`
(reabra o terminal depois de editar o PATH)

### 8.5 O celular aparece como `unauthorized`

Toque em **Revogar permissões de depuração USB** nas Opções do desenvolvedor, desconecte e reconecte o cabo, e aceite a caixa "Sempre permitir deste computador" novamente.

### 8.6 Godot reclama de "Keystore" ao exportar Debug

O preset de debug do Sintia usa `user://debug.keystore` — o Godot cria esse arquivo sozinho no primeiro export. Se ele pedir senha sem ter criado, rode um export uma vez mais ou gere o keystore de debug com o próprio Android Studio (**Build → Generate Signed Bundle → Create new**).

---

## Checklist final

- [ ] Godot 4.3 instalado e templates de exportação baixados
- [ ] Android Studio + SDK/NDK 26 + Build-Tools 34 + JDK 17 instalados
- [ ] Caminhos do SDK/Java configurados no Godot (Editor → Configurações)
- [ ] Depuração USB ativada e PC autorizado (`adb devices` mostra `device`)
- [ ] `Sintia_debug.apk` gerado em `build/`
- [ ] `adb install -r build\Sintia_debug.apk` → `Success`
- [ ] Ícone do Sintia abre no Galaxy e `adb logcat -s godot` mostra o engine rodando
