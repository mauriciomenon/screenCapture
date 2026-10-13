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
- Modo texto copia e salva TXT por padrao, mantendo PNG original na pasta escolhida. OCR vazio preserva clipboard e PNG.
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
- [x] Empacotar .app com LSUIElement, binario universal e assinatura local verificados.
- [ ] Completar os tres modos, atrasos, Escape e Control na matriz visual.
- [x] Compilar/testar, registrar evidencia e criar commit atomico do app.

## Etapa 2: preferencias, imagens e OCR

Arquivos: Sources/ScreenCapture/Preferences.swift, CaptureController.swift,
TextRecognition.swift, ImageOutput.swift, testes correspondentes.

Interfaces: TextRecognition.recognize(in: URL) async throws -> String;
ImageOutput.save(source: URL, directory: URL, format: CaptureFormat) async throws -> URL.

- [x] Testar persistencia de preferencias, pasta ausente, PNG/JPG, colisao e OCR sintetico.
- [x] Executar os testes antes da implementacao e observar falhas reais.
- [x] Implementar preferencias, escolha inicial, menu e saidas; nao bloquear a interface.
- [x] Executar swift test; 31 testes em sete suites passaram na rodada final.
- [ ] Completar a matriz visual imagem/texto por modo e atraso.
- [ ] Medir CPU/RAM ocioso e em operacao; commit atomico quando utilizavel.

## Etapa 3: validacao e entrega privada

Arquivos: README.md e RECOVERY_BACKLOG.md quando houver pendencias.

- [x] swift build/test, SwiftLint, ShellCheck, plutil, verificacao de assinatura e compilacao x86_64.
- [x] Verificar segredos com gitleaks, trufflehog e detect-secrets; semgrep no escopo suportado.
- [x] Registrar ferramentas de Python/C++/QML/PowerShell como nao aplicaveis se nao houver esses arquivos.
- [x] Revisao independente do codigo e correcoes focadas com testes de regressao.
- [x] Criar repositorios GitHub/GitLab e confirmar visibilidade privada.
- [x] Enviar o slice funcional final e comparar SHA dos remotos.
- [x] Registrar entrega, evidencias, limites e proxima atividade no README e backlog.

## Registro de execucao

