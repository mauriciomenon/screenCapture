# ScreenCapture

App somente na barra de menus do macOS para capturar imagens, reconhecer texto localmente, copiar e salvar.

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

O pacote inclui Apple Silicon e Intel. Autorize Gravacao de Tela quando solicitado pelo macOS. A interface permanece na barra de menus.

A assinatura local e ad-hoc: uma nova compilacao pode exigir nova autorizacao de tela. Developer ID e notarizacao para distribuicao ainda nao foram realizados.

## Atalhos

O menu nativo aceita setas e Enter. Os atalhos globais usam Control + Option + Command:

| Tecla | Imagem | Texto, adicionando Shift |
| --- | --- | --- |
| 1 | Area da tela | Texto da area da tela |
| 2 | Janela | Texto da janela |
| 3 | Tela inteira | Texto da tela inteira |

Escolha os idiomas em Ajustes > Idiomas do texto. Pelo menos um permanece ativo. Copiar e salvar texto podem ser alterados em Ajustes > Saida; a captura original do OCR permanece preservada em PNG para permitir nova leitura.

Em Ajustes > Idioma do app, a escolha entre pt-BR, en-US e es-AR e salva e aplicada imediatamente aos menus, mensagens e creditos do Sobre. Portugues do Brasil e o padrao. Alguns controles nativos do macOS passam a usar o idioma escolhido na proxima abertura do app.

## Validacao

```sh
swift test
```

Passaram 31 testes em sete suites, empacotamento universal, verificacao de assinatura, SwiftLint estrito e ShellCheck. Gitleaks, TruffleHog e detect-secrets nao encontraram segredos. Semgrep verificou 19 arquivos sem achados; quatro arquivos de testes tiveram analise sintatica parcial por `#expect`, sem erros nos fontes do aplicativo.

Foram verificados menu nativo, navegacao por setas, captura real de tela inteira e janela e clipboard de imagem. Tela inteira foi validada sem atraso e com temporizador de cinco segundos: o arquivo surgiu 5,623 s apos o clique, com clipboard PNG identico. Na captura final de tela com OCR, o TXT tinha 2997 bytes, clipboard identico, linhas de ate 100 caracteres e PNG original preservado. Downloads foi confirmado como destino. As evidencias visuais e os arquivos capturados permanecem locais, fora do Git.

Os atalhos globais foram registrados sem erro; a ativacao por teclas fisicas entre aplicativos ainda esta pendente. Area da tela, atrasos de 3/10 segundos, temporizadores nos modos interativos, Escape, Control, varios monitores, execucao em Intel e macOS 14 ainda precisam de validacao. Consulte [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md). Compilacao universal nao comprova funcionamento em todas as maquinas suportadas.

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
