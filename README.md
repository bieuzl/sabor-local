<div align="center">
  <img src="docs/images/logo.png" alt="Sabor Local Logo" width="130" />

  <h1>Sabor Local</h1>
  <p><strong>Seu sabor mineiro dentro da capital — aplicativo nativo de delivery em Flutter (iOS) com backend REST, verificação transacional por OTP, pagamentos integrados e rastreamento em tempo real.</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/iOS%20%7C%20Xcode-000000?style=for-the-badge&logo=apple&logoColor=white" alt="iOS Xcode" />
    <img src="https://img.shields.io/badge/Xano-1E62D0?style=for-the-badge&logo=databricks&logoColor=white" alt="Xano" />
    <img src="https://img.shields.io/badge/Firebase-DD2C00?style=for-the-badge&logo=firebase&logoColor=white" alt="Firebase" />
    <img src="https://img.shields.io/badge/Asaas-0030B9?style=for-the-badge&logo=pix&logoColor=white" alt="Asaas" />
    <img src="https://img.shields.io/badge/Brevo-0B996E?style=for-the-badge&logo=maildotru&logoColor=white" alt="Brevo" />
  </p>

  <p>
    <a href="#sobre-o-projeto">Sobre</a> •
    <a href="#preview-do-aplicativo">Preview</a> •
    <a href="#jornada-e-funcionalidades">Funcionalidades</a> •
    <a href="#engenharia-e-decisões-técnicas">Engenharia</a> •
    <a href="#arquitetura-e-fluxos">Arquitetura</a> •
    <a href="#modelagem-de-dados-e-endpoints">Dados & APIs</a> •
    <a href="#como-executar">Como Executar</a> •
    <a href="#equipe">Equipe</a>
  </p>
</div>

---

## Sobre o Projeto

O **Sabor Local** nasceu com o objetivo de ir além de um protótipo acadêmico estático e entregar uma **experiência real de delivery de ponta a ponta** para uma cozinha artesanal de culinária mineira em São Paulo.

Em vez de simular telas isoladas com dados mocados, o projeto foi construído, compilado em modo `--release` via **Xcode** e validado diretamente em dispositivo físico **iPhone**, integrando serviços reais de mercado em toda a cadeia do pedido:

- **Autenticação segura e cadastro à prova de falhas** com validação de CPF, consulta de CEP, código OTP por e-mail via **Brevo** e login social via **Firebase (Google)**;
- **Experiência de compra focada em conversão**, com cálculo de taxa/tempo por distância, meta de frete grátis, sugestões de cross-sell, motor de cupons e programa de fidelidade;
- **Checkout e cobrança real** integrados à API do **Asaas** (Pix e cartões salvos) com código de validação de 4 dígitos para entrega;
- **Pós-compra vivo**, com notificações nativas no iOS a cada mudança de status e acompanhamento do entregador em mapa interativo com linha do tempo sincronizada.

---

## Preview do Aplicativo

### Experiência Inicial & Descoberta

<div align="center">
  <table>
    <tr>
      <td align="center"><img src="docs/images/01-boas-vindas.png" width="190" alt="Boas-vindas" /><br /><sub><b>Boas-vindas</b></sub></td>
      <td align="center"><img src="docs/images/02-login.png" width="190" alt="Login" /><br /><sub><b>Login & Google Auth</b></sub></td>
      <td align="center"><img src="docs/images/03-home.png" width="190" alt="Home" /><br /><sub><b>Home & Cardápio</b></sub></td>
      <td align="center"><img src="docs/images/04-sacola.png" width="190" alt="Sacola" /><br /><sub><b>Sacola & Cross-sell</b></sub></td>
    </tr>
  </table>
</div>

### Cupons, Checkout & Rastreamento

