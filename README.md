# ScreenCapture

App somente na barra de menus do macOS para capturar imagens, reconhecer texto localmente, gravar video, copiar e salvar.

Versao 0.53. Tag `v0.53`; downloads com ZIP universal e SHA256 no [GitHub](https://github.com/mauriciomenon/screenCapture/releases/tag/v0.53) e [GitLab](https://gitlab.com/mauricio.menon/screenCapture/-/releases/v0.53).

A numeracao publica usa duas partes, como 0.50, 0.51 e 0.52. O Sobre exibe somente essa versao, sem numero de compilacao entre parenteses.

- Captura de area da tela, janela ou tela inteira, tanto para imagem quanto para OCR.
- Temporizador sem atraso ou com 3, 5 e 10 segundos.
- Copia de imagem para a area de transferencia e salvamento automatico.
- PNG como padrao e JPG opcional.
- Escolha da pasta no primeiro uso, sugerindo Downloads; pode ser alterada depois.
- OCR local com Vision: portugues, espanhol e ingles, com um, dois ou tres idiomas selecionados.
- Texto em paragrafos e listas, com espacos limpos e linhas de ate 100 caracteres.
- Texto salvo em TXT e copiado por padrao. O PNG original fica preservado na mesma pasta, com o mesmo nome base, inclusive quando o OCR e cancelado ou nao encontra texto.
- Seis acoes diretas de imagem/texto com atalhos personalizaveis em Ajustes > Atalhos. Os atalhos anteriores continuam como padrao.
- Gravar video abre somente tres subitens: Area da tela, Janela e Tela inteira. O MOV e salvo na pasta escolhida, sem audio.
- Temporizador, idiomas, pasta, formato e saidas ficam em Ajustes.
- Idioma do app em portugues do Brasil, ingles dos Estados Unidos ou espanhol da Argentina, independente do OCR.
- Icone da barra de menus com cinco modelos incluidos e previa: Original, Camera, Camera solida, Obturador e Lente. A escolha fica salva.
- Acao opcional para clique simples: imagem ou texto de area, janela ou tela inteira. Desativada por padrao; duplo clique e botao direito abrem o menu.
- Sobre o ScreenCapture abre o painel nativo do macOS, com icone, versao, autoria de Mauricio Menon e links clicaveis para os repositorios privados no GitHub e GitLab.

Usa SwiftUI, AppKit, Foundation, CoreGraphics, ImageIO, Vision, AVFoundation e o comando nativo `/usr/sbin/screencapture`. Nao possui dependencias externas.

## Compilar e executar

Requer macOS 14 ou mais recente e Swift 6.4 para compilacao, disponivel no Xcode correspondente.

```sh
bash Scripts/package_app.sh release arm64 x86_64
```

O empacotador prepara e valida o pacote em um diretorio temporario e depois substitui `build/ScreenCapture.app`. Nao acumula copias expandidas de backup; os ZIPs das releases ficam preservados.

Para instalar, encerre o app e arraste `build/ScreenCapture.app` para `/Applications` pelo Finder, substituindo a copia anterior. Execute e autorize somente `/Applications/ScreenCapture.app`. Preserve versoes anteriores como ZIP, sem renomear o app instalado para criar backups.

```sh
open /Applications/ScreenCapture.app
```

O pacote inclui Apple Silicon e Intel. Autorize o pacote atual em Ajustes do Sistema > Privacidade e Seguranca > Gravacao de Tela. A interface permanece na barra de menus.

A assinatura local e ad-hoc: uma nova compilacao pode exigir nova autorizacao de tela. Developer ID e notarizacao para distribuicao ainda nao foram realizados.

## Atalhos

O menu nativo aceita setas e Enter. Para os atalhos globais, feche o menu do ScreenCapture e deixe outro aplicativo ativo:

| Modo | Imagem | Texto |
| --- | --- | --- |
| Area da tela | Ctrl+Option+Command+1 | Ctrl+Option+Command+Shift+1 |
| Janela | Ctrl+Option+Command+2 | Ctrl+Option+Command+Shift+2 |
| Tela inteira | Ctrl+Option+Command+3 | Ctrl+Option+Command+Shift+3 |

Para personalizar, abra Ajustes > Atalhos, clique na combinacao de uma acao e pressione o novo atalho. Use ao menos Control, Option ou Command; Shift pode ser acrescentado. Salvar aplica e memoriza as combinacoes de imagem, texto e video. Cancelar preserva as anteriores, e Restaurar padroes prepara os valores da tabela para salvar. Escape cancela a leitura de uma combinacao. Delete, sem modificadores, remove o atalho selecionado. As tres acoes de video comecam sem atalho atribuido; configure-as no mesmo painel. As seis escolhas existentes sao preservadas na migracao.

Combinacoes repetidas, Command+Q e atalhos ocupados pelo sistema ou por outro app sao recusados. O registro global solicita exclusividade; uma falha e exibida e a configuracao anterior e preservada. A permissao de captura tambem precisa estar ativa.

Escolha os idiomas em Ajustes > Idiomas do texto. Pelo menos um permanece ativo. Copiar e salvar texto podem ser alterados em Ajustes > Saida; a captura original do OCR permanece preservada em PNG para permitir nova leitura.

Em Ajustes > Idioma do app, a escolha entre pt-BR, en-US e es-AR e salva e aplicada imediatamente aos menus, mensagens e creditos do Sobre. Portugues do Brasil e o padrao. Alguns controles nativos do macOS passam a usar o idioma escolhido na proxima abertura do app. Essa escolha nao altera os idiomas do OCR: pt-BR, es-ES e en-US.

Em Ajustes > Icone da barra de menus, cada modelo mostra uma previa. A troca e imediata e persiste ao reabrir o app. Original (padrao) restaura o desenho anterior. Os modelos usam simbolos nativos, adaptados pelo macOS ao contraste da barra; durante captura ou gravacao, os indicadores de atividade continuam prioritarios. O icone do aplicativo no Finder e no Sobre permanece o mesmo.

Em Ajustes > Acao do clique, escolha uma das seis combinacoes de imagem/texto e area/janela/tela inteira. Desativado (abrir menu) e o padrao. Quando ativado, o clique simples aguarda o intervalo de duplo clique configurado no macOS e entao executa a acao, usando os mesmos ajustes de temporizador, destino, formato e OCR. Um segundo clique, botao direito ou Control-clique cancela essa espera e abre o menu. Teclado e a acao de acessibilidade Abrir menu tambem preservam o acesso aos ajustes. Durante uma operacao, o clique abre o menu para permitir cancelar ou parar o video.

A personalizacao do clique requer macOS 14.4 ou mais recente. O menu SwiftUI existente e hospedado pelo [NSHostingMenu nativo](https://developer.apple.com/documentation/swiftui/nshostingmenu); no macOS 14.0 a 14.3, o menu anterior continua funcionando e a nova opcao informa o requisito. A escolha fica salva ao reabrir.

## Video

Abra Gravar video e escolha Area da tela, Janela ou Tela inteira. Para area e janela, selecione o conteudo pelo seletor nativo do macOS. Um atalho de video configurado inicia a captura com o menu fechado; repetir qualquer atalho de video durante a operacao para e salva a gravacao. Durante a operacao, Parar e salvar video ocupa o mesmo lugar no menu; aguarde a mensagem de video salvo antes de abrir o MOV. Sair do app tambem aguarda a finalizacao.

O temporizador de Ajustes vale para video: sem atraso, 3, 5 ou 10 segundos. A espera ocorre antes de abrir o seletor de area/janela ou iniciar a tela inteira. Parar durante essa espera cancela sem criar video.

O destino segue a pasta escolhida no app, Downloads por padrao. Video usa MOV sem audio, independentemente do formato PNG/JPG e das opcoes de copiar/salvar imagens. Nao e copiado para a area de transferencia. A [gravacao nativa de janela](https://support.apple.com/pt-br/102618) exige macOS 26 ou mais recente; nos sistemas anteriores esse subitem fica indisponivel.

## Validacao

```sh
swift test
```

Na rodada 0.53, passaram 74 testes em 13 suites. Os novos testes cobrem as sete preferencias, as seis acoes, cancelamento ja no segundo mouseDown, clique direito/Control-clique, abertura pelo teclado, estado ocupado, mudanca de preferencia durante a espera e encerramento da captura pendente. A suite anterior cobre os cinco icones, atalhos, OCR, cancelamento, concorrencia e finalizacao de video.

Na 0.53, o pacote universal arm64/x86_64, SwiftLint estrito, ShellCheck, plutil e assinatura local passaram. A mesma copia foi instalada em `/Applications`. Semgrep analisou 20 Sources com 58 regras sem achados, com analise parcial da sintaxe preexistente `#unavailable` em CaptureController; isso limita a cobertura desse arquivo. Gitleaks nao encontrou segredos no diff. O menu foi conferido visualmente no macOS 27, e um teste isolado do NSStatusBarButton confirmou o encaminhamento de clique direito com as mesmas mascaras de eventos. A matriz de interacao e compatibilidade esta em [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md).

Na 0.52, o submenu, a troca para Obturador, a persistencia apos reabrir e os indicadores de imagem/video foram exercitados na compilacao anterior ao catalogo final. Essa copia produziu PNG de 4112x2658 e MOV de 14,78 s, 4096x2648, sem audio. Os cinco simbolos finais foram verificados diretamente pelo AppKit. Aparencia escura e execucao em macOS 14 e Mac Intel continuam pendentes.

Na 0.51, o editor de nove acoes foi conferido visualmente; personalizacao de texto, persistencia apos reiniciar e restauracao dos padroes foram exercitadas. A copia instalada gravou e finalizou pelo menu um MOV de 30,24 s, 4096x2648 e 69167740 bytes em Downloads, sem audio.

Os tres modos de video foram exercitados com o comando nativo no macOS 27. Area produziu MOV de 2116x1508 com 2 s, janela produziu 2232x2802 com aproximadamente 2,03 s e tela inteira produziu 4096x2648 com aproximadamente 2,86 s. Os arquivos foram salvos no destino solicitado e nao possuem faixa de audio. As capturas e evidencias ficam locais, fora do Git.

A validacao anterior confirmou os tres atalhos fisicos de imagem, clipboard PNG identico ao arquivo, texto salvo e copiado com PNG original preservado, temporizador de cinco segundos e troca de idioma PT/EN/ES. Esses resultados historicos nao substituem testes fisicos dos novos atalhos personalizados. Consulte [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md) para a matriz ainda pendente e [CHANGELOG.md](CHANGELOG.md) para o historico.

Em uma captura Retina de 4112x2658, a primeira chamada do OCR levou 27,46 s; a repeticao levou 0,31 s. A inicializacao dos modelos nativos pode demorar. A interface permanece disponivel para cancelar; o teste de cancelamento durante OCR respondeu em 0,03 s.

## Repositorios privados

Ambos foram criados e tiveram a visibilidade privada verificada.

- [GitHub: mauriciomenon/screenCapture](https://github.com/mauriciomenon/screenCapture)
- [GitLab: mauricio.menon/screenCapture](https://gitlab.com/mauricio.menon/screenCapture)

## Levantamento e escolhas

Pesquisa realizada em 12/10/2026. [Swift 6.4](https://www.swift.org/blog/swift-6.4-released/) e a versao utilizada.

| Referencia | Decisao para este projeto |
| --- | --- |
| [Captura de Tela da Apple](https://support.apple.com/en-us/102646) | Reutilizar seletores do sistema para area da tela e janela, sem desenhar outra interface de selecao. |
| [Shottr](https://shottr.cc/) | Manter captura e reconhecimento de texto acessiveis com poucas acoes. |
| [CleanShot X](https://cleanshot.com/) | Oferecer controles claros de destino e formato; manter o escopo inicial pequeno. |

Vision executa o OCR localmente. ImageIO converte JPG e NSPasteboard entrega texto ou imagem. O processo de captura aguarda de forma assincrona e permite uma operacao por vez. Nao ha servidor, conta no app ou envio de capturas para a internet.

A interface e a captura dependem do macOS. Windows e Linux precisam de interfaces e mecanismos de captura proprios; nao fazem parte desta versao.

Proxima atividade: concluir a matriz de atalhos fisicos personalizados, multiplos monitores e versoes anteriores do macOS.
