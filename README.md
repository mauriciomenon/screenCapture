# ScreenCapture

App somente na barra de menus do macOS para capturar imagens e copiar texto reconhecido localmente.

- Captura de retangulo, janela ou tela inteira, tanto para imagem quanto para OCR.
- Temporizador sem atraso ou com 3, 5 e 10 segundos.
- Copia de imagem para a area de transferencia e salvamento automatico.
- PNG como padrao e JPG opcional.
- Escolha da pasta no primeiro uso, sugerindo Downloads; pode ser alterada depois.
- OCR local com Vision, copiando o texto para a area de transferencia.

Usa SwiftUI, AppKit, Foundation, CoreGraphics, ImageIO, Vision e o comando nativo `/usr/sbin/screencapture`. Nao possui dependencias externas.

## Compilar e executar

Requer macOS 14 ou mais recente e Swift 6.4 para compilacao, disponivel no Xcode correspondente.

```sh
bash Scripts/package_app.sh release arm64 x86_64
open build/ScreenCapture.app
```

O pacote inclui Apple Silicon e Intel. Autorize Gravacao de Tela quando solicitado pelo macOS. A interface permanece na barra de menus.

## Validacao

```sh
swift test
```

A matriz manual de captura, temporizacao e permissao, assim como execucao em Intel e no macOS minimo, ainda precisa ser concluida. Consulte [RECOVERY_BACKLOG.md](RECOVERY_BACKLOG.md). Compilacao universal nao comprova funcionamento em todas as maquinas suportadas.

## Repositorios privados

- [GitHub: mauriciomenon/screenCapture](https://github.com/mauriciomenon/screenCapture)
- [GitLab: mauricio.menon/screenCapture](https://gitlab.com/mauricio.menon/screenCapture)

## Levantamento e escolhas

Pesquisa realizada em 12/10/2026. [Swift 6.4](https://www.swift.org/blog/swift-6.4-released/) e a versao utilizada.

| Referencia | Decisao para este projeto |
| --- | --- |
| [Captura de Tela da Apple](https://support.apple.com/en-us/102646) | Reutilizar seletores do sistema para retangulo e janela, sem desenhar outra interface de selecao. |
| [Shottr](https://shottr.cc/) | Manter captura e reconhecimento de texto acessiveis com poucas acoes. |
| [CleanShot X](https://cleanshot.com/) | Oferecer controles claros de destino e formato; manter o escopo inicial pequeno. |

Vision executa o OCR localmente. ImageIO converte JPG e NSPasteboard entrega texto ou imagem. O processo de captura aguarda de forma assincrona e permite uma operacao por vez. Nao ha servidor, conta no app ou envio de capturas para a internet.

A interface e a captura dependem do macOS. Windows e Linux precisam de interfaces e mecanismos de captura proprios; nao fazem parte desta versao.