<div align="center">
  <table>
    <tr>
      <td align="center"><img src="docs/images/05-cupons.png" width="190" alt="Cupons" /><br /><sub><b>Cupons de Desconto</b></sub></td>
      <td align="center"><img src="docs/images/06-checkout.png" width="190" alt="Checkout" /><br /><sub><b>Checkout & Pagamento</b></sub></td>
      <td align="center"><img src="docs/images/07-pedido-confirmado.png" width="190" alt="Pedido Confirmado" /><br /><sub><b>Confirmação & Notificação</b></sub></td>
      <td align="center"><img src="docs/images/08-rastreamento.png" width="190" alt="Rastreamento" /><br /><sub><b>Rastreamento no Mapa</b></sub></td>
    </tr>
  </table>
</div>

---

## Jornada e Funcionalidades

### 1. Onboarding, Cadastro em 2 Etapas e Autenticação
- **Separação cognitiva do formulário:** Etapa 1 dedicada aos dados pessoais (nome, e-mail, CPF com validação algorítmica dos dígitos verificadores, telefone e senha) e Etapa 2 isolada para o endereço de entrega (CEP, logradouro, número, complemento, bairro, cidade e UF).
- **Verificação real por código OTP (6 dígitos):** Disparo de e-mail transacional com código numérico válido por **5 minutos** e opção de reenvio controlado.
- **Autenticação flexível:** Login tradicional com e-mail/senha via token JWT (Xano), opção *Manter conectado*, recuperação de senha e entrada rápida via **Google Sign-In (Firebase Auth)**.

### 2. Cardápio, Descoberta e Conversão
- **Home personalizada:** Saudação com nome e foto do usuário, seletor rápido de endereço de entrega, busca em tempo real e carrossel de banners promocionais.
- **Navegação por categorias:** Filtros instantâneos (*Destaques*, *Pratos Feitos*, *Porções*, *Favoritos*) e cálculo dinâmico de taxa e tempo estimado de entrega.
- **Sacola inteligente:** Barra de progresso visual indicando quanto falta para atingir **entrega grátis** (pedidos acima de R$ 59,90) e vitrine horizontal de **cross-sell** (*Complete seu pedido* com bebidas naturais).
- **Motor de cupons:** Modal dedicado com entrada manual ou seleção de cupons disponíveis (`BEMVINDO50`, `FAMILIA25`, `CAPITAL20`, `MINEIRO10`, `SABOR5`), validando pedido mínimo, destacando automaticamente o *Melhor desconto* e calculando a economia exata no carrinho.
- **Perfil e fidelidade:** Menu lateral com acompanhamento de fidelidade (*10 pedidos → 65% OFF*), gestão de endereços, favoritos, histórico de pedidos e preferências de notificações e vibração.

### 3. Checkout e Pagamentos (Asaas)
- **Modalidade flexível:** Alternância direta entre **Entrega** (com validação de distância e previsão de chegada) e **Retirada** no balcão.
- **Integração com Asaas:** Suporte a pagamento via **Pix** com confirmação e gestão de **cartões de crédito salvos**.
- **Segurança no recebimento:** Cada pedido aprovado gera um **código de entrega de 4 dígitos** (com botão de cópia rápida) para confirmação presencial com o entregador.

### 4. Pós-Compra, Notificações iOS e Rastreamento
- **Notificações nativas no iOS:** Disparo automático de alertas locais no aparelho acompanhando a evolução do pedido (*Pedido confirmado*, *Em preparo*, *Saiu para entrega*, *Chegando*).
- **Mapa interativo e barra de progresso:** Visualização da rota traçada até o cliente com ícone animado do entregador, controles de zoom/centralização, distância restante, previsão atualizada e linha do tempo dividida em 4 estágios (*Confirmado → Preparo → Em rota → Chegando*).

---

## Engenharia e Decisões Técnicas

Durante o desenvolvimento, o projeto enfrentou problemas reais de sistemas em produção que exigiram refatorações arquiteturais importantes:

