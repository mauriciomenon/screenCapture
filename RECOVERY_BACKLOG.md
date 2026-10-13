# Validacoes pendentes

- [x] Validar captura real de tela inteira e janela, com clipboard de imagem.
- [x] Validar OCR real de tela inteira: TXT de 2997 bytes, clipboard identico, linhas de ate 100 caracteres, sem tres quebras consecutivas e PNG original preservado.
- [x] Validar menu nativo e navegacao por setas; a automacao alternativa KimiCU superou a limitacao inicial de inspecao da barra de menus.
- [x] Confirmar Downloads como destino final e registrar atalhos globais sem erro.
- [x] Validar tela inteira sem atraso e com cinco segundos: arquivo criado 5,623 s apos o clique, sem arquivo imediato e com clipboard PNG identico. Temporizador devolvido a zero pelo menu e confirmado nas preferencias.
- [ ] Concluir retangulo real e as combinacoes imagem/OCR ainda nao exercitadas na matriz dos tres modos.
- [ ] Validar atrasos de 3/10 segundos e temporizadores nos modos interativos, incluindo a ordem entre selecao e captura.
- [ ] Validar Escape durante a selecao e Control no seletor nativo, conferindo cancelamento, clipboard e arquivos gerados.
- [ ] Validar os atalhos globais com teclas fisicas enquanto outro aplicativo esta ativo.
- [ ] Validar escolha de monitor e captura com varios monitores, incluindo escalas e disposicoes diferentes.
- [ ] Executar o app em Mac Intel; a compilacao x86_64 isoladamente nao valida o comportamento em execucao.
- [ ] Executar o app no macOS 14, versao minima declarada.
- [x] Migrar o empacotamento para SwiftBuild padrao do Swift 6.4; compilacao isolada arm64/x86_64 e macOS minimo 14.0 confirmados.

Validacao final: 31 testes em sete suites, pacote universal e assinatura local verificados. SwiftLint estrito, ShellCheck e verificadores de segredos passaram. Semgrep: 19 arquivos, zero achados; quatro arquivos de testes tiveram analise sintatica parcial por `#expect`, sem erros em Sources.

A permissao de tela do pacote ad-hoc atual foi renovada pela interface do macOS: somente a entrada antiga de ScreenCapture foi removida e o pacote atual foi adicionado e reaberto. Nao houve edicao direta da base de permissoes. Novas compilacoes ad-hoc podem exigir nova autorizacao.

Assinatura Developer ID e notarizacao para distribuicao ficam fora da entrega local.
