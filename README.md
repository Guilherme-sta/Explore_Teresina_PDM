<div align="center">

# Explore Teresina

### Guia turístico digital de Teresina, Piauí

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-DD2C00?style=for-the-badge&logo=firebase&logoColor=white)](https://firebase.google.com/)
[![Firestore](https://img.shields.io/badge/Cloud%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com/docs/firestore)
[![Google Maps](https://img.shields.io/badge/Google%20Maps-4285F4?style=for-the-badge&logo=googlemaps&logoColor=white)](https://developers.google.com/maps)

**Descubra Teresina e explore novos destinos.**

</div>

---

## Sobre o projeto

Explore Teresina é um guia turístico digital voltado à descoberta de espaços culturais, históricos e de lazer da capital piauiense. O aplicativo reúne informações sobre locais turísticos e recursos de localização, facilitando a exploração da cidade por moradores e visitantes.

Desenvolvido como trabalho final da disciplina de **Programação para Dispositivos Móveis (PDM)** do Instituto Federal do Piauí (IFPI), o projeto integra Flutter, serviços Firebase e Google Maps, com foco nas plataformas Android e Web.

## Funcionalidades

| Recurso | Descrição |
| --- | --- |
| Autenticação | Acesso por e-mail e senha e integração com login Google. |
| Catálogo turístico | Consulta de locais cadastrados no Cloud Firestore. |
| Favoritos | Armazenamento de locais favoritos associado à conta do usuário. |
| Mapa | Integração cartográfica com Google Maps. |

O projeto também inclui dependências para geolocalização, compartilhamento, navegação externa e preferências locais. A presença dessas bibliotecas não implica que todos os respectivos fluxos estejam concluídos.

## Atores do sistema

| Ator | Responsabilidade |
| --- | --- |
| Visitante | Explorar a proposta do guia turístico. |
| Usuário autenticado | Acessar a conta e manter sua coleção de favoritos. |
| Responsável pelo conteúdo | Manter os registros turísticos no Firebase, mediante acesso autorizado ao projeto. |

Os papéis acima descrevem o domínio da aplicação, não necessariamente perfis de autorização distintos implementados no código.

## Tecnologias utilizadas

| Tecnologia | Versão / restrição declarada | Finalidade |
| --- | --- | --- |
| Flutter | Compatível com o SDK Dart exigido | Framework multiplataforma |
| Dart | `^3.13.3` | Linguagem principal |
| Firebase Core | `^5.2.0` | Inicialização dos serviços Firebase |
| Firebase Auth | `^7.1.0` | Autenticação |
| Cloud Firestore | `^7.2.0` | Persistência de locais e favoritos |
| Google Sign-In | `^7.2.0` | Integração com contas Google |
| Google Maps Flutter | `^2.19.0` | Mapas interativos |
| Geolocator | `^14.1.2` | Serviços de localização |
| GoRouter | `^18.1.4` | Navegação e rotas |
| Provider | `^6.1.5+1` | Gerenciamento de estado |
| Shared Preferences | `^2.5.6` | Preferências locais |
| Cached Network Image | `^4.0.7` | Carregamento e cache de imagens |
| Share Plus | `^13.3.1` | Compartilhamento |
| URL Launcher | `^6.3.3` | Abertura de links externos |
| Flutter SVG | `^2.5.1` | Recursos vetoriais |
| Google Fonts | `^9.0.0` | Tipografia |
| HTTP | `^1.6.0` | Requisições HTTP |
| Pointer Interceptor | `^0.10.1+3` | Interação com elementos incorporados |
| Flutter Test / Flutter Lints | SDK / `^6.0.0` | Testes e análise estática |

As restrições acima são as declaradas no [`pubspec.yaml`](pubspec.yaml). As versões efetivamente resolvidas estão no [`pubspec.lock`](pubspec.lock).

## Arquitetura

A aplicação utiliza Flutter na interface e integra serviços gerenciados do Firebase para autenticação e persistência. O mapa depende das APIs do Google Maps específicas de cada plataforma.

O diagrama representa a integração lógica dos principais componentes, sem pressupor uma estrutura interna de classes específica.

```mermaid
flowchart TD
    A[Usuário] --> B[Aplicação Flutter]
    B --> C[Firebase Authentication]
    B --> D[Cloud Firestore]
    B --> E[Google Maps]
    D --> F[Locais turísticos]
    D --> G[Favoritos por usuário]
```

## Estrutura de diretórios

```text
Explore_Teresina_PDM/
├── android/                 # Configuração Android
├── assets/                  # Recursos visuais e fontes
├── ios/                     # Configuração iOS
├── lib/                     # Código-fonte Dart
├── test/                    # Testes automatizados
├── tool/                    # Ferramentas auxiliares
├── web/                     # Configuração Web
├── windows/                 # Configuração Windows
├── .firebaserc              # Associação ao projeto Firebase
├── analysis_options.yaml    # Configuração da análise estática
├── firebase.json            # Configuração Firebase
├── firestore.indexes.json   # Índices do Firestore
├── firestore.rules          # Regras de segurança do Firestore
├── pubspec.lock             # Dependências resolvidas
├── pubspec.yaml             # Dependências e recursos da aplicação
└── README.md                # Documentação do projeto
```

### Recursos visuais

| Diretório | Finalidade |
| --- | --- |
| `assets/logo/` | Identidade visual |
| `assets/icones/` | Ícones da interface |
| `assets/icones/categorias/` | Ícones das categorias |
| `assets/png/pins/` | Marcadores cartográficos |
| `assets/images/locais/` | Imagens dos locais turísticos |
| `assets/fonts/` | Fonte Plus Jakarta Sans |

Os créditos das fotografias estão disponíveis em [`assets/images/locais/CREDITOS.md`](assets/images/locais/CREDITOS.md).

## Pré-requisitos

- Flutter SDK com Dart compatível com a restrição `^3.13.3`.
- Git.
- Android SDK e emulador ou dispositivo físico para execução Android.
- Chrome para desenvolvimento Web.
- Projeto Firebase configurado e acesso autorizado aos serviços utilizados.
- Chaves das APIs Google Maps para utilização dos mapas.
- Firebase CLI e FlutterFire CLI para configurar outro projeto Firebase.

Verifique o ambiente:

```bash
flutter doctor
flutter --version
```

## Instalação e execução

### 1. Clonar o repositório

```bash
git clone https://github.com/Guilherme-sta/Explore_Teresina_PDM.git
cd Explore_Teresina_PDM
```

### 2. Instalar as dependências

```bash
flutter pub get
```

### 3. Configurar os serviços

Configure Firebase e Google Maps conforme as seções seguintes. O acesso ao projeto Firebase original depende das permissões e configurações existentes.

### 4. Executar a aplicação

Liste os dispositivos disponíveis:

```bash
flutter devices
```

Android (com dispositivo ou emulador disponível):

```bash
flutter run
```

Web:

```bash
flutter run -d chrome
```

Para testar o mapa Web, siga o procedimento de compilação e configuração da chave descrito abaixo.

## Configuração do Firebase

Para utilizar um projeto Firebase próprio, crie um projeto no console e instale as ferramentas de configuração, caso ainda não estejam disponíveis:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

No console Firebase:

1. Registre os aplicativos Android e Web.
2. Habilite os provedores de autenticação por e-mail/senha e Google.
3. Crie o banco Cloud Firestore.
4. Revise as regras e os índices antes da publicação.
5. Configure os domínios autorizados para autenticação Web.
6. Registre as impressões digitais do certificado Android utilizado, conforme necessário para o login Google.

Para publicar as regras e os índices no projeto autorizado, confira primeiro o projeto selecionado:

```bash
firebase use
firebase deploy --only firestore:rules,firestore:indexes
```

Um novo banco não contém automaticamente o catálogo turístico do projeto original. Os registros precisam ser cadastrados ou importados de acordo com o modelo utilizado pela aplicação.

## Configuração do Google Maps

### Android

Habilite o Maps SDK for Android no Google Cloud e adicione a chave ao arquivo local `android/local.properties`:

```properties
MAPS_API_KEY=sua_chave_android
```

Restrinja a chave ao identificador do aplicativo e à impressão SHA-1 do certificado correspondente. Não versione o arquivo de configuração local.

Para consultar as assinaturas de desenvolvimento no Windows (PowerShell):

```powershell
cd android
.\gradlew.bat signingReport
cd ..
```

### Web

Habilite a Maps JavaScript API e configure uma chave com restrições de origem adequadas aos domínios utilizados. No PowerShell:

```powershell
$env:GOOGLE_MAPS_WEB_API_KEY = 'sua_chave_web'
flutter build web
./tool/configure_web_maps.ps1
```

O script ajusta o carregamento da API na saída compilada. Sirva o diretório `build/web` por HTTP localmente ou por HTTPS em produção. A chave Web pode ser inspecionada no navegador, portanto as restrições são essenciais.

Sem uma chave configurada, é possível gerar o build Web normalmente; o mapa apresenta um aviso de indisponibilidade.

## Testes e qualidade de código

Análise estática:

```bash
flutter analyze
```

Testes automatizados:

```bash
flutter test
```

Verificação de formatação:

```bash
dart format --output=none --set-exit-if-changed lib test
```

## Compilação e distribuição

### Android

```bash
flutter build apk
```

Artefato padrão: `build/app/outputs/flutter-apk/app-release.apk`.

Para distribuição em loja, configure a assinatura de produção e utilize o formato exigido pela plataforma.

### Web

```bash
flutter build web
```

A saída está em `build/web/`. Configure a chave do mapa no artefato conforme o procedimento anterior e publique os arquivos em um serviço de hospedagem estática. Caso sejam utilizadas rotas por caminho, configure o redirecionamento das rotas da aplicação para `index.html`.

Nenhum endereço público de deploy foi confirmado nesta documentação.

## Decisões técnicas

**Flutter e Dart.** Uma base de código compartilhada atende às interfaces Android e Web.

**Firebase Authentication.** A gestão da identidade é delegada a um serviço especializado, integrado ao aplicativo.

**Cloud Firestore.** O catálogo turístico e os favoritos são persistidos em uma base de documentos, com regras de segurança próprias.

**Google Maps.** As APIs de mapas possuem configuração e restrições de chave específicas para Android e Web.

**Provider e GoRouter.** As dependências oferecem mecanismos para gerenciamento de estado e navegação declarativa.

## Segurança e privacidade

- Restrinja as chaves Google Maps por plataforma, origem e API.
- Não publique credenciais administrativas, chaves privadas ou arquivos de contas de serviço.
- Revise as regras do Firestore e teste o isolamento dos favoritos entre contas.
- Solicite permissões de localização apenas quando necessárias e trate a recusa do usuário.
- Mantenha os créditos e as condições de uso das fotografias.

## Contexto acadêmico

| Informação | Descrição |
| --- | --- |
| Instituição | Instituto Federal do Piauí (IFPI) |
| Disciplina | Programação para Dispositivos Móveis (PDM) |
| Projeto | Explore Teresina |
| Plataformas documentadas | Android e Web |
| Repositório | [Guilherme-sta/Explore_Teresina_PDM](https://github.com/Guilherme-sta/Explore_Teresina_PDM) |

## Colaboradores

<table>
  <tr>
    <td align="center">
      <a href="https://github.com/matheusydev">
        <img src="https://github.com/matheusydev.png" width="100px" alt="Matheus Ylan"/><br>
        <sub><b>Matheus Ylan</b></sub>
      </a>
    </td>
    <td align="center">
      <a href="https://github.com/NicolasDamasceno">
        <img src="https://github.com/NicolasDamasceno.png" width="100px" alt="Nicolas Damasceno"/><br>
        <sub><b>Nicolas Damasceno</b></sub>
      </a>
    </td>
    <td align="center">
      <a href="https://github.com/Guilherme-sta">
        <img src="https://github.com/Guilherme-sta.png" width="100px" alt="Guilherme Alves"/><br>
        <sub><b>Guilherme Alves</b></sub>
      </a>
    </td>
    <td align="center">
      <a href="https://github.com/Hiltons">
        <img src="https://github.com/Hiltons.png" width="100px" alt="Hiltons"/><br>
        <sub><b>Hiltons</b></sub>
      </a>
    </td>
  </tr>
</table>