- 2026-10-12: workspace vazio confirmado; main iniciada apos aprovacao explicita. Swift 6.4 e Xcode 27 locais.
- Decisao: executar na pasta e main aprovadas, sem worktree; plano e registro neste arquivo para manter o projeto pequeno.
- Implementados os tres modos para imagem/texto, preferencias persistidas, saida PNG/JPG, clipboard e OCR local.
- 18 testes Swift Testing passaram; incluem imagens sinteticas, OCR, clipboard sem texto, falha de processo e cancelamento. Teste de cancelamento cobre cancelamento do servico e da Task.
- Binario universal arm64/x86_64 confirmado com lipo; vtool confirma macOS minimo 14.0. Assinatura local e plist verificados.
- SwiftLint estrito e ShellCheck sem ocorrencias. Semgrep: 58 regras Swift, oito arquivos, nenhuma ocorrencia. Gitleaks, TruffleHog e detect-secrets sem segredos detectados. Ferramentas exclusivas de Python, C++, QML e PowerShell nao se aplicam a este projeto Swift/Bash.
- Revisao independente: 16 arquivos, 909 linhas, tres observacoes menores. Corrigidos status vazio no cancelamento e preservacao de bundle antigo no empacotamento. A hipotese de cancelamento antes de registrar Process nao se confirmou: registro e manipulador sao serializados no MainActor; o manipulador verifica a identidade do processo.
- Validacao inicial: escolha de pasta observada com Downloads sugerida; app compilado exibido no Finder. A automacao inicialmente nao conseguiu inspecionar a barra de menus sem janela. Usuario informou permissao de tela liberada; a matriz real estava pendente naquela etapa.
- Amostra ociosa do app: CPU 0,0%, RSS 97248 KB. Consumo durante captura e multiplos monitores nao medido.
- Estado da entrega inicial: implementacao e validacao automatizada entregues; homologacao visual completa parcial. Pendencias em RECOVERY_BACKLOG.md.
- Novo pedido explicito: configuracoes em Ajustes; seis acoes diretas, setas e atalhos globais; idiomas PT/ES/EN em combinacoes de 1 a 3; paragrafos e limite de linha; salvar TXT, copiar e preservar PNG original por padrao.
- Impacto: menu, preferencias, registro de atalhos Carbon, OCR/layout, saida TXT e controle de gravacao. Nenhuma dependencia externa adicionada. Testes cobrem as sete combinacoes de idiomas, preservacao de acentos, paragrafos/listas, ausencia de sobrescrita e PNG original inalterado.
- Captura real: PNG de tela inteira 4112x2658 e janela 4238x2802 com sombra; clipboard de imagem confirmado. OCR real encontrou texto sintetico conhecido na tela. Nenhuma captura ou conteudo pessoal foi incluido no Git.
- Benchmark final de OCR: primeira chamada 27,457 s; repeticao do mesmo binario 0,311 s; cancelamento 0,030 s. O custo frio foi observado tambem sem deteccao automatica; nao atribuido exclusivamente aos idiomas.
- Revisao incremental independente: 12 arquivos, uma observacao trivial sobre limite fixo de atalhos; limite passou a derivar da quantidade de atalhos.
- Rodada final: 31 testes em sete suites passaram. Empacotamento universal e assinatura local verificados; SwiftLint estrito e ShellCheck passaram. Gitleaks, TruffleHog e detect-secrets sem achados.
- Semgrep final: 19 arquivos, zero achados. Quatro arquivos de testes tiveram analise sintatica parcial por `#expect`; nenhum erro nos Sources. Essa limitacao reduz a cobertura estatica dos testes, sem invalidar sua execucao.
- Menu nativo e navegacao por setas verificados pelo MCP alternativo KimiCU, superando a limitacao inicial. Evidencia local: `.build/evidence/menu-final.png`. Atalhos registrados sem erro; teclas fisicas entre aplicativos ainda nao verificadas.
- OCR final de tela inteira: `.build/evidence/Captura-2026-10-12_23-20-23-07CA217D.txt`, 2997 bytes, clipboard exatamente igual, linha maxima de 100 caracteres e sem tres quebras consecutivas. PNG original preservado com o mesmo nome base. Downloads confirmado como destino. Evidencias e conteudo pessoal permanecem fora do Git.
- TCC: o pacote ad-hoc exigiu remover somente a entrada antiga ScreenCapture pela interface, adicionar o pacote atual autorizado e reabrir. Nao houve edicao direta da base de permissoes. Assinatura Developer ID e notarizacao nao fazem parte da entrega local.
- Repositorios privados criados e visibilidade verificada nos dois provedores. Commit funcional `825eb302e2ff6f1feb1060136c98eee5d95929e9` enviado e confirmado nas duas branches main. GitHub: Socket Security concluiu com sucesso. GitLab: nenhum pipeline registrado para esse commit.
- Temporizador real de tela inteira: cinco segundos pelo menu, arquivo `Captura-2026-10-12_23-24-48-B9B8CECD.png` em Downloads, 2060638 bytes e clipboard PNG identico. Clique em 1791858283137 ms e arquivo criado em 1791858288760 ms, diferenca de 5,623 s; nenhum arquivo imediatamente apos o clique. Tela inteira sem atraso e com cinco segundos verificadas. Temporizador devolvido a zero pelo menu e confirmado por `defaults read`.
- Pendencias reais: retangulo, atrasos de 3/10 segundos, temporizadores nos modos interativos, Escape, Control, varios monitores, atalhos fisicos entre apps, Mac Intel e macOS 14. A captura real de tela e janela e o OCR final de tela foram aprovados; a matriz completa permanece parcial.
- Amostra final do app ocioso apos as capturas: CPU 0,0%, RSS 89616 KB, processo em espera. O benchmark de OCR mediu pico fisico de 226 MiB; nao substitui medicao prolongada da interface em uso.
