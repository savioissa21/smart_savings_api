# Smart Savings: aplicativo móvel para gestão de metas de economia pessoal

> Trabalho prático da disciplina de Desenvolvimento Mobile: aplicativo Flutter que consome uma API REST e realiza um CRUD completo, aplicando abas, listas, gerenciamento de estado com Provider, arquitetura MVVM e validação de dados.

**Autor:** Savio Issa de Sousa<br>
**Instituição:** Instituto Federal Goiano<br>
**Curso:** Sistemas de Informação<br>
**Professor:** Junio Cezar<br>
**Data:** 7 de dezembro de 2026

---

## Sumário

1. [Introdução](#1-introdução)
2. [Objetivos](#2-objetivos)
3. [Justificativa](#3-justificativa)
4. [Fundamentação teórica](#4-fundamentação-teórica)
5. [Metodologia](#5-metodologia)
6. [Resultados](#6-resultados)
7. [Testes e validação](#7-testes-e-validação)
8. [Como executar](#8-como-executar)
9. [Conclusão e trabalhos futuros](#9-conclusão-e-trabalhos-futuros)
10. [Referências](#10-referências)

---

## 1. Introdução

Guardar dinheiro para um objetivo específico (uma viagem, um notebook, uma reserva de emergência) é mais fácil quando o progresso é visível. Muitas pessoas, porém, controlam essas economias de forma informal, em anotações ou planilhas, o que dificulta saber quanto já foi guardado e quanto falta.

O **Smart Savings** é um aplicativo móvel que funciona como um "cofrinho digital" organizado por metas. O usuário cadastra uma meta com valor-alvo e data limite, registra depósitos e retiradas e acompanha o progresso de cada objetivo. Quando o valor guardado atinge o valor-alvo, a meta passa automaticamente para a aba de metas concluídas.

O projeto tem duas partes:

- uma **API REST** em Java/Spring Boot, responsável pelas regras de negócio e pela persistência;
- um **aplicativo móvel** em Flutter, que consome essa API e aplica os conceitos vistos em sala de aula.

## 2. Objetivos

### 2.1 Objetivo geral

Desenvolver um aplicativo móvel em Flutter que consuma uma API REST e realize as operações de CRUD (criar, ler, atualizar e excluir) sobre metas de economia, aplicando boas práticas de arquitetura e de experiência do usuário.

### 2.2 Objetivos específicos

- Implementar uma API REST com os endpoints de CRUD de metas e de registro de movimentações.
- Consumir a API no aplicativo por meio do pacote `http`, com tratamento de erros de rede, tempo limite e respostas inválidas.
- Organizar o código do aplicativo segundo o padrão **MVVM** (Model–View–ViewModel).
- Gerenciar o estado da aplicação com o pacote **Provider** (`ChangeNotifier`).
- Organizar a navegação com **abas** (metas em andamento e metas concluídas).
- Exibir os dados em **listas** (lista de metas e histórico de movimentações).
- Aplicar **validação** de dados nos formulários do aplicativo e também na API.
- Verificar o funcionamento com testes automatizados de unidade e de widget.

## 3. Justificativa

O tema de finanças pessoais tem uma aplicação prática clara e exige, ao mesmo tempo, os recursos técnicos pedidos no trabalho. Uma meta tem um ciclo de vida completo (criação, consulta, edição e exclusão), o que justifica o CRUD. Ela também tem dois estados naturais (em andamento e concluída), que justificam o uso de abas. O histórico de movimentações justifica o uso de listas. Por fim, os valores monetários e as datas exigem validação cuidadosa.

## 4. Fundamentação teórica

**API REST.** O estilo arquitetural REST (FIELDING, 2000) organiza a comunicação cliente-servidor em torno de recursos identificados por URIs e manipulados pelos verbos HTTP (`GET`, `POST`, `PUT`, `DELETE`). Os dados trafegam em JSON.

**MVVM.** O padrão Model–View–ViewModel (GOSSMAN, 2005) separa a interface (View) da lógica de apresentação (ViewModel) e dos dados (Model). A View apenas exibe o estado e repassa ações do usuário. O ViewModel concentra o estado e as regras de apresentação e notifica a View quando algo muda. Isso facilita a manutenção e permite testar a lógica sem a interface.

**Gerenciamento de estado com Provider.** No Flutter, o pacote Provider (DART TEAM, 2025) disponibiliza objetos para a árvore de widgets. Combinado com `ChangeNotifier`, permite que a View seja reconstruída automaticamente quando o ViewModel chama `notifyListeners()`.

**Validação.** A validação ocorre em duas camadas. No cliente, ela dá retorno imediato ao usuário. No servidor, ela garante a integridade dos dados independentemente do cliente usado (Bean Validation, no Spring Boot).

## 5. Metodologia

O desenvolvimento seguiu uma abordagem incremental: primeiro a API (modelagem, endpoints, validação e testes), depois o aplicativo, camada por camada (Model → Service → ViewModel → View), validando cada etapa com testes automatizados e execução no emulador Android.

### 5.1 Tecnologias utilizadas

| Camada | Tecnologia | Uso no projeto |
|---|---|---|
| Aplicativo | Flutter 3 / Dart 3 | Interface com Material 3 |
| Estado | `provider` | `ChangeNotifierProvider`, `Consumer`, `context.watch/read` |
| Rede | `http` | Requisições REST para a API |
| Formatação | `intl` | Moeda (R$) e datas no padrão brasileiro |
| API | Java 17 + Spring Boot 3.4 | Endpoints REST |
| Persistência | Spring Data JPA + H2 (em memória) | Armazenamento das metas e movimentações |
| Validação (API) | Jakarta Bean Validation | `@NotBlank`, `@Positive`, `@NotNull` |
| Testes | `flutter_test`, JUnit 5, MockMvc | Testes automatizados |

### 5.2 Arquitetura geral

```mermaid
flowchart LR
    subgraph App["Aplicativo Flutter (MVVM)"]
        V["View<br/>goal_list_view, goal_details_view,<br/>add_goal_modal, add_deposit_modal"]
        VM["ViewModel<br/>GoalViewModel (ChangeNotifier)"]
        S["Service<br/>GoalApiService"]
        M["Model<br/>GoalModel, DepositModel"]
        V -- "ações do usuário" --> VM
        VM -- "notifyListeners() via Provider" --> V
        VM --> S
        S --> M
    end
    subgraph API["API Spring Boot"]
        C["GoalController"] --> SV["GoalService"] --> R["GoalRepository"] --> DB[("H2")]
    end
    S -- "HTTP + JSON" --> C
```

### 5.3 Estrutura do repositório

```text
.
├── src/                         # API Spring Boot
│   ├── main/java/com/smartsavings/
│   │   ├── controller/          # Endpoints REST
│   │   ├── service/             # Regras de negócio
│   │   ├── repository/          # Acesso a dados (JPA)
│   │   ├── entity/              # Entidades Goal, Deposit e GoalStatus
│   │   ├── dto/                 # Objetos de requisição/resposta com validação
│   │   ├── exception/           # Tratamento global de erros
│   │   └── config/              # Configuração de CORS
│   └── test/                    # Testes da API
├── mobile/                      # Aplicativo Flutter
│   ├── lib/
│   │   ├── main.dart            # Ponto de entrada e registro do Provider
│   │   ├── models/              # Model: GoalModel, DepositModel
│   │   ├── services/            # Comunicação com a API
│   │   ├── viewmodels/          # ViewModel: GoalViewModel
│   │   └── views/               # Telas e modais
│   └── test/                    # Testes de unidade e de widget
└── docs/screenshots/            # Capturas de tela do aplicativo
```

### 5.4 Modelo de dados

| Entidade | Atributos |
|---|---|
| **Meta (Goal)** | `id`, `title`, `targetAmount`, `currentAmount`, `dueDate`, `status` (`EM_ANDAMENTO` ou `CONCLUIDA`), `deposits` |
| **Movimentação (Deposit)** | `id`, `amount` (positivo = depósito, negativo = retirada), `date` |

Regra de negócio: a cada movimentação, a API recalcula `currentAmount`. Se ele for maior ou igual a `targetAmount`, o status passa para `CONCLUIDA`; caso contrário, volta para `EM_ANDAMENTO`.

### 5.5 Endpoints da API

Base: `http://localhost:8080/api`

| Operação CRUD | Método | Endpoint | Corpo da requisição | Resposta |
|---|---|---|---|---|
| **Read** | `GET` | `/goals` | — | `200` lista de metas |
| **Create** | `POST` | `/goals` | `{ "title", "targetAmount", "dueDate" }` | `201` meta criada |
| **Update** | `PUT` | `/goals/{id}` | `{ "title", "targetAmount", "dueDate" }` | `200` meta atualizada |
| **Delete** | `DELETE` | `/goals/{id}` | — | `204` sem conteúdo |
| Movimentação | `POST` | `/goals/{id}/deposits` | `{ "amount", "date" }` | `201` meta atualizada |

Em caso de erro de validação, a API responde `400` com as mensagens por campo:

```json
{
  "status": 400,
  "error": "Dados inválidos.",
  "details": { "title": "O título é obrigatório." }
}
```

O aplicativo lê o campo `details` e mostra a mensagem ao usuário em um `SnackBar`.

### 5.6 Aplicação dos conceitos da disciplina

| Conceito | Como foi aplicado | Arquivo |
|---|---|---|
| **Consumo de API** | `GoalApiService` faz as chamadas HTTP, converte JSON em objetos e trata tempo limite (15 s), falha de conexão e erros da API | [`goal_api.dart`](mobile/lib/services/goal_api.dart) |
| **CRUD** | Criar, listar, editar e excluir metas, além de registrar depósitos e retiradas | [`goal_viewmodel.dart`](mobile/lib/viewmodels/goal_viewmodel.dart) |
| **Abas** | `DefaultTabController` + `TabBar` + `TabBarView` com as abas "Em andamento" e "Concluídas" | [`goal_list_view.dart`](mobile/lib/views/goal_list_view.dart) |
| **Listas** | `ListView` com os cards das metas (com *pull-to-refresh*) e `ListView` com o histórico de movimentações | [`goal_list_view.dart`](mobile/lib/views/goal_list_view.dart), [`goal_details_view.dart`](mobile/lib/views/goal_details_view.dart) |
| **Estado (Provider)** | `ChangeNotifierProvider` em `main.dart`; as Views usam `Consumer`, `context.watch` e `context.read`. Estados de carregamento, salvamento e erro ficam no ViewModel | [`main.dart`](mobile/lib/main.dart) |
| **MVVM** | Separação em `models/`, `views/`, `viewmodels/` e `services/`. A View nunca acessa a API diretamente. O ViewModel depende de uma interface (`GoalApi`), o que permite testá-lo com uma API falsa | [`lib/`](mobile/lib/) |
| **Validação** | `Form` + `TextFormField.validator`: título obrigatório, valor numérico maior que zero, data limite obrigatória e não anterior a hoje. Na API: Bean Validation com mensagens em português | [`add_goal_modal.dart`](mobile/lib/views/add_goal_modal.dart), [`add_deposit_modal.dart`](mobile/lib/views/add_deposit_modal.dart) |

### 5.7 Decisões de projeto

- **Recarregar após cada operação:** depois de criar, editar, movimentar ou excluir, o ViewModel busca a lista novamente na API. Assim, o app sempre mostra o estado calculado pelo servidor, incluindo o status da meta.
- **Bloqueio de envios duplicados:** enquanto uma operação está em andamento (`isSaving`), os botões ficam desabilitados e mostram um indicador de progresso.
- **Confirmação antes de excluir:** a exclusão pede confirmação em um `AlertDialog`, porque também apaga o histórico de movimentações.
- **URL da API configurável:** a URL-base é definida por `--dart-define=API_BASE_URL`, sem alterar o código.

## 6. Resultados

O aplicativo final permite gerenciar metas de economia de ponta a ponta. As capturas a seguir mostram as principais telas.


| Lista de metas (aba "Em andamento") | Aba "Concluídas" | Detalhes e histórico |
|:---:|:---:|:---:|
| <img src="docs/screenshots/01-lista-em-andamento.png" width="230" alt="Lista de metas em andamento"> | <img src="docs/screenshots/02-lista-concluidas.png" width="230" alt="Aba de metas concluídas"> | <img src="docs/screenshots/03-detalhes-historico.png" width="230" alt="Detalhes da meta com histórico"> |
| **Nova meta** | **Validação do formulário** | **Depósito / retirada** |
| <img src="docs/screenshots/04-nova-meta.png" width="230" alt="Formulário de nova meta"> | <img src="docs/screenshots/05-validacao.png" width="230" alt="Mensagens de validação"> | <img src="docs/screenshots/06-movimentacao.png" width="230" alt="Registro de depósito ou retirada"> |
| **Editar meta** | **Confirmar exclusão** | **Erro de conexão** |
| <img src="docs/screenshots/07-editar-meta.png" width="230" alt="Edição de meta"> | <img src="docs/screenshots/08-excluir-meta.png" width="230" alt="Diálogo de confirmação de exclusão"> | <img src="docs/screenshots/09-erro-conexao.png" width="230" alt="Tela de erro de conexão"> |

### 6.1 Funcionalidades entregues

- [x] Listar metas separadas em abas (em andamento e concluídas)
- [x] Resumo do total guardado e da quantidade de metas ativas
- [x] Criar meta com validação dos campos
- [x] Editar meta
- [x] Excluir meta com confirmação
- [x] Registrar depósitos e retiradas
- [x] Ver detalhes da meta com o histórico de movimentações
- [x] Atualizar a lista puxando para baixo (*pull-to-refresh*)
- [x] Mensagens de erro amigáveis e opção "Tentar novamente"

## 7. Testes e validação

Foram escritos testes automatizados para as duas partes do projeto.

| Teste | Tipo | O que verifica |
|---|---|---|
| [`goal_api_test.dart`](mobile/test/goal_api_test.dart) | Unidade | Rotas, verbos HTTP e corpo JSON enviados à API |
| [`goal_model_test.dart`](mobile/test/goal_model_test.dart) | Unidade | Conversão do JSON para `GoalModel` e limite do progresso em 100% |
| [`goal_viewmodel_test.dart`](mobile/test/goal_viewmodel_test.dart) | Unidade | Separação ativas/concluídas, total guardado, notificações do Provider, CRUD e tratamento de erros (com uma API falsa) |
| [`goal_list_view_test.dart`](mobile/test/goal_list_view_test.dart) | Widget | Troca de abas e mensagens de validação do formulário |
| [`GoalServiceTest.java`](src/test/java/com/smartsavings/service/GoalServiceTest.java) | Integração (API) | Depósito e retirada atualizando valor e status; validação do endpoint de criação |

Resultado: o aplicativo passa em `flutter analyze` sem nenhum problema, e os 10 testes do aplicativo passam com `flutter test`.

## 8. Como executar

### 8.1 Pré-requisitos

- JDK 17 ou superior e Maven (ou a IDE IntelliJ)
- Flutter SDK 3.x
- Emulador Android ou dispositivo físico

### 8.2 Executar a API

Na raiz do repositório:

```bash
mvn spring-boot:run
```

A API sobe em `http://localhost:8080`. O console do banco H2 fica disponível em `http://localhost:8080/h2-console` (JDBC URL: `jdbc:h2:mem:smartsavings`, usuário `sa`, sem senha).

> O banco é em memória: os dados são apagados quando a API é reiniciada.

### 8.3 Executar o aplicativo

```bash
cd mobile
flutter pub get
flutter run
```

Por padrão, o app usa `http://10.0.2.2:8080/api`, endereço que o emulador Android usa para acessar o computador. Para outro endereço:

```bash
# Simulador iOS ou desktop
flutter run --dart-define=API_BASE_URL=http://localhost:8080/api

# Dispositivo físico (mesma rede Wi-Fi; use o IP do computador)
flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8080/api
```

### 8.4 Executar os testes

```bash
# Aplicativo
cd mobile
flutter analyze
flutter test

# API (na raiz)
mvn test
```

## 9. Conclusão e trabalhos futuros

O trabalho atingiu os objetivos propostos: o aplicativo consome uma API REST própria e realiza o CRUD completo de metas, aplicando abas, listas, gerenciamento de estado com Provider, arquitetura MVVM e validação em duas camadas. A separação de responsabilidades do MVVM, junto com a interface `GoalApi`, permitiu testar o ViewModel sem a API real. Isso mostra, na prática, o ganho de testabilidade que o padrão promete.

Como trabalhos futuros, propõe-se:

- trocar o banco H2 em memória por um banco persistente (PostgreSQL, por exemplo);
- adicionar autenticação de usuários, para que cada pessoa veja só as próprias metas;
- permitir editar e excluir movimentações individuais;
- enviar notificações quando a data limite de uma meta estiver próxima;
- mostrar gráficos da evolução do valor guardado ao longo do tempo.

## 10. Referências

DART TEAM. **provider**: a wrapper around InheritedWidget to make them easier to use and more reusable. pub.dev, 2025. Disponível em: https://pub.dev/packages/provider. Acesso em: 4 dez. 2026.

FIELDING, Roy Thomas. **Architectural styles and the design of network-based software architectures**. 2000. Tese (Doutorado em Ciência da Computação) – University of California, Irvine, 2000. Disponível em: https://ics.uci.edu/~fielding/pubs/dissertation/top.htm. Acesso em: 4 dez. 2026.

FLUTTER. **Flutter documentation**. Google, 2026. Disponível em: https://docs.flutter.dev. Acesso em: 4 dez. 2026.

FLUTTER. **Guide to app architecture**. Google, 2026. Disponível em: https://docs.flutter.dev/app-architecture. Acesso em: 4 dez. 2026.

FLUTTER. **Simple app state management**. Google, 2026. Disponível em: https://docs.flutter.dev/data-and-backend/state-mgmt/simple. Acesso em: 4 dez. 2026.

GOSSMAN, John. **Introduction to Model/View/ViewModel pattern for building WPF apps**. Microsoft Learn (Tales from the Smart Client), 2005. Disponível em: https://learn.microsoft.com/en-us/archive/blogs/johngossman/introduction-to-modelviewviewmodel-pattern-for-building-wpf-apps. Acesso em: 4 dez. 2026.

SPRING. **Spring Boot reference documentation**. VMware, 2026. Disponível em: https://docs.spring.io/spring-boot/index.html. Acesso em: 4 dez. 2026.
