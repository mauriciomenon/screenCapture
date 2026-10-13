# ScreenCapture

App somente na barra de menus do macOS para capturar imagens, reconhecer texto localmente, copiar e salvar.

Versao 0.50. Tag `v0.50`; downloads com ZIP universal e SHA256 no [GitHub](https://github.com/mauriciomenon/screenCapture/releases/tag/v0.50) e [GitLab](https://gitlab.com/mauricio.menon/screenCapture/-/releases/v0.50).

A numeracao publica usa duas partes, como 0.50, 0.51 e 0.52. O Sobre exibe somente essa versao, sem numero de compilacao entre parenteses.

- Captura de area da tela, janela ou tela inteira, tanto para imagem quanto para OCR.
- Temporizador sem atraso ou com 3, 5 e 10 segundos.
- Copia de imagem para a area de transferencia e salvamento automatico.
- PNG como padrao e JPG opcional.
- Escolha da pasta no primeiro uso, sugerindo Downloads; pode ser alterada depois.
- OCR local com Vision: portugues, espanhol e ingles, com um, dois ou tres idiomas selecionados.
- Texto em paragrafos e listas, com espacos limpos e linhas de ate 100 caracteres.
- Texto salvo em TXT e copiado por padrao. O PNG original fica preservado na mesma pasta, com o mesmo nome base, inclusive quando o OCR e cancelado ou nao encontra texto.
- Seis acoes diretas no menu; temporizador, idiomas, pasta, formato e saidas ficam em Ajustes.
- Idioma do app em portugues do Brasil, ingles dos Estados Unidos ou espanhol da Argentina, independente do OCR.
- Sobre o ScreenCapture abre o painel nativo do macOS, com icone, versao, autoria de Mauricio Menon e links clicaveis para os repositorios privados no GitHub e GitLab.

Usa SwiftUI, AppKit, Foundation, CoreGraphics, ImageIO, Vision e o comando nativo `/usr/sbin/screencapture`. Nao possui dependencias externas.

## Compilar e executar

Requer macOS 14 ou mais recente e Swift 6.4 para compilacao, disponivel no Xcode correspondente.

```sh
bash Scripts/package_app.sh release arm64 x86_64
open build/ScreenCapture.app
```

Para instalar, encerre o app e arraste `build/ScreenCapture.app` para `/Applications` pelo Finder. Depois abra `/Applications/ScreenCapture.app` e autorize essa copia para captura de tela.

O pacote inclui Apple Silicon e Intel. Autorize o pacote atual em Ajustes do Sistema > Privacidade e Seguranca > Gravacao de Tela. A interface permanece na barra de menus.

A assinatura local e ad-hoc: uma nova compilacao pode exigir nova autorizacao de tela. Developer ID e notarizacao para distribuicao ainda nao foram realizados.

## Atalhos

O menu nativo aceita setas e Enter. Para os atalhos globais, feche o menu do ScreenCapture e deixe outro aplicativo ativo:

| Modo | Imagem | Texto |
| --- | --- | --- |
| Area da tela | Ctrl+Option+Command+1 | Ctrl+Option+Command+Shift+1 |
| Janela | Ctrl+Option+Command+2 | Ctrl+Option+Command+Shift+2 |
| Tela inteira | Ctrl+Option+Command+3 | Ctrl+Option+Command+Shift+3 |

O registro agora solicita exclusividade e informa falhas. Se houver erro de conflito, ajuste ou feche o aplicativo que usa a mesma combinacao e reabra o ScreenCapture. A permissao de captura tambem precisa estar ativa. Os tres atalhos fisicos de imagem foram validados na copia de Applications; os tres atalhos de texto, adicionando Shift, ainda precisam de teste fisico.

Escolha os idiomas em Ajustes > Idiomas do texto. Pelo menos um permanece ativo. Copiar e salvar texto podem ser alterados em Ajustes > Saida; a captura original do OCR permanece preservada em PNG para permitir nova leitura.

Em Ajustes > Idioma do app, a escolha entre pt-BR, en-US e es-AR e salva e aplicada imediatamente aos menus, mensagens e creditos do Sobre. Portugues do Brasil e o padrao. Alguns controles nativos do macOS passam a usar o idioma escolhido na proxima abertura do app. Essa escolha nao altera os idiomas do OCR: pt-BR, es-ES e en-US.

## Validacao

```sh
swift test
```

Na rodada 0.50, passaram 36 testes em oito suites, empacotamento universal arm64/x86_64, SwiftLint estrito e plutil. A copia instalada em `/Applications/ScreenCapture.app` exibiu 0.50 no painel Sobre, com icone e links preservados. Na rodada de idiomas, ShellCheck, a troca real PT -> EN -> ES e a persistencia do ingles apos reiniciar foram verificados. Os tres catalogos contem as mesmas 74 chaves.

Na copia 0.50, a permissao foi renovada pela interface do macOS. A captura de tela inteira gerou PNG de 4112x2658 e 5145885 bytes em Downloads, identico ao clipboard. ShellCheck e a assinatura do pacote tambem passaram. Evidencia visual do Sobre: `.build/evidence/release-0.50-about.png`.

Revisao externa 0.50: Pi e OMP entregaram tres pareceres sem defeito concreto, usando Gemini 3.8 Flash e Composer 2.5. Hermes e Devin tiveram apenas descoberta local: a configuracao isolada deslocou a autenticacao e nao recebeu o pacote. Sao ferramentas, nao nomes de modelos; descoberta e falha nao contam como revisao concluida. Metadados e limites locais: `.build/evidence/external-audit-074a-version050/`.

Na verificacao atual, Semgrep aplicou 58 regras em 13 arquivos de Sources sem achados ou erros. Gitleaks verificou os dois novos commits sem detectar segredos.

Na rodada anterior, 31 testes em sete suites e a assinatura local foram verificados. Gitleaks, TruffleHog e detect-secrets nao encontraram segredos. Semgrep verificou 19 arquivos sem achados; quatro arquivos de testes tiveram analise sintatica parcial por `#expect`, sem erros nos fontes do aplicativo. Esses resultados historicos nao substituem novas verificacoes dos arquivos alterados.

No pacote anterior, foram verificados menu nativo, navegacao por setas, captura real de tela inteira e janela e clipboard de imagem. Tela inteira foi validada sem atraso e com temporizador de cinco segundos: o arquivo surgiu 5,623 s apos o clique, com clipboard PNG identico. Na captura de tela com OCR, o TXT tinha 2997 bytes, clipboard identico, linhas de ate 100 caracteres e PNG original preservado. Downloads foi confirmado como destino. As evidencias visuais e os arquivos capturados permanecem locais, fora do Git.

Na versao anterior, a permissao foi renovada pela interface do macOS, adicionando a copia de Applications e encerrando/reabrindo o app. A captura de tela inteira pelo menu, sem atraso, gerou `Downloads/Captura-2026-10-13_09-33-45-291CE7A1.png`, com 5406473 bytes.

O teste isolado de eventos Carbon recebeu os seis comandos pelos alvos application e dispatcher. O app agora usa o dispatcher e registra seis de seis atalhos. O usuario confirmou a captura pelo atalho de tela inteira; logs e PNGs tambem confirmaram os atalhos fisicos de janela e area da tela. Permanecem pendentes Shift para OCR, combinacoes de OCR da matriz restante, atrasos de 3/10 segundos, temporizadores interativos, Escape, Control, varios monitores, execucao em Intel e macOS 14. A revisao tambem confirmou que a proporcao da imagem pode afetar a separacao dos paragrafos. Consulte [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md) e [CHANGELOG.md](CHANGELOG.md).

As capturas por atalho produziram tela inteira 4112x2658, janela 4106x2340 e area 2000x2566. O PNG no clipboard era identico ao ultimo arquivo de area, com 951982 bytes. O icone e os links dos repositorios permanecem no painel Sobre.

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

Proxima atividade: validar os atalhos fisicos de texto com Shift e concluir a matriz de captura restante no pacote final.
