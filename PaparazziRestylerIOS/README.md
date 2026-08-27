# Paparazzi 35mm AI Restyler — versão iOS (SwiftUI)

Esta pasta contém um **projeto Xcode já pronto** (`PaparazziRestyler.xcodeproj`),
gerado a partir do seu app web (`flash_anal_gico_photo_studio.html`). Ele reproduz:

- os mesmos 10 sliders de parâmetros do efeito, com os mesmos valores padrão;
- os 3 presets ("Fórmula Exata", "Flash Suave", "Extremo 90s");
- a mesma lógica de montagem do prompt em texto (idêntica, frase a frase);
- a chamada à API do Gemini (`gemini-3.1-flash-image`) com o mesmo payload e
  o mesmo retry com backoff exponencial;
- upload de foto (galeria do iPhone), alternância "ver original / ver com
  efeito", e salvar o resultado no rolo da câmera (equivalente ao "Baixar
  Foto AI" do app web).

Como você não tem um Mac, a rota abaixo compila o app **na nuvem** (Codemagic)
e instala o resultado no seu iPhone **sem precisar de Xcode** (AltStore ou
Sideloadly). Nenhum dos dois passos precisa de um Mac físico.

## 1. Cole sua chave do Gemini

Abra `PaparazziRestyler/Config.swift` e troque `"COLE_SUA_CHAVE_AQUI"` pela
sua chave (gere uma grátis em https://aistudio.google.com/app/apikey).

> Chave fixa no código funciona bem para uso pessoal, mas se você for subir
> este repositório como **público** no GitHub, qualquer pessoa consegue ver
> sua chave no código-fonte. Se isso for uma preocupação, crie o repositório
> como **privado** (é grátis no GitHub).

## 2. Suba o projeto para o GitHub

No terminal do seu computador (Windows, Mac ou Linux — qualquer um funciona
para isso), dentro desta pasta:

```bash
git init
git add .
git commit -m "Paparazzi Restyler iOS"
```

Crie um repositório novo (privado, se preferir) em https://github.com/new,
depois:

```bash
git remote add origin https://github.com/SEU_USUARIO/paparazzi-restyler-ios.git
git branch -M main
git push -u origin main
```

## 3. Compile na nuvem com o Codemagic

1. Crie uma conta grátis em https://codemagic.io (dá para entrar direto com
   sua conta do GitHub).
2. Clique em **Add application**, escolha o repositório que você acabou de
   criar. O Codemagic detecta automaticamente o arquivo `codemagic.yaml`
   que já está nesta pasta.
3. Selecione o workflow **"Paparazzi Restyler - build sem assinatura (para
   sideload)"** e clique em **Start new build**.
4. Espere a build terminar (uns 5-10 minutos). No final, baixe o arquivo
   **`PaparazziRestyler-unsigned.ipa`** na aba de artefatos (Artifacts) da
   build.

Esse `.ipa` não tem assinatura da Apple ainda — quem faz essa parte é o
AltStore/Sideloadly no próximo passo, usando seu Apple ID gratuito.

## 4. Instale no iPhone com AltStore (ou Sideloadly)

Você vai precisar de um Windows ou Mac (não precisa ser seu — pode ser
emprestado só para esse passo único de instalação) para rodar o AltServer ou
o Sideloadly. Depois de instalado, o app renova sozinho pela rede, sem
precisar repetir isso toda hora.

**Opção AltStore** (https://altstore.io):
1. Instale o **AltServer** no computador e o app **AltStore** aparecerá no
   seu iPhone depois de conectá-lo uma vez via cabo USB (com o iTunes ou o
   Apple Devices instalado, no caso do Windows).
2. No AltServer (ícone na bandeja do sistema), escolha **Install AltStore**
   no seu dispositivo.
3. Abra o AltStore no iPhone → aba **My Apps** → **+** → selecione o arquivo
   `PaparazziRestyler-unsigned.ipa` que você baixou do Codemagic.
4. Digite seu Apple ID e senha quando for pedido (usado só localmente para
   assinar o app — não é enviado a nenhum servidor além da própria Apple).
5. Na primeira vez, confirme em **Ajustes → Geral → VPN e Gerenciamento de
   Dispositivo** no iPhone que confia no seu Apple ID como desenvolvedor.

**Opção Sideloadly** (https://sideloadly.io) — alternativa mais simples,
sem precisar manter um app rodando no computador depois:
1. Instale o Sideloadly, conecte o iPhone via cabo.
2. Arraste o `.ipa` para a janela do Sideloadly, informe seu Apple ID, clique
   em **Start**.

## Sobre a validade de 7 dias

Com um Apple ID grátis (sem pagar os US$99/ano do Apple Developer Program),
apps instalados assim expiram depois de 7 dias e param de abrir. Para
renovar:
- **AltStore**: se o iPhone estiver na mesma rede Wi-Fi do computador com o
  AltServer aberto de vez em quando, ele renova sozinho automaticamente.
- **Sideloadly**: basta repetir o passo 4 (arrastar o `.ipa` de novo).

Se no futuro você tiver acesso a um Mac, pode simplesmente abrir
`PaparazziRestyler.xcodeproj` no Xcode e rodar direto no iPhone — nesse caso
a instalação também dura só 7 dias com Apple ID grátis, a menos que você
assine o Apple Developer Program (aí passa a valer por 1 ano e pode publicar
na App Store).

## Estrutura dos arquivos

```
PaparazziRestyler.xcodeproj/         → projeto Xcode (já configurado, pronto para abrir/compilar)
codemagic.yaml                        → configuração da build automática na nuvem
PaparazziRestyler/
├── PaparazziRestylerApp.swift        → ponto de entrada do app
├── ContentView.swift                 → tela principal (imagem + painel)
├── Config.swift                      → chave de API do Gemini (edite aqui!)
├── Models/
│   └── EffectParameters.swift        → os 10 parâmetros + montagem do prompt
├── Services/
│   └── GeminiImageService.swift      → chamada à API do Gemini
├── Views/
│   ├── SliderRow.swift               → linha de slider (ícone + valor + descrição)
│   ├── ToastView.swift               → notificação flutuante
│   └── LoadingOverlayView.swift      → tela de "processando..."
└── Support/
    └── PlaceholderImage.swift        → gera a foto de exemplo inicial
```

## Diferenças em relação ao app web

- **Layout:** no iPhone (tela estreita), a imagem fica em cima e os controles
  ficam roláveis embaixo, em vez de lado a lado — mais fácil de usar com o
  polegar.
- **Upload de foto:** usa o seletor nativo de fotos do iOS (`PhotosPicker`)
  em vez de `<input type="file">`.
- **"Baixar Foto AI":** salva a imagem diretamente no rolo da câmera do
  iPhone (a permissão já está configurada no projeto), em vez de baixar um
  arquivo.
- **Chave de API:** no app web, a chave era injetada automaticamente pelo
  ambiente onde ele rodava. No app iOS, você cola sua chave em `Config.swift`
  (veja o aviso de segurança dentro desse arquivo).

## Próximos passos possíveis

- Se quiser publicar na App Store de verdade, o ideal é criar um pequeno
  backend que guarda a chave do Gemini no servidor, em vez de deixá-la no
  app. Posso te ajudar a montar isso.
- Posso também adicionar suporte a tirar a foto direto pela câmera, salvar
  presets personalizados, ou dar polimento visual adicional (animações,
  ícone do app, etc).
