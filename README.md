# Salvar Foto

Dois scripts AutoHotkey v2 para salvar imagens copiadas no clipboard como arquivos PNG numerados em sequencia.

Eles foram feitos para acelerar capturas e coleta de imagens: copia ou recorta uma imagem, aperta o atalho, e o script salva automaticamente como `1.png`, `2.png`, `3.png` na pasta configurada.

## Scripts

### `SalvarClipboardSequencialTeclado.ahk`

Fluxo simples por teclado.

- Salva imagens do clipboard em `C:\Users\gabri\Desktop\Fotos`.
- Cria a pasta se ela nao existir.
- Atalho principal: `Alt + C`.
- Tecla `Q`: encerra o script.

### `SalvarClipboardSequencialMouse.ahk`

Fluxo pensado para capturas rapidas com botoes laterais do mouse.

- Salva imagens do clipboard em `C:\Users\gabri\Desktop\Fotos2`.
- Cria a pasta se ela nao existir.
- `XButton1`: envia `Win + Shift + S` para abrir a captura do Windows.
- `XButton2`: salva a imagem atual do clipboard.
- `F7`: inverte os botoes laterais.
- `F8`: liga/desliga os atalhos.
- Tecla `Q`: encerra o script.

## Como funciona

Os scripts tentam salvar a imagem do clipboard em tres formatos:

1. PNG direto do clipboard.
2. DIB convertido para PNG via GDI+.
3. Bitmap convertido para PNG via GDI+.

Antes de salvar, o script procura o maior arquivo numerico `.png` na pasta de destino. O proximo arquivo recebe o numero seguinte.

Exemplo:

```text
1.png
2.png
3.png
```

Se ja existir `7.png`, a proxima imagem vira `8.png`.

## Requisitos

- Windows.
- AutoHotkey v2.
- Clipboard contendo uma imagem compativel.

O arquivo `AutoHotkey_2.0.19_setup.exe` que estava na pasta local nao faz parte deste repositorio. Instale o AutoHotkey separadamente quando necessario.

## Como usar

1. Instale AutoHotkey v2.
2. Baixe ou clone este repositorio.
3. Abra o script desejado com duplo clique.
4. Use os atalhos.

Para trocar a pasta de destino, edite a linha `destDir` no inicio do script:

```ahk
global destDir := "C:\Users\gabri\Desktop\Fotos"
```

## Observacoes

- Os scripts salvam apenas arquivos `.png`.
- Subpastas nao entram na contagem.
- O script mostra notificacoes com `TrayTip` e usa `SoundBeep` para confirmar sucesso ou falha.
- Se o clipboard nao tiver uma imagem, nada e salvo.

## Licenca

Distribuido sob licenca MIT. Veja [LICENSE](LICENSE).
