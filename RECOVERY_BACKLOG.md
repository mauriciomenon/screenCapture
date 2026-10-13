# Validacoes pendentes

Estado de 2026-10-13: versao 0.50, instalada em `/Applications/ScreenCapture.app`. Tag `v0.50` e downloads no [GitHub](https://github.com/mauriciomenon/screenCapture/releases/tag/v0.50) e [GitLab](https://gitlab.com/mauricio.menon/screenCapture/-/releases/v0.50). Os testes anteriores de captura foram preservados e estao identificados abaixo.

- [x] Validar captura real de tela inteira e janela, com clipboard de imagem.
- [x] Validar OCR real de tela inteira: TXT de 2997 bytes, clipboard identico, linhas de ate 100 caracteres, sem tres quebras consecutivas e PNG original preservado.
- [x] Validar menu nativo e navegacao por setas; a automacao alternativa KimiCU superou a limitacao inicial de inspecao da barra de menus.
- [x] Confirmar Downloads como destino final e registrar atalhos globais sem erro.
- [x] Validar tela inteira sem atraso e com cinco segundos: arquivo criado 5,623 s apos o clique, sem arquivo imediato e com clipboard PNG identico. Temporizador devolvido a zero pelo menu e confirmado nas preferencias.
- [x] Validar 74 chaves em pt-BR/en-US/es-AR, troca real PT -> EN -> ES e persistencia EN apos reiniciar, mantendo o OCR independente em pt-BR/es-ES/en-US.
- [x] Receber seis de seis comandos em teste isolado Carbon pelos alvos application e dispatcher; isso verifica o caminho de eventos sinteticos.
- [x] Renovar a permissao do pacote final pela interface do macOS, adicionando `/Applications/ScreenCapture.app` e encerrando/reabrindo. Processo confirmado nesse caminho; captura de tela inteira sem atraso pelo menu gerou `Downloads/Captura-2026-10-13_09-33-45-291CE7A1.png`, com 5406473 bytes.
- [x] Validar os tres atalhos fisicos de imagem na copia de Applications: tela inteira 4112x2658, janela 4106x2340 e area 2000x2566, com callbacks e PNGs correspondentes. Clipboard PNG identico ao ultimo arquivo de area, com 951982 bytes.
- [x] Conferir Sobre 0.50 sem sufixo de compilacao, icone e links dos repositorios; evidencia local em `.build/evidence/release-0.50-about.png`. O painel continua nativo.
- [x] Renovar a permissao da copia 0.50 pela interface do macOS e repetir tela inteira: `Captura-2026-10-13_10-04-18-FA6B89B4.png`, 4112x2658, 5145885 bytes, clipboard identico.
- [ ] Concluir revisoes por Hermes e Devin quando for possivel autenticar a configuracao isolada sem copiar credenciais ou carregar regras/plugins fora do escopo. A descoberta local nao gerou parecer nem enviou codigo por essas ferramentas.
- [ ] Concluir as combinacoes OCR ainda nao exercitadas na matriz dos tres modos.
- [ ] Validar atrasos de 3/10 segundos e temporizadores nos modos interativos, incluindo a ordem entre selecao e captura.
- [ ] Medir Escape e Control no seletor nativo. O fluxo sem arquivo gera alerta; confirmar cada gesto, clipboard e arquivos antes de ajustar o tratamento.
- [ ] Validar os tres atalhos fisicos de texto com Shift, menu fechado e outro aplicativo ativo; exercitar tambem a mensagem de conflito com uma combinacao ocupada.
- [ ] Corrigir a comparacao entre eixos normalizados em TextLayout: a separacao de paragrafos muda com a proporcao da imagem, conforme reproducao confirmada na revisao. Acrescentar regressao para proporcoes diferentes.
- [ ] Validar escolha de monitor e captura com varios monitores, incluindo escalas e disposicoes diferentes.
- [ ] Executar o app em Mac Intel; a compilacao x86_64 isoladamente nao valida o comportamento em execucao.
- [ ] Executar o app no macOS 14, versao minima declarada.
- [x] Migrar o empacotamento para SwiftBuild padrao do Swift 6.4; compilacao isolada arm64/x86_64 e macOS minimo 14.0 confirmados.

Rodada 0.50: 36 testes em oito suites, pacote universal arm64/x86_64, SwiftLint estrito, plist e assinatura aprovados. A rodada de idiomas tambem incluiu ShellCheck. Historico anterior: 31 testes em sete suites, assinatura local e verificadores de segredos aprovados; Semgrep analisou 19 arquivos sem achados, com analise sintatica parcial de quatro testes por `#expect`.

Verificacao atual: Semgrep, 58 regras em 13 Sources, zero achados e zero erros. Gitleaks, dois novos commits, zero segredos.

No diagnostico de atalhos, a entrada segura estava desativada, nao havia conflitos com atalhos simbolicos do macOS e seis registros haviam passado antes do ajuste exclusivo. O commit `1013937` passou a usar `GetEventDispatcherTarget` no manipulador e no registro, com `kEventHotKeyExclusive` e logs 6/6. O callback agenda uma Task no MainActor antes de abrir o modal, sem capturar EventRef. O usuario confirmou a captura de tela inteira por atalho fisico. O log `.build/evidence/release-0.2.0-app.log` registra id3/tela as 09:35:09, id2/janela as 09:35:28 e id1/area as 09:35:33; surgiram os PNGs `09-35-09-18F662BD` (3790041 bytes), `09-35-30-1EDAFF7D` (4157326 bytes) e `09-35-37-3FC90D7E` (951982 bytes), todos com prefixo `Captura-2026-10-13_` em Downloads.

Revisao externa do snapshot `7aa303f`: tres modelos concluiram relatorios, Claude Opus 5.5, Gemini 3.8 Flash e Composer 2.5. Esses relatorios nao aprovam a correcao posterior dos atalhos. CodeRabbit e Bito sao ferramentas de revisao via skills/binarios, fora da contagem de modelos. CodeRabbit falhou por WebSocket; Bito CLI 1.0.2 foi interrompido por divergencia de escopo, 25 arquivos contra 22 autorizados, sem parecer e sem modelo divulgado. Grok retornou 402 por falta de creditos e Kimi 3 atingiu limite de requisicoes. Substituicoes e tentativas sem relatorio nao contam como aprovacao. Detalhes locais: `.build/evidence/external-audit-7aa303f/`.

Revisao 0.50: Pi/OpenRouter/Gemini 3.8 Flash, OMP/Google Antigravity/Gemini 3.8 Flash e OMP/Cursor/Composer 2.5 concluiram pareceres sem defeito concreto. A primeira rota Pi/Opencodex falhou por conexao e foi substituida; exit 0 acompanhado de erro nao foi contado como sucesso. Hermes e Devin ficaram parciais pelos limites acima. A duvida sobre parenteses vazios foi encerrada pela captura real do painel Sobre. Evidencias locais: `.build/evidence/external-audit-074a-version050/`.

Historico de permissao: a autorizacao do pacote anterior foi renovada pela interface do macOS, removendo somente a entrada antiga de ScreenCapture e adicionando o pacote autorizado. A recompilacao ad-hoc exigiu nova autorizacao; a copia final de Applications foi adicionada e reaberta pela mesma interface. Nao houve edicao direta da base de permissoes.

Assinatura Developer ID e notarizacao para distribuicao ficam fora da entrega local.

Proxima atividade: validar os atalhos fisicos de texto com Shift e a matriz restante no pacote final.
