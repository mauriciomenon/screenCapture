# Plano de implementacao ScreenCapture

> Execucao por etapas, testes focados e revisao independente ao final. Plano aprovado pelo usuario no chat antes de criar arquivos, main e repositorios privados.

**Objetivo:** app macOS somente na barra de menus para imagem e OCR de retangulo, janela e monitor.

**Arquitetura:** SwiftUI/AppKit para interface; screencapture via Process para selecao nativa; Vision local para OCR. Captura, preferencias e saida de imagem separadas. Uma operacao por vez, sem gravacao continua ou dependencias externas.

**Tecnologias:** Swift 6.4, SwiftPM, MenuBarExtra, NSPasteboard, NSOpenPanel, ImageIO e Vision.

**Especificacao:** pedido e plano aprovado no chat; requisitos reproduzidos abaixo para permitir retomada.

## Restricoes e comportamento

- macOS 14+, arm64 e x86_64; teste real na maquina arm64 disponivel.
- Imagem e texto oferecem retangulo, janela individual e um monitor.
- Atrasos 0, 3, 5 e 10 segundos; validar a ordem real do temporizador nativo.
- Copiar e salvar imagens habilitados por padrao; PNG padrao, JPG opcional.
- Primeiro uso pede pasta e sugere Downloads. Cancelar nao escolhe destino silenciosamente.
- Modo texto copia apenas texto e remove a imagem temporaria. OCR vazio preserva clipboard.
- Sem sobrescrever arquivos existentes; falhas visiveis; cancelamento nao e sucesso.
- Interface e mensagens tecnicas em portugues sem acentos; identificadores tecnicos convencionais.
- Preservar autoria humana Git, sem trailers ou atribuicao a ferramentas.
- Repos privados mauriciomenon/screenCapture (GitHub) e mauricio.menon/screenCapture (GitLab), main, remotos origin/gitlab.
- Nenhuma branch adicional, PR/MR, worktree, merge ou mudanca de configuracao global.

## Pontos de revisao

1. Escape, Control e permissao negada: diferenciar cancelamento, redirecionamento e erro.
2. Timer e selecao: medir resultado real, sem supor que -T funciona com -i.
3. Pasta removida/sem acesso e colisao: informar falha sem sobrescrever ou mudar destino.
4. Cliques concorrentes e saida durante captura/OCR: nao deixar processo preso ou resultado tardio.
5. Retina, monitores adicionais e OCR sem texto: preservar escala, monitor escolhido e clipboard.

## Etapa 1: captura nativa e aplicativo minimo

Arquivos: Package.swift, Sources/ScreenCapture/CaptureService.swift, CaptureTypes.swift,
ScreenCaptureApp.swift, Resources/Info.plist, Scripts/package_app.sh,
Tests/ScreenCaptureTests/CaptureServiceTests.swift.

Interfaces: CaptureMode (region, window, display), CaptureFormat (png, jpg),
CaptureService.capture(mode:display:delay:to:) async throws; cancel() no ator principal.

- [x] Testar falhas de processo, cancelamento e exclusao mutua antes de completar o fluxo.
- [x] Executar swift test e verificar falha pelo comportamento ausente.
- [x] Implementar captura usando argumentos diretos e espera assincrona.
- [ ] Empacotar .app com LSUIElement, testar 3 modos, atrasos, Escape e Control.
- [ ] Compilar/testar; registrar evidencia; commit atomico quando utilizavel.

## Etapa 2: preferencias, imagens e OCR

Arquivos: Sources/ScreenCapture/Preferences.swift, CaptureController.swift,
TextRecognition.swift, ImageOutput.swift, testes correspondentes.

Interfaces: TextRecognition.recognize(in: URL) async throws -> String;
ImageOutput.save(source: URL, directory: URL, format: CaptureFormat) async throws -> URL.

- [x] Testar persistencia de preferencias, pasta ausente, PNG/JPG, colisao e OCR sintetico.
- [x] Executar os testes antes da implementacao e observar falhas reais.
- [x] Implementar preferencias, escolha inicial, menu e saidas; nao bloquear a interface.
- [ ] Executar swift test e a matriz visual imagem/texto por modo e atraso.
- [ ] Medir CPU/RAM ocioso e em operacao; commit atomico quando utilizavel.

## Etapa 3: validacao e entrega privada

Arquivos: README.md e RECOVERY_BACKLOG.md quando houver pendencias.

- [x] swift build/test, SwiftLint, ShellCheck, plutil, verificacao de assinatura e compilacao x86_64.
- [x] Verificar segredos com gitleaks, trufflehog e detect-secrets; semgrep no escopo suportado.
- [x] Registrar ferramentas de Python/C++/QML/PowerShell como nao aplicaveis se nao houver esses arquivos.
- [x] Revisao independente do codigo e correcoes focadas com testes de regressao.
- [ ] Criar repositorios privados, confirmar visibilidade, enviar commits e comparar SHA dos remotos.
- [ ] Relatorio com o que foi entregue, evidencias, limites e proxima atividade.

## Registro de execucao

- 2026-10-12: workspace vazio confirmado; main iniciada apos aprovacao explicita. Swift 6.4 e Xcode 27 locais.
- Decisao: executar na pasta e main aprovadas, sem worktree; plano e registro neste arquivo para manter o projeto pequeno.
- Implementados os tres modos para imagem/texto, preferencias persistidas, saida PNG/JPG, clipboard e OCR local.
- 18 testes Swift Testing passaram; incluem imagens sinteticas, OCR, clipboard sem texto, falha de processo e cancelamento. Teste de cancelamento cobre cancelamento do servico e da Task.
- Binario universal arm64/x86_64 confirmado com lipo; vtool confirma macOS minimo 14.0. Assinatura local e plist verificados.
- SwiftLint estrito e ShellCheck sem ocorrencias. Semgrep: 58 regras Swift, oito arquivos, nenhuma ocorrencia. Gitleaks, TruffleHog e detect-secrets sem segredos detectados. Ferramentas exclusivas de Python, C++, QML e PowerShell nao se aplicam a este projeto Swift/Bash.
- Revisao independente: 16 arquivos, 909 linhas, tres observacoes menores. Corrigidos status vazio no cancelamento e preservacao de bundle antigo no empacotamento. A hipotese de cancelamento antes de registrar Process nao se confirmou: registro e manipulador sao serializados no MainActor; o manipulador verifica a identidade do processo.
- Escolha de pasta observada visualmente com Downloads sugerida; app compilado exibido no Finder. A automacao nao consegue inspecionar a barra de menus sem janela. Usuario informou permissao de tela liberada; matriz de captura real ainda pendente.
- Amostra ociosa do app: CPU 0,0%, RSS 97248 KB. Consumo durante captura e multiplos monitores nao medido.
- Estado desta entrega: implementacao inicial e validacao automatizada entregues; homologacao visual completa parcial. Pendencias em RECOVERY_BACKLOG.md.