### 1. Eliminação de "Contas Fantasma" (Cadastro Atômico pós-OTP)
- **Problema identificado:** Na primeira versão do fluxo, clicar em *Cadastrar* já inseria o usuário na tabela `user` e gravava estado local antes da confirmação do e-mail. Se o usuário fechasse o app na tela do código OTP e abrisse novamente, o e-mail ficava travado como *"já cadastrado"* ou o aparelho já entrava autenticado sem nunca ter validado o código.
- **Solução aplicada:** Reengenharia completa do fluxo no app e no backend:
  - Os dados das Etapas 1 e 2 são mantidos exclusivamente em memória através da estrutura `DadosCadastroPendente` — nada é gravado no `SharedPreferences`, `FFAppState` ou banco de dados antes da validação.
  - O endpoint de envio verifica duplicidade na tabela `user`, gera o código OTP de 6 dígitos e grava apenas um registro temporário em `email_verification` (`usado: false`, expiração de 5 minutos).
  - Apenas quando o usuário informa o código correto na tela de verificação, o endpoint `POST auth/signup` valida o OTP, invalida o código (`usado: true`) e persiste de forma encadeada `user`, `CLIENTE`, `CEP` e `ENDERECO`.
  - Após a criação da conta, o app limpa a pilha de cadastro e retorna explicitamente para a tela de **Login**, garantindo validação completa da autenticação com as credenciais recém-criadas.

### 2. Desacoplamento de Provedor de E-mail (SendGrid → Brevo sem rebuild)
- **Problema identificado:** Durante os testes finais em dispositivo físico, a conta gratuita do SendGrid atingiu o teto de envios (`Maximum credits exceeded`), bloqueando o cadastro de novos usuários.
- **Solução aplicada:** Como o disparo de e-mail estava centralizado no backend (Xano) atrás de um contrato REST estável, foi possível migrar a integração para a API transacional da **Brevo** (`POST https://api.brevo.com/v3/smtp/email`) utilizando variáveis de ambiente dinâmicas (`brevo_api_key` e `brevo_from_email`). O novo provedor entrou em produção **sem necessidade de alterar uma única linha no Flutter nem reinstalar o binário no iPhone**.

### 3. Segurança e Higiene de Credenciais
- **Segredos fora do código-fonte:** Todas as chaves sensíveis de terceiros (**Asaas** e **Brevo**) são armazenadas exclusivamente nas *Environment Variables* do backend (Xano), nunca versionadas no repositório. Referências residuais no cliente foram sanitizadas com `String.fromEnvironment`.
- **Qualidade de código e build nativo:** Todo o projeto foi auditado com `flutter analyze` (**0 erros**), separado do cache de exportação com `.gitignore` limpo (excluindo `build/`, `ios/Pods/` e `.dart_tool/`) e compilado nativamente em modo `--release` no iPhone.

---

## Arquitetura e Fluxos

### Visão Geral dos Serviços

```mermaid
flowchart LR
    App["App Mobile<br/>(Flutter · iOS / Xcode)"]

    App <-->|"REST API + JWT"| Xano["Backend & Banco Relacional<br/>(Xano)"]
    App <-->|"OAuth 2.0"| Firebase["Firebase Auth<br/>(Login com Google)"]

    Xano <-->|"Pix & Cartões"| Asaas["Asaas API<br/>(Gateway de Pagamentos)"]
    Xano -->|"OTP 6 dígitos"| Brevo["Brevo API<br/>(E-mail Transacional)"]
```

### Fluxo Atômico de Cadastro com Verificação OTP

```mermaid
sequenceDiagram
    actor U as Usuário
    participant App as App Flutter (Memória)
    participant Xano as Backend Xano
    participant Brevo as API Brevo

    U->>App: Preenche Etapa 1 (Dados + CPF) e Etapa 2 (Endereço)
    App->>Xano: POST /sendgrid/validate { email }
    Xano->>Xano: Verifica se e-mail já existe em `user`
    alt E-mail já cadastrado
        Xano-->>App: HTTP 400 ("Este e-mail já está cadastrado.")
    else E-mail disponível
        Xano->>Xano: Gera OTP (6 dígitos, TTL 5 min) em `email_verification`
        Xano->>Brevo: Envia e-mail transacional com código OTP
        Xano-->>App: HTTP 200 (Código enviado)
        App->>U: Abre tela de verificação (mantém dados só em memória)
    end

    Note over U,App: Se o usuário fechar o app aqui, nenhuma conta foi criada no banco.

    U->>App: Digita código OTP de 6 dígitos
    App->>Xano: POST /auth/signup { dados + endereço + verification_code }
    Xano->>Xano: Valida OTP (não usado + não expirado)
    alt Código inválido ou expirado
        Xano-->>App: HTTP 400 ("Código inválido ou expirado.")
    else Código válido
        Xano->>Xano: Marca OTP como usado e cria user + CLIENTE + CEP + ENDERECO
        Xano-->>App: HTTP 200 (Conta criada)
        App->>U: Exibe confirmação e redireciona para tela de Login
    end
```

