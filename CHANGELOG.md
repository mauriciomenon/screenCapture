# Historico de alteracoes

## 0.53 - 2026-10-13

- Ajustes > Acao do clique permite escolher imagem ou texto de area, janela ou tela inteira; a opcao inicia desativada e fica salva.
- Clique simples executa a escolha depois do intervalo de duplo clique do macOS. Duplo clique, botao direito e Control-clique abrem o menu sem disparar captura.
- Durante uma operacao, o clique abre o menu com os controles de cancelamento ou parada. Teclado e acessibilidade mantem acesso ao menu.
- A integracao usa NSStatusItem e NSHostingMenu no macOS 14.4+, reaproveitando o menu existente. No macOS 14.0 a 14.3, o comportamento anterior permanece.
- Temporizador, destino, formato, OCR, atalhos e indicadores de atividade usam os fluxos existentes.

Validacao automatizada: 74 testes em 13 suites, incluindo persistencia, seis mapeamentos de captura, cancelamento do primeiro clique, eventos sem mouse e revalidacao antes de capturar. Matriz de validacao em [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md).

## 0.52 - 2026-10-13

- Ajustes > Icone da barra de menus oferece Original, Camera, Camera solida, Obturador e Lente, com previa de cada modelo.
- A escolha e aplicada imediatamente, persiste ao reabrir e pode voltar ao Original (padrao).
- Os simbolos sao nativos do macOS. Os indicadores de captura e gravacao continuam prioritarios, e os textos estao disponiveis nos tres idiomas.

Validacao automatizada: 61 testes em 12 suites, incluindo persistencia dos cinco modelos, recuperacao do padrao para valor desconhecido e carregamento dos simbolos pelo AppKit. Pendencias anteriores continuam em [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md).

## 0.51 - 2026-10-13

- Ajustes > Atalhos permite personalizar nove acoes de imagem, texto e video. Os padroes anteriores foram preservados, com Salvar, Cancelar e Restaurar padroes.
- Video inicia sem combinacoes atribuidas e aceita atalhos no mesmo painel; repetir um deles para e salva a gravacao. As seis escolhas existentes sao preservadas na migracao.
- Combinacoes duplicadas ou ocupadas sao recusadas; uma falha de registro preserva os atalhos anteriores. As escolhas permanecem apos reiniciar.
- Gravar video reune Area da tela, Janela e Tela inteira em um unico submenu. A captura usa ferramentas nativas, salva MOV sem audio na pasta escolhida e oferece Parar e salvar video no mesmo lugar do menu.
- O temporizador tambem vale para video e espera antes de abrir o seletor ou iniciar a tela inteira. Parar ou sair aguarda a finalizacao do arquivo.
- Janela em video requer macOS 26 ou mais recente. Interface traduzida nos tres idiomas e versao publica 0.51.

Validacao automatizada: 59 testes em 11 suites, incluindo conflitos reais de registro Carbon, persistencia, cancelamento e finalizacao de MOV. Os tres modos de video produziram arquivos reproduziveis no macOS 27, no destino solicitado e sem audio.

Pacote universal instalado em Applications, assinatura e verificadores locais aprovados. A permissao foi renovada pela interface do macOS; a copia final gravou tela inteira e finalizou o MOV pelo menu, com 30,24 s e 4096x2648. Editor de nove linhas, persistencia de personalizacao e restauracao dos padroes conferidos.

Pendencias de validacao fisica, sistemas anteriores e multiplos monitores em [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md).

## 0.50 - 2026-10-13

Tag `v0.50` e downloads no [GitHub](https://github.com/mauriciomenon/screenCapture/releases/tag/v0.50) e [GitLab](https://gitlab.com/mauricio.menon/screenCapture/-/releases/v0.50).

- Numeracao publica em duas partes: 0.50, 0.51, 0.52 e assim por diante.
- Sobre exibe 0.50 sem numero de compilacao entre parenteses, usando uma opcao do painel nativo do AppKit.
- Pacote universal atualizado em Applications, preservando icone, links e idiomas.

Validacao: 36 testes em oito suites, SwiftLint estrito, empacotamento arm64/x86_64, plist e assinatura aprovados. Sobre 0.50 conferido visualmente na copia instalada.

Permissao de captura renovada pela interface do macOS. Tela inteira gerou PNG de 4112x2658, com 5145885 bytes e clipboard identico.

As pendencias de OCR, temporizadores e plataformas permanecem em [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md). As versoes abaixo registram o formato usado antes desta mudanca.

## 0.2.0 - 2026-10-13

Build 4. Tag `v0.2.0` e downloads no [GitHub](https://github.com/mauriciomenon/screenCapture/releases/tag/v0.2.0) e [GitLab](https://gitlab.com/mauricio.menon/screenCapture/-/releases/v0.2.0).

- Interface em portugues do Brasil, ingles dos Estados Unidos e espanhol da Argentina, com 74 chaves por idioma. Menus e mensagens mudam imediatamente; a preferencia permanece apos reiniciar. Alguns controles nativos exigem reabrir o app.
- Idioma da interface separado dos idiomas do OCR, que continuam pt-BR/es-ES/en-US em combinacoes de um a tres.
- Painel Sobre nativo com icone, versao, autoria humana e links GitHub/GitLab preservados.
- Terminologia unificada como Area da tela, Janela e Tela inteira.
- Atalhos usam `GetEventDispatcherTarget` no registro e no manipulador, com exclusividade e diagnosticos. O callback agenda o trabalho no MainActor antes de abrir o modal, sem reter EventRef. Registro 6/6 confirmado; os tres atalhos fisicos de imagem produziram capturas de tela inteira, janela e area da tela. Os atalhos de texto com Shift ainda precisam de teste fisico.
- Documentacao de idiomas, atalhos, permissoes, validacoes e pendencias atualizada.

Validacao da rodada de idiomas: 36 testes em oito suites, compilacao universal arm64/x86_64, SwiftLint estrito, ShellCheck e plutil aprovados. Troca real PT -> EN -> ES e persistencia EN apos reiniciar verificadas.

Verificacao atual: Semgrep aplicou 58 regras em 13 Sources sem achados ou erros; Gitleaks verificou dois novos commits sem detectar segredos.

O pacote final foi instalado e executado em `/Applications/ScreenCapture.app`. A permissao foi renovada pela interface do macOS e a captura real de tela inteira pelo menu, sem atraso, gerou um PNG de 5406473 bytes em Downloads.

Atalhos fisicos geraram tela inteira 4112x2658, janela 4106x2340 e area 2000x2566. Clipboard PNG identico ao ultimo arquivo de area, com 951982 bytes. Sobre 0.2.0 (4), icone e links dos repositorios verificados.

Limites conhecidos: testes fisicos dos atalhos de texto com Shift e parte da matriz de captura continuam pendentes. O fluxo sem arquivo gera alerta e precisa ser confrontado com Escape/Control. A proporcao da imagem pode afetar a separacao de paragrafos no TextLayout. Multiplos monitores, Intel e macOS 14 nao foram homologados em execucao. Nova compilacao ad-hoc pode exigir outra autorizacao. Assinatura Developer ID e notarizacao nao integram a entrega local.

Pendencias detalhadas em [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md).

Proxima atividade: validar os atalhos fisicos de texto com Shift e a matriz restante no pacote final.
