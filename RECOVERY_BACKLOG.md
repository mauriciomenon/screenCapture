# Validacoes pendentes

Estado de 2026-10-14: versao 0.53 com correcao local do duplo clique instalada em `/Applications`. A tag `v0.53` e seus downloads no [GitHub](https://github.com/mauriciomenon/screenCapture/releases/tag/v0.53) e [GitLab](https://gitlab.com/mauricio.menon/screenCapture/-/releases/v0.53) preservam o pacote publicado anteriormente. Os testes anteriores de captura foram preservados e estao identificados abaixo.

- [x] Validar por testes as sete escolhas do clique, persistencia, seis acoes e fallback para Desativado.
- [x] Validar por testes que duplo clique, botao direito, Control-clique e ativacao sem mouse abrem menu sem capturar; cancelar ao encerrar ou ao mudar de preferencia e revalidar estado ocupado.
- [x] Confirmar no macOS 27 que o NSStatusBarButton com menu nil e as quatro mascaras de eventos encaminha o clique direito ao target. Teste isolado com eventos locais ao processo, sem capturas ou entrada global; nao substitui o teste fisico no app.
- [x] Conferir o menu com a acao desativada e a persistencia da escolha apos reiniciar a copia instalada.
- [x] Reproduzir na interface dois cliques que chegam com contagem 1 e corrigir a deteccao pelo intervalo do macOS. Na copia corrigida, duplo clique abriu o menu sem captura; clique esquerdo seguido de direito cancelou a acao pendente. Ensaios com eventos de mouse do sistema no macOS 27.0.1.
- [x] Executar captura por clique simples na copia 0.53 anterior a correcao: PNG 4112x2658 e bytes identicos na area de transferencia.
- [x] Validar a captura por clique simples na copia corrigida apos renovar somente sua entrada de Gravacao de Tela: um PNG 4112x2658, 4994622 bytes, com clipboard identico. Duplo clique posterior abriu o menu sem gerar outro arquivo. Preferencias de teste restauradas, com acao desativada.
- [ ] Homologar o caminho anterior em macOS 14.0 a 14.3 e a integracao nativa em macOS 14.4; verificar navegacao por teclado e VoiceOver nessas versoes.

- [x] Validar captura real de tela inteira e janela, com clipboard de imagem.
- [x] Validar OCR real de tela inteira: TXT de 2997 bytes, clipboard identico, linhas de ate 100 caracteres, sem tres quebras consecutivas e PNG original preservado.
- [x] Validar menu nativo e navegacao por setas.
- [x] Confirmar Downloads como destino final e registrar atalhos globais sem erro.
- [x] Validar tela inteira sem atraso e com cinco segundos: arquivo criado 5,623 s apos o clique, sem arquivo imediato e com clipboard PNG identico. Temporizador devolvido a zero pelo menu e confirmado nas preferencias.
- [x] Validar 74 chaves em pt-BR/en-US/es-AR, troca real PT -> EN -> ES e persistencia EN apos reiniciar, mantendo o OCR independente em pt-BR/es-ES/en-US.
- [x] Receber seis de seis comandos em teste isolado Carbon pelos alvos application e dispatcher; isso verifica o caminho de eventos sinteticos.
- [x] Renovar a permissao do pacote final pela interface do macOS, adicionando `/Applications/ScreenCapture.app` e encerrando/reabrindo. Processo confirmado nesse caminho; captura de tela inteira sem atraso pelo menu gerou `Downloads/Captura-2026-10-13_09-33-45-291CE7A1.png`, com 5406473 bytes.
- [x] Validar os tres atalhos fisicos de imagem na copia de Applications: tela inteira 4112x2658, janela 4106x2340 e area 2000x2566, com callbacks e PNGs correspondentes. Clipboard PNG identico ao ultimo arquivo de area, com 951982 bytes.
- [x] Conferir Sobre 0.50 sem sufixo de compilacao, icone e links dos repositorios. O painel continua nativo.
- [x] Renovar a permissao da copia 0.50 pela interface do macOS e repetir tela inteira: `Captura-2026-10-13_10-04-18-FA6B89B4.png`, 4112x2658, 5145885 bytes, clipboard identico.
- [x] Implementar editor nativo de atalhos com persistencia, cancelamento, restauracao e validacao de conflitos.
- [x] Validar gravacao nativa de area, janela e tela inteira no macOS 27, com destino explicito e MOV reproduzivel sem audio.
- [x] Verificar cancelamento antes da selecao, cancelamento do temporizador e finalizacao por interrupcao, sem descartar o MOV.
- [x] Conferir o editor de nove acoes, persistencia de atalho personalizado de texto e restauracao dos padroes pela interface.
- [x] Renovar a permissao da copia final 0.51 pela interface do macOS e gravar/parar pelo menu: MOV de 30,24 s, 4096x2648 e 69167740 bytes em Downloads, sem audio.
- [x] Validar os cinco simbolos de menubar pelo AppKit e persistencia de cada escolha em preferencias isoladas, incluindo restauracao do Original e preservacao dos ajustes de captura.
- [x] Conferir visualmente o submenu dos icones, troca imediata para Obturador, persistencia apos reabrir e indicadores de atividade na compilacao 0.52 anterior ao catalogo final. Imagem de 4112x2658 e MOV de 14,78 s, 4096x2648, sem audio.
- [ ] Conferir os icones finais na barra em aparencia escura; os cinco simbolos foram carregados pelo AppKit no sistema atual.
- [ ] Confirmar a permissao de captura na instalacao final 0.52. A assinatura ad-hoc mudou com os dois simbolos finais; nenhuma captura foi repetida depois dessa instalacao.
- [ ] Validar fisicamente os atalhos personalizados de imagem, texto e video com outro app ativo, incluindo repetir video para parar.
- [ ] Conferir captura de janela em movimento e video longo; exercitar os tres modos com varios monitores.
- [ ] Homologar video de area/tela inteira em macOS 14/15 e janela no macOS 26.
- [ ] Concluir as combinacoes OCR ainda nao exercitadas na matriz dos tres modos.
- [ ] Validar atrasos de 3/10 segundos e temporizadores nos modos interativos, incluindo a ordem entre selecao e captura.
- [ ] Medir Escape e Control no seletor nativo. O fluxo sem arquivo gera alerta; confirmar cada gesto, clipboard e arquivos antes de ajustar o tratamento.
- [ ] Validar os tres atalhos fisicos de texto com Shift, menu fechado e outro aplicativo ativo; O teste Carbon automatizado ja verifica conflito com uma combinacao ocupada, restaura os registros anteriores e libera registros parciais.
- [ ] Corrigir a comparacao entre eixos normalizados em TextLayout: a separacao de paragrafos muda com a proporcao da imagem, conforme reproducao confirmada na revisao. Acrescentar regressao para proporcoes diferentes.
- [ ] Corrigir o fechamento do editor de atalhos quando outro processo ocupa uma combinacao durante a edicao: Cancelar e fechar retornam sem encerrar o modal quando resume falha com -9878. Reproduzido com registro Carbon concorrente e preferencias isoladas. Descartar o rascunho deve continuar possivel, preservando as escolhas salvas e informando o conflito.
- [ ] Decidir a persistencia do monitor selecionado. displayID=42 volta a nil ao reconstruir Preferences com a mesma suite; o comportamento antigo e exigido pelo teste atual, enquanto os demais ajustes persistem. Qualquer mudanca deve manter a verificacao de monitor desconectado.
- [ ] Validar a recuperacao do editor de atalhos ao trocar de aplicativo. NSPanel inicia com hidesOnDeactivate=true, enquanto os atalhos ficam suspensos durante runModal. A configuracao foi confirmada por probe; o desaparecimento e o retorno pelo menu ainda precisam de reproducao visual conclusiva.
- [ ] Remover a dependencia do layout ativo no teste recordsPhysicalKeyWithoutShiftedPunctuation: ele exige a tecla "1", mas recording consulta o layout atual. A execucao passou no layout desta maquina; outros layouts nao foram exercitados.
- [ ] Garantir limpeza do .stderr de video se sua criacao funcionar e a abertura de FileHandle falhar. O defer atual so e instalado depois dessa abertura; achado por leitura de codigo, sem reproducao da falha de IO.
- [ ] Validar escolha de monitor e captura com varios monitores, incluindo escalas e disposicoes diferentes.
- [ ] Executar o app em Mac Intel; a compilacao x86_64 isoladamente nao valida o comportamento em execucao.
- [ ] Executar o app no macOS 14, versao minima declarada.
- [x] Migrar o empacotamento para SwiftBuild padrao do Swift 6.4; compilacao isolada arm64/x86_64 e macOS minimo 14.0 confirmados.

Rodada 0.50: 36 testes em oito suites, pacote universal arm64/x86_64, SwiftLint estrito, plist e assinatura aprovados. A rodada de idiomas tambem incluiu ShellCheck. Historico anterior: 31 testes em sete suites, assinatura local e verificadores de segredos aprovados; Semgrep analisou 19 arquivos sem achados, com analise sintatica parcial de quatro testes por `#expect`.

Rodada 0.51: 59 testes em 11 suites aprovados, incluindo migracao dos seis atalhos existentes e despacho de video apos combinacoes vazias. Semgrep analisou os 16 Sources sem achados ou erros e Gitleaks nao encontrou segredos nos Sources.

Rodada 0.52: 61 testes em 12 suites aprovados. A personalizacao do icone acrescenta somente modelos incluidos e uma preferencia persistente; os pontos funcionais identificados na auditoria da 0.51 continuam pendentes. Semgrep analisou 17 Sources sem achados, com analise parcial da sintaxe preexistente `#unavailable` em CaptureController. Os testes visuais e as capturas reais desta rodada antecedem a substituicao de dois simbolos do catalogo; a validacao final desses simbolos usa o AppKit.

Rodada 0.53: 74 testes em 13 suites aprovados. Pacote universal arm64/x86_64, SwiftLint estrito, ShellCheck, plutil e assinatura local aprovados. Semgrep analisou 20 Sources com 58 regras sem achados, com analise parcial de `#unavailable` em CaptureController. O menu nativo foi conferido visualmente no macOS 27; a automacao de acessibilidade nao permite simular clique direito ou duplo no item da barra. Esse limite nao substitui a validacao fisica dos gestos.

Correcao do duplo clique em 2026-10-14: 79 testes em 13 suites aprovados. A regressao falhou antes da correcao e passou depois, incluindo contagem 1 nos dois cliques, primeira soltura ausente, segunda soltura tardia, limites do intervalo e limpeza do estado ao cancelar. SwiftLint estrito em Sources/Tests, Semgrep com 105 regras nos dois arquivos de produto alterados, Gitleaks no diff, pacote universal, plist e assinatura passaram. Duplo clique e cancelamento por clique direito foram conferidos na copia instalada e o menu foi observado visualmente. Nenhuma tag ou arquivo de release foi substituido.

Auditoria posterior da 0.51: reproduzidos o bloqueio de Cancelar por conflito de atalho, a perda da escolha de monitor ao reabrir e a variacao de paragrafos com a proporcao da imagem. O ensaio de texto usou os mesmos limites em pixels em imagens de 500x1000 e 2000x1000; apenas a proporcao alterou as quebras. Nenhuma correcao desses pontos foi incorporada ao pacote publicado. A auditoria nao alterou preferencias reais nem a copia instalada.

No diagnostico de atalhos, a entrada segura estava desativada, nao havia conflitos com atalhos simbolicos do macOS e seis registros haviam passado antes do ajuste exclusivo. O commit `1013937` passou a usar `GetEventDispatcherTarget` no manipulador e no registro, com `kEventHotKeyExclusive` e logs 6/6. O callback agenda uma Task no MainActor antes de abrir o modal, sem capturar EventRef. O usuario confirmou a captura de tela inteira por atalho fisico. Os registros de execucao confirmaram id3/tela as 09:35:09, id2/janela as 09:35:28 e id1/area as 09:35:33; surgiram os PNGs `09-35-09-18F662BD` (3790041 bytes), `09-35-30-1EDAFF7D` (4157326 bytes) e `09-35-37-3FC90D7E` (951982 bytes), todos com prefixo `Captura-2026-10-13_` em Downloads.

Historico de permissao: a autorizacao do pacote anterior foi renovada pela interface do macOS, removendo somente a entrada antiga de ScreenCapture e adicionando o pacote autorizado. A recompilacao ad-hoc exigiu nova autorizacao; a copia final de Applications foi adicionada e reaberta pela mesma interface. Nao houve edicao direta da base de permissoes.

Assinatura Developer ID e notarizacao para distribuicao ficam fora da entrega local.

Proxima atividade: corrigir o fechamento do editor e as unidades usadas na formatacao de texto em slices separados, com planos aprovados e regressao focada; concluir a validacao fisica de atalhos personalizados e a matriz de sistemas e monitores. A persistencia do monitor requer decisao explicita por alterar um comportamento antigo testado.
