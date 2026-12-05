<div align="center">
  <img src="docs/images/logo.png" alt="Sabor Local Logo" width="130" />

  <h1>Sabor Local</h1>
  <p><strong>Seu sabor mineiro dentro da capital — app nativo de delivery com pagamentos integrados e rastreamento em tempo real.</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white" alt="iOS" />
    <img src="https://img.shields.io/badge/Xano-1E62D0?style=for-the-badge&logo=databricks&logoColor=white" alt="Xano" />
    <img src="https://img.shields.io/badge/Firebase-DD2C00?style=for-the-badge&logo=firebase&logoColor=white" alt="Firebase" />
    <img src="https://img.shields.io/badge/Asaas-0030B9?style=for-the-badge&logo=pix&logoColor=white" alt="Asaas" />
    <img src="https://img.shields.io/badge/Brevo-0B996E?style=for-the-badge&logo=maildotru&logoColor=white" alt="Brevo" />
  </p>

  <p>
    <a href="#-preview-do-aplicativo">Preview</a> •
    <a href="#-funcionalidades">Funcionalidades</a> •
    <a href="#-arquitetura">Arquitetura</a> •
    <a href="#-como-executar">Como Executar</a> •
    <a href="#-equipe">Equipe</a>
  </p>
</div>

---

## Sobre o Projeto

O **Sabor Local** é um aplicativo mobile de delivery de culinária mineira artesanal desenvolvido em **Flutter** (compilado nativamente para **iOS via Xcode**) com backend REST em **Xano**. O projeto cobre a jornada completa de compra: onboarding e cadastro seguro com verificação por código OTP, exploração do cardápio, sacola com metas de frete grátis e cupons, checkout integrado ao **Asaas**, notificações de status no iOS e acompanhamento da rota em mapa interativo.

---

## 📱 Preview do Aplicativo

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

## ✨ Funcionalidades

- **Autenticação & Segurança no Cadastro**
  - Fluxo de cadastro dividido em **2 etapas** (dados pessoais + endereço de entrega com consulta de CEP).
  - Validação algorítmica de **CPF** e força de senha em tempo real.
  - Verificação de e-mail via **código OTP de 6 dígitos (Brevo)** com expiração em 5 minutos: a conta só é gravada no banco após a confirmação do código, evitando cadastros órfãos.
  - Login com e-mail/senha, recuperação de conta e autenticação social via **Google (Firebase)**.
- **Cardápio, Sacola & Conversão**
  - Busca de pratos, filtros por categoria (*Destaques*, *Pratos Feitos*, *Porções*, *Favoritos*) e cálculo de taxa e tempo estimado de entrega.
  - Barra de progresso para **frete grátis**, sugestões de bebidas (*cross-sell*) e modal de **cupons de desconto** com cálculo automático da economia.
  - Programa de fidelidade integrado no perfil do cliente.
- **Checkout & Pagamentos (Asaas)**
  - Escolha entre **Entrega** ou **Retirada** na cozinha.
  - Integração com a API do **Asaas** para pagamento via **Pix** e **cartões salvos**.
  - Geração de **código de entrega de 4 dígitos** para validação no recebimento.
- **Rastreamento & Notificações iOS**
  - Disparo de **notificações no iOS** a cada mudança de status do pedido.
  - Linha do tempo em etapas (*Confirmado → Preparo → Em rota → Chegando*) sincronizada com mapa interativo, rota traçada, distância e previsão de chegada.

---

## 🏗 Arquitetura

```mermaid
flowchart LR
    App["📱 App Mobile\n(Flutter · iOS / Xcode)"]

    App <-->|"REST API + JWT"| Xano["⚙️ Backend & DB\n(Xano)"]
    App <-->|"OAuth 2.0"| Firebase["🔥 Firebase Auth\n(Login com Google)"]

    Xano <-->|"Pix & Cartões"| Asaas["💳 Asaas API\n(Pagamentos)"]
    Xano -->|"OTP 6 dígitos"| Brevo["✉️ Brevo API\n(E-mail Transacional)"]
```

| Camada | Tecnologia | Responsabilidade |
| :--- | :--- | :--- |
| **Mobile** | Flutter & Dart (iOS / Xcode) | Interface nativa, gestão de estado, mapas e notificações locais |
| **Backend & Banco** | Xano | APIs REST, regras de negócio, validação OTP e persistência relacional |
| **Autenticação Social** | Firebase Auth | Fluxo de login integrado com conta Google |
| **Pagamentos** | Asaas | Processamento de cobranças Pix e cartões tokenizados |
| **E-mail Transacional** | Brevo | Envio de códigos OTP de verificação de cadastro |

---

## 🚀 Como Executar

### Pré-requisitos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x+)
- [Xcode](https://developer.apple.com/xcode/) e CocoaPods (para build iOS)

### Passo a passo

```bash
# 1. Clone o repositório
git clone https://github.com/bieuzl/sabor-local.git
cd sabor-local

# 2. Instale as dependências
flutter pub get

# 3. Instale os pods do iOS (macOS)
cd ios && pod install && cd ..

# 4. Execute no simulador ou dispositivo físico
flutter run
```

> **Variáveis de ambiente:** Nenhuma chave privada está versionada neste repositório. As credenciais das APIs (**Asaas** e **Brevo**) são gerenciadas como variáveis de ambiente diretamente no backend (**Xano**).

---

## 👥 Equipe

Projeto desenvolvido no curso de **Análise e Desenvolvimento de Sistemas (Faculdade Impacta)** — **Grupo FN**.

- **Gabriel de França Castro** — Desenvolvimento Mobile, Integrações & Arquitetura ([Portfólio](https://my-portfolio-seven-beryl-94.vercel.app/))
- **Alexandre, Jhow, Peu, Yuri e Vinicius** — Grupo FN
