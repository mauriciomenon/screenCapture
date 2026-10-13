# Plano de implementacao ScreenCapture

> Execucao por etapas, testes focados e revisao independente ao final. Plano aprovado pelo usuario no chat antes de criar arquivos, main e repositorios privados.

**Objetivo:** app macOS somente na barra de menus para imagem e OCR de area da tela, janela e monitor.

**Arquitetura:** SwiftUI/AppKit para interface; screencapture via Process para selecao nativa; Vision local para OCR. Captura, preferencias e saida de imagem separadas. Uma operacao por vez, sem gravacao continua ou dependencias externas.

**Tecnologias:** Swift 6.4, SwiftPM, MenuBarExtra, NSPasteboard, NSOpenPanel, ImageIO e Vision.

**Especificacao:** pedido e plano aprovado no chat; requisitos reproduzidos abaixo para permitir retomada.

## Restricoes e comportamento

- macOS 14+, arm64 e x86_64; teste real na maquina arm64 disponivel.
- Imagem e texto oferecem area da tela, janela individual e um monitor.
- Atrasos 0, 3, 5 e 10 segundos; validar a ordem real do temporizador nativo.
- Copiar e salvar imagens habilitados por padrao; PNG padrao, JPG opcional.
- Primeiro uso pede pasta e sugere Downloads. Cancelar nao escolhe destino silenciosamente.
- Modo texto copia e salva TXT por padrao, mantendo PNG original na pasta escolhida. OCR vazio preserva clipboard e PNG.
- Sem sobrescrever arquivos existentes; falhas visiveis; cancelamento nao e sucesso.
- Interface localizada em pt-BR/en-US/es-AR, com acentos naturais nos recursos. Codigo, documentos e mensagens tecnicas permanecem ASCII; recursos usam escapes Unicode. Idioma do app e independente do OCR.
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

Interfaces: TextRecognition.recognize(in: URL, languages: [OCRLanguage]) async throws -> String;
ImageOutput.save(source: URL, directory: URL, format: CaptureFormat) async throws -> URL.

- [x] Testar persistencia de preferencias, pasta ausente, PNG/JPG, colisao e OCR sintetico.
- [x] Executar os testes antes da implementacao e observar falhas reais.
- [x] Implementar preferencias, escolha inicial, menu e saidas; nao bloquear a interface.
- [x] Executar swift test; historico de 31 testes em sete suites, ampliado para 36 testes em oito suites na rodada de idiomas.
- [ ] Completar a matriz visual imagem/texto por modo e atraso.
- [ ] Medir CPU/RAM ocioso e em operacao; commit atomico quando utilizavel.

## Etapa 3: validacao e entrega privada

Arquivos: README.md, RECOVERY_BACKLOG.md e CHANGELOG.md.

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
- Pendencias reais: area da tela, atrasos de 3/10 segundos, temporizadores nos modos interativos, Escape, Control, varios monitores, atalhos fisicos entre apps, Mac Intel e macOS 14. A captura real de tela e janela e o OCR final de tela foram aprovados; a matriz completa permanece parcial.
- Amostra final do app ocioso apos as capturas: CPU 0,0%, RSS 89616 KB, processo em espera. O benchmark de OCR mediu pico fisico de 226 MiB; nao substitui medicao prolongada da interface em uso.

## Rodada 0.2.0, build 4, em 2026-10-13