### Stack Tecnológica

| Camada | Tecnologia | Papel no Sistema |
| :--- | :--- | :--- |
| **Mobile** | Flutter & Dart (iOS / Xcode) | UI nativa, gestão de estado (`FFAppState` / `SharedPreferences`), mapas e notificações locais iOS |
| **Backend & Banco** | Xano | APIs REST, autenticação JWT, validação transacional de OTP e banco de dados relacional |
| **Autenticação Social** | Firebase Auth | Fluxo OAuth integrado com conta Google |
| **Pagamentos** | Asaas | Geração e confirmação de cobranças Pix e processamento de cartões |
| **E-mail Transacional** | Brevo | Envio de códigos OTP de 6 dígitos com template HTML personalizado |

---

## Modelagem de Dados e Endpoints

### Principais Entidades (Xano)

| Tabela | Responsabilidade |
| :--- | :--- |
| `user` | Credenciais de acesso, e-mail normalizado (`to_lower`), status `email_verificado`, CPF e celular |
| `CLIENTE` | Perfil do comprador vinculado ao `user_id` para histórico de pedidos e fidelidade |
| `CEP` / `ENDERECO` | Cadastro normalizado de endereços vinculados ao `cliente_id` com marcação de endereço padrão |
| `email_verification` | Controle temporário de códigos OTP (código de 6 dígitos, `otp_expires_at` de 5 min e flag `usado`) |

### Principais Rotas de Autenticação

| Método | Endpoint | Função |
| :--- | :--- | :--- |
| `POST` | `/api:LDo6ioPS/sendgrid/validate` | Valida disponibilidade do e-mail, gera OTP de 6 dígitos e dispara via Brevo |
| `POST` | `/api:LDo6ioPS/auth/signup` | Valida o `verification_code` e cria atomicamente `user`, `CLIENTE` e `ENDERECO` |
| `POST` | `/api:LhnJd77U/auth/login` | Autentica credenciais e retorna `authToken` JWT e perfil do usuário |

---

## Como Executar

### Pré-requisitos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x+)
- [Xcode](https://developer.apple.com/xcode/) e **CocoaPods** (para execução em simulador ou iPhone físico)

### Instalação e Execução

```bash
# 1. Clone o repositório
git clone https://github.com/bieuzl/sabor-local.git
cd sabor-local

# 2. Instale as dependências Dart/Flutter
flutter pub get

# 3. Instale as dependências nativas do iOS (macOS)
cd ios && pod install && cd ..

# 4. Valide o código
flutter analyze

# 5. Execute no simulador ou dispositivo físico
flutter run
```

> **Sobre variáveis de ambiente e chaves de API:** Nenhuma chave privada está versionada neste repositório. As credenciais das APIs externas (`asaas_key`, `brevo_api_key` e `brevo_from_email`) ficam isoladas nas variáveis de ambiente do backend **Xano**.

---

## Equipe

Projeto desenvolvido no curso de **Análise e Desenvolvimento de Sistemas — Faculdade Impacta** (**Grupo FN**).

- **Gabriel de França Castro** — Desenvolvimento Mobile, Integrações de APIs & Arquitetura ([Portfólio](https://my-portfolio-seven-beryl-94.vercel.app/))
- **Yuri** — Colaboração e desenvolvimento (**Grupo FN**)
- **Vinicius** — Colaboração e desenvolvimento (**Grupo FN**)
- **Alexandre** — Colaboração e desenvolvimento (**Grupo FN**)
- **Jhow** — Colaboração e desenvolvimento (**Grupo FN**)
- **Peu** — Colaboração e desenvolvimento (**Grupo FN**)
