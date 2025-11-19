# Lumi PDV

Aplicativo móvel em Flutter para microempreendedores, focado em registro rápido de vendas, controle de estoque e visualização de métricas financeiras essenciais em um dashboard intuitivo.

## 📚 Informações Acadêmicas

**Instituição:** Pontifícia Universidade Católica de Campinas (PUC Campinas)  
**Curso:** TI para Negócios Digitais  
**Disciplina:** Desenvolvimento Mobile  
**Ano:** 2025

## 👥 Equipe

- Paulo Carvalho Neto
- Gustavo Schaustz Souza

## 📋 Descrição

O Lumi é um sistema de Ponto de Venda (PDV) móvel desenvolvido para microempreendedores individuais (MEIs) e pequenos comerciantes. O aplicativo transforma o smartphone ou tablet em um terminal de vendas completo, permitindo:

- Registro rápido de vendas
- Controle automático de estoque
- Visualização de métricas financeiras
- Operação offline
- Leitura de código de barras

## 🚀 Funcionalidades Principais

### Módulo PDV (Vendas)
- Busca e adição de produtos à venda
- Cálculo automático de total
- Suporte a múltiplas formas de pagamento (Dinheiro, Cartão, PIX)
- Cálculo automático de troco

### Módulo Produtos
- Cadastro e edição de produtos
- Controle de estoque e estoque mínimo
- Busca de produtos
- Alertas de estoque baixo

### Dashboard
- Vendas do mês atual
- Gráfico de vendas dos últimos 7 dias
- Alertas de estoque baixo

### Autenticação
- Login e cadastro de usuários
- Segurança com hash de senha

## 🛠️ Tecnologias

- **Framework:** Flutter (Dart)
- **Gerenciamento de Estado:** Riverpod
- **Banco de Dados Local:** Hive (modo offline)
- **UI:** Material Design 3

## 📦 Instalação

1. Clone o repositório:
```bash
git clone git@github.com:douglashsabreu/lumi_pdv__mobile_2025.git
cd lumi_pdv__mobile_2025/lumi_pdv
```

2. Instale as dependências:
```bash
flutter pub get
```

3. Execute o aplicativo:
```bash
flutter run
```

## 📱 Requisitos

- Flutter SDK 3.8.1 ou superior
- Dart SDK 3.8.1 ou superior
- Android Studio / Xcode (para desenvolvimento nativo)

## 📄 Licença

Este projeto está licenciado sob a Licença MIT - veja o arquivo [LICENSE](LICENSE) para mais detalhes.

## 🎯 Objetivo do Projeto

Este projeto foi desenvolvido como base para a disciplina de Desenvolvimento Mobile. Os alunos devem aprimorar e expandir as funcionalidades conforme os requisitos da especificação do produto.

## 📝 Estrutura do Projeto

```
lib/
├── domain/           # Modelos e interfaces de domínio
│   ├── models/       # Entidades do negócio
│   └── repositories/ # Interfaces dos repositórios
├── data/             # Camada de dados
│   └── repositories/ # Implementações com Hive
└── presentation/     # Camada de apresentação
    ├── pages/        # Telas do aplicativo
    └── providers/    # Providers Riverpod
```

## 🔄 Próximos Passos

Funcionalidades sugeridas para implementação:

- [ ] Leitor de código de barras completo
- [ ] Aplicação de descontos (percentual e valor fixo)
- [ ] Exportação de relatórios em PDF/CSV
- [ ] Histórico detalhado de vendas
- [ ] Sincronização com servidor (quando online)
- [ ] Melhorias na UI/UX

## 📧 Contato

Para dúvidas sobre o projeto, entre em contato com o professor da disciplina.

---

**Desenvolvido para a disciplina de Desenvolvimento Mobile - PUC Campinas 2025**