- Pedido explicito: atualizar documentos, versao, tag e releases; investigar atalhos relatados como inoperantes. Nenhuma tag ou release anterior foi encontrada. A versao 0.2.0 usa a tag `v0.2.0`, com ZIP universal e SHA256 no [GitHub](https://github.com/mauriciomenon/screenCapture/releases/tag/v0.2.0) e [GitLab](https://gitlab.com/mauricio.menon/screenCapture/-/releases/v0.2.0).
- Idioma do app: 74 chaves equivalentes em pt-BR/en-US/es-AR, menus imediatos e preferencias persistidas. Alguns controles nativos usam o idioma escolhido somente apos reabrir. Troca real PT -> EN -> ES e persistencia EN apos reiniciar verificadas. OCR mantido em pt-BR/es-ES/en-US, independente da interface.
- Icone e Sobre nativo preservam autoria humana e links GitHub/GitLab. Nenhuma atribuicao de autoria a ferramentas ou modelos.
- Validacao automatizada da rodada de idiomas: 36 testes em oito suites; pacote universal arm64/x86_64, SwiftLint estrito, ShellCheck e plutil aprovados.
- Verificacao estatica atual: Semgrep, 58 regras em 13 Sources, zero achados e zero erros; Gitleaks, dois novos commits, zero segredos.
- Atalhos Carbon: o commit `1013937` usa `GetEventDispatcherTarget` no manipulador e no registro, `kEventHotKeyExclusive` e logs 6/6. O callback agenda Task no MainActor antes do modal, sem capturar EventRef. Teste isolado recebeu seis de seis comandos nos alvos application e dispatcher. Entrada segura desativada, zero conflitos simbolicos e seis registros anteriores sem erro. Os tres atalhos fisicos de imagem passaram no app Applications; o usuario confirmou tela inteira e os logs/arquivos confirmaram tambem janela e area. Continuam pendentes os tres atalhos de texto com Shift.
- Evidencia fisica: `.build/evidence/release-0.2.0-app.log` registra id3/display em 09:35:09, id2/window em 09:35:28 e id1/region em 09:35:33. Foram gerados em Downloads `Captura-2026-10-13_09-35-09-18F662BD.png` (3790041 bytes), `Captura-2026-10-13_09-35-30-1EDAFF7D.png` (4157326 bytes) e `Captura-2026-10-13_09-35-37-3FC90D7E.png` (951982 bytes).
- Dimensoes verificadas: tela inteira 4112x2658, janela 4106x2340 e area 2000x2566. NSPasteboard confirmou PNG identico ao ultimo arquivo de area, com 951982 bytes. Sobre 0.2.0 (4), icone e links verificados em `.build/evidence/release-0.2.0-about.png`. Commits `7aa303f` e `1013937` enviados ao GitHub e GitLab.
- Socket Security do commit `1013937` aprovado. Amostra ociosa da copia instalada: CPU 0,0%, RSS 123024 KB; isso nao substitui medicao prolongada em operacao.
- A recompilacao ad-hoc provocou recusa da permissao de captura. O pacote final universal 0.2.0, build 4, foi instalado em `/Applications/ScreenCapture.app`, com processo confirmado nesse caminho. A copia de Applications foi adicionada pela interface de privacidade e o app foi encerrado/reaberto. Captura real de tela inteira pelo menu, sem atraso, gerou `Downloads/Captura-2026-10-13_09-33-45-291CE7A1.png`, com 5406473 bytes. Evidencias anteriores preservadas.
- Revisao do snapshot `7aa303f`: tres modelos concluiram relatorios, Claude Opus 5.5, Gemini 3.8 Flash e Composer 2.5; nao houve aprovacao da correcao posterior dos atalhos por esses relatorios. CodeRabbit e Bito sao ferramentas de revisao via skills/binarios, fora da contagem de modelos. CodeRabbit falhou por WebSocket; Bito CLI 1.0.2 foi interrompido por escopo divergente, 25 arquivos contra 22 autorizados, sem parecer e sem modelo divulgado. Grok falhou por 402/creditos e Kimi 3 por limite de requisicoes; substituicoes e falhas nao foram contadas como aprovacao. Evidencias locais em `.build/evidence/external-audit-7aa303f/`.
- Pendencias confirmadas na revisao: fluxo sem arquivo mostra alerta, exigindo medir Escape/Control; TextLayout compara eixos normalizados e pode separar paragrafos diferentemente conforme a proporcao da imagem. Demais limites de plataforma, monitores e temporizadores continuam no backlog.

## Rodada 0.50, em 2026-10-13

- Pedido explicito: usar Hermes, Pi, OMP e Devin tambem; adotar versoes como 0.50, 0.51 e 0.52, sem numero de compilacao visivel entre parenteses.
- Impacto: Info.plist, opcao nativa do painel Sobre, documentos e pacote instalado. Captura, OCR, preferencias e atalhos mantidos.
- Implementacao: versao publica 0.50 e opcao `.version` vazia no painel Sobre do AppKit. Numero interno de compilacao continua crescente, sem aparecer no painel.
- Validacao local: 36 testes em oito suites, SwiftLint estrito, pacote universal, plist e assinatura aprovados. Sobre 0.50, icone e links conferidos na copia de Applications; evidencia `.build/evidence/release-0.50-about.png`.
- Captura 0.50: permissao renovada pela interface do macOS, com confirmacao nativa. PNG de tela inteira `Captura-2026-10-13_10-04-18-FA6B89B4.png`, 4112x2658, 5145885 bytes e clipboard identico. Processo da copia instalada confirmado, amostra ociosa 0,0% CPU e RSS 102464 KB.
- Revisao: Pi e OMP concluiram tres pareceres usando Gemini 3.8 Flash por OpenRouter/Antigravity e Composer 2.5 por Cursor; nenhum defeito concreto. A primeira rota Pi falhou por conexao e foi substituida. Hermes e Devin tiveram descoberta local, mas nao revisaram: isolamento temporario desloca autenticacao; regras/plugins de Devin tambem nao tiveram desativacao comprovada. Nao houve copia de credenciais, novo login ou envio de pacote por essas duas ferramentas. Metadados em `.build/evidence/external-audit-074a-version050/`.
- Tag de distribuicao `v0.50`, com ZIP universal e SHA256 nos dois repositorios privados. As tags anteriores permanecem como historico.

Proxima atividade: validar os atalhos fisicos de texto com Shift e concluir a matriz restante no pacote final.
