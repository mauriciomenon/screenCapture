# Historico de alteracoes

## 0.50 - 2026-10-13

Tag `v0.50` e downloads no [GitHub](https://github.com/mauriciomenon/screenCapture/releases/tag/v0.50) e [GitLab](https://gitlab.com/mauricio.menon/screenCapture/-/releases/v0.50).

- Numeracao publica em duas partes: 0.50, 0.51, 0.52 e assim por diante.
- Sobre exibe 0.50 sem numero de compilacao entre parenteses, usando uma opcao do painel nativo do AppKit.
- Pacote universal atualizado em Applications, preservando icone, links e idiomas.

Validacao: 36 testes em oito suites, SwiftLint estrito, empacotamento arm64/x86_64, plist e assinatura aprovados. Sobre 0.50 conferido visualmente na copia instalada.

Permissao de captura renovada pela interface do macOS. Tela inteira gerou PNG de 4112x2658, com 5145885 bytes e clipboard identico. Pi e OMP concluiram tres pareceres com Gemini 3.8 Flash e Composer 2.5, sem defeito concreto. Hermes e Devin ficaram parciais, sem envio do pacote, por indisponibilidade de autenticacao na configuracao isolada.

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

O historico anterior de implementacao e validacao permanece no [plano](docs/superpowers/plans/2026-10-12-screen-capture.md). Pendencias detalhadas em [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md).

Proxima atividade: validar os atalhos fisicos de texto com Shift e a matriz restante no pacote final.
