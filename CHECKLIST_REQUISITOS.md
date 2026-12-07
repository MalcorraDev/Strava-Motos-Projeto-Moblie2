# Checklist de requisitos - Strava Motos

Fonte: `Requisitos Funcionais e Não Funcionais.pdf`, versão 1.0. Este checklist registra o estado do código disponível nesta cópia do projeto. Itens que dependem de publicação, execução em Android ou credenciais de serviços externos não são considerados concluídos apenas por existirem no código.

## Requisitos funcionais

| ID | Requisito resumido | Estado | Evidência / próxima ação |
|---|---|---|---|
| RF01 | Persistir dados necessários no dispositivo conforme as funções disponíveis | Parcial | Dados principais ficam no Supabase; viagens marcadas para offline também são guardadas localmente por conta. Motos/perfil e viagens comuns ainda não têm cache local completo. |
| RF02 | Entrar com conta Google | Parcial | OAuth web funciona; deep link `com.example.stravamotos://login-callback/` registrado no Android/iOS e usado pelo app. Adicionar URL à allowlist do Supabase e validar o retorno OAuth nos aparelhos. |
| RF03 | Iniciar, pausar, retomar e finalizar viagem | Parcial | Fluxo e GPS em primeiro plano estão no app; requer publicar API/migration e validar no telefone. |
| RF04 | Cadastrar uma ou mais motos com modelo, cilindrada e consumo | Parcial | Modelo, cilindrada, placa, ano, cor e tanque têm CRUD e validação; consumo km/L foi restringido ao Premium. Aplicar migration de detalhes da moto e publicar API. |
| RF05 | Registrar localização por GPS durante o percurso | Parcial | Coleta em primeiro plano implementada; teste Android e migration `pontos_gps` pendentes. |
| RF06 | Detectar períodos em movimento e parado | Parcial | Soma deslocamentos acima do limite de ruído; tempo em movimento só acumula a partir de 2,5 km/h. Calibrar em teste real, especialmente em viagens curtas. |
| RF07 | Exibir localização em tempo real no mapa | Parcial | Ao abrir a configuração da viagem o app solicita localização, centraliza no aparelho e mostra ponto azul com halo de precisão; fixes acima de 35 m são ignorados no marcador e métricas. Validar em Android físico. |
| RF08 | Continuar rastreando com app minimizado ou tela bloqueada | Parcial | Stream Android usa serviço de localização em primeiro plano com notificação persistente; permissões foreground/background e tipo `location` estão declarados. Validar em aparelho; se o Android encerrar o processo, a sessão em memória ainda não é recuperada. |
| RF09 | Exibir mapa do percurso depois de finalizar | Parcial | Detalhes agora desenham os pontos salvos; depende da migration e publicação da API. |
| RF10 | Calcular e mostrar distância | Parcial | Soma de segmentos GPS implementada; validar precisão com celular. |
| RF11 | Mostrar duração total, em movimento e parado | Parcial | Duração ativa e estimativa por amostras GPS implementadas; validar pausas, paradas longas e gaps do sinal. |
| RF12 | Calcular velocidade média | Parcial | Distância dividida pela duração ativa; validar no Android. |
| RF13 | Mostrar velocidade máxima | Parcial | Maior velocidade calculada dos segmentos GPS; validar e calibrar no Android. |
| RF14 | Consultar histórico de viagens | Implementado | Histórico carregado pela API, com edição e exclusão. |
| RF15 | Ver detalhe com mapa, distância, duração e velocidades | Parcial | Tela de detalhes e mapa implementados; viagens antigas sem pontos mostram estado vazio. |
| RF16 | Excluir atividades | Implementado | Exclusão de viagens pela API autenticada. |
| RF17 | Editar motos | Implementado | Formulário e atualização existentes. |
| RF18 | Contratar plano Premium | Parcial | Bloqueios Free/Premium e entitlement de teste com e-mail autorizado implementados; cobrança e confirmação de pagamento ainda precisam de RevenueCat/lojas. |
| RF19 | Usuário Premium baixar e salvar corridas offline | Parcial | Salva localmente a viagem e pontos GPS por conta, acessível sem rede e restrito a Premium para novos downloads. Não baixa tiles/mapa base; billing ainda não é comprovado por loja. |
| RF20 | Abrir corridas já salvas offline, com bloqueio para novas cópias no plano gratuito | Parcial | Histórico cai para as rotas salvas localmente sem conexão e abre um traçado offline. O mapa de ruas/tiles não é baixado; a validação de assinatura ainda depende do provedor. |
| RF21 | Restringir funções Premium a assinaturas ativas | Parcial | API bloqueia gravação/consulta de consumo e estimativa para contas Free; offline também é limitado no app. A ativação é administrativa via banco até integrar provedor de cobrança. |

## Requisitos não funcionais

| ID | Requisito resumido | Estado | Evidência / próxima ação |
|---|---|---|---|
| RNF01 | Atualização GPS sem atraso significativo | Parcial | Stream configurado para alta precisão e filtro de 5 m; medir em aparelho real. |
| RNF02 | Disponibilidade quando dispositivo e serviços estiverem disponíveis | Parcial | App depende de Supabase, API Vercel e tiles OSM; validar erros/reconexão. |
| RNF03 | Privacidade de dados pessoais e de localização | Parcial | API deriva o perfil do token e filtra registros por usuário; publicar e revisar políticas do banco. |
| RNF04 | Autenticação e armazenamento seguros | Parcial | OAuth e token Bearer implementados; manter chave secreta somente na Vercel e validar Android. |
| RNF05 | Fluxo simples e intuitivo | Parcial | Início, rotas, garagem, perfil e detalhes receberam hierarquia visual e ações mais claras; falta revisão visual no telefone. |
| RNF06 | Compatibilidade com Android usando Flutter | Parcial | Projeto Flutter e permissões Android presentes; falta executar em Android Studio/telefone. Também há arquivos iOS, mas ainda não houve build em Xcode. |
| RNF07 | Usar a melhor precisão disponível no aparelho | Parcial | `bestForNavigation` e filtro de precisão aplicados; conferir comportamento em GPS real. |
| RNF08 | Arquitetura organizada e modular | Parcial | App e API separados; serviço de rastreamento ainda deve sair da tela para módulo próprio. |
| RNF09 | Integridade e isolamento dos dados | Parcial | Rotas e motos são associadas ao perfil autenticado; aplicar migrations e revisar todas as policies. |
| RNF10 | Reduzir consumo de bateria e recursos | Parcial | Coleta usa filtro de distância e não habilita wake lock; medir bateria em aparelho, inclusive com tela bloqueada. |
| RNF11 | Manter registro em segundo plano no Android | Parcial | Serviço foreground e notificação configurados com Geolocator; conceder permissão "Permitir o tempo todo" e validar em Android. |
| RNF12 | Funcionar offline após disponibilizar dados | Parcial | Rotas explicitamente salvas podem ser abertas sem rede, com traçado GPS; mapa de ruas, perfil, motos e rotas não baixadas dependem de conexão. |

## Próximos passos recomendados

### Recursos adicionais solicitados

| Recurso | Estado | Evidência / próxima ação |
|---|---|---|
| Nome do perfil vindo do Google | Implementado no app; sincronização do banco depende do deploy da API | O app usa `full_name`/`name` dos metadados Google quando o nome salvo ainda é o placeholder. A API atualiza `usuarios.nome` ao carregar o perfil. |
| Modo escuro | Implementado | Alternância no Perfil; preferência persistida localmente no dispositivo. |
| Prévia de smartwatch | Implementado | No Perfil, abre uma janela quadrada de 320 × 320 com a navegação compactada; o botão externo retorna ao layout normal. |
| GPS ao entrar em Configurar viagem | Implementado; teste físico pendente | Confere/solicita a permissão em primeiro plano ao abrir a tela e centra o mapa em uma posição atual, com marcador e círculo de precisão. O Android mantém a gravação por serviço foreground/notificação persistente após Iniciar; sistema pode encerrar o processo. |
| Dados adicionais da moto | Implementado no app/API; migration pendente | Placa (padrão antigo/Mercosul), ano, cor e capacidade do tanque são opcionais e validados nos dois lados. |
| Cadastro de viagens (POST) | Implementado no app/API; smoke test autenticado pendente | POST `/api/viagens` grava métricas, datas, moto e pontos GPS; valida moto, datas e pontos. Confirmar com usuário autenticado após publicar a API. |
| Consumo médio e combustível Premium | Implementado no app/API; billing pendente | Litros estimados = distância em km ÷ consumo km/L cadastrado na moto; validação Free/Premium no servidor. Requer migration `202611060003_fuel_estimate.sql` e perfil `premium=true`. |
| Estimativa de combustível por viagem | Implementado no app/API; migração anterior pendente | Ao salvar, calcula distância ÷ consumo km/L cadastrado na moto, confirma e mostra no detalhe para Premium. É uma estimativa, não leitura do combustível real. |

1. Aplicar no Supabase as migrations `202611060001_auth_user_mapping.sql`, `202611060002_track_points.sql`, `202611060003_fuel_estimate.sql` e `202611110001_motorcycle_details.sql`.
2. Adicionar `com.example.stravamotos://login-callback/` à lista de Redirect URLs do Supabase Auth.
3. Publicar na Vercel a versão atualizada da API, incluindo validação de motos/viagens e bloqueio Premium no servidor.
4. Validar no Android o login, rastreamento, pausa/parada, notificação, permissão Always e mapa; depois tratar recuperação caso o sistema encerre o processo.
5. Definir e integrar cobrança (Google Play/App Store) com entitlement verificado no servidor; hoje o app só lê `usuarios.premium`.
6. Se o requisito pedir ruas e lugares sem rede, escolher provedor de tiles com licença e cache offline; a cópia atual salva os pontos e mostra o traçado sem o mapa base.
7. Para instalar em iPhone, preparar assinatura iOS e fazer build/distribuição em macOS com Xcode; trocar o Bundle ID genérico `com.example.stravaMotos` por um identificador exclusivo antes de publicar.

## Auditoria da apresentação — 16/11/2026

A apresentação descreve o estado anterior do projeto. A tabela dos slides 8–11 não deve ser usada como estado atual: várias linhas marcadas como pendentes já têm implementação no código. A auditoria abaixo diferencia código presente de validação operacional.

| Requisito da apresentação | Estado nesta cópia | O que falta para considerar validado |
|---|---|---|
| RF01 — Persistência local | Parcial | Cópias de viagens Premium ficam no dispositivo; o restante dos dados e o mapa-base ainda dependem de rede. |
| RF02 — Login Google | Implementado no código | Validar ida e retorno OAuth em instalação release Android e manter redirect URI do Supabase correto. |
| RF03 — Iniciar, pausar, retomar e finalizar | Implementado no código | Testar o ciclo completo no aparelho, inclusive fechar/reabrir o app. Uma sessão interrompida por encerramento forçado do processo não é restaurada automaticamente. |
| RF04 / RF17 — Cadastro e edição de motos | Implementado no app/API | Confirmar migration `202611110001_motorcycle_details.sql` no Supabase e fazer smoke test autenticado após publicar a API. |
| RF05–RF08 — GPS, movimento, mapa e segundo plano | Implementado no código Android | Testar com internet/GPS ligados, conceder permissões, minimizar/bloquear tela e confirmar continuidade e precisão. Android pode exigir liberar bateria para o app. |
| RF09–RF13 — Traçado e métricas da viagem | Implementado no código | Calibrar distância, tempos e velocidades em viagem real; o ruído e a qualidade do sinal GPS afetam os valores. |
| RF14–RF16 — Histórico, detalhes e exclusão | Implementado no app/API | Fazer smoke test autenticado na API publicada; registros antigos sem pontos GPS não exibem traçado histórico. |
| RF18 — Contratar Premium | Parcial | O Premium de R$ 0 é um entitlement controlado por allowlist da Vercel para demonstração, não uma assinatura paga. Cobrança Google Play/App Store ainda não foi integrada. |
| RF19–RF21 — Offline e bloqueio Premium | Parcial | Viagens e pontos já baixados podem ser abertos sem rede; não há download de mapa-base/tiles. Cobrança e validade comercial da assinatura ainda não são verificadas por loja. |
| RNF01, RNF05–RNF07, RNF10–RNF11 — desempenho, usabilidade, Android, precisão, bateria e segundo plano | Código pronto; validação pendente | Build release concluiu. Medir em aparelhos reais a precisão, compatibilidade, consumo de bateria e continuidade com tela bloqueada. |
| RNF02–RNF04, RNF08–RNF09, RNF12 — disponibilidade, privacidade, segurança, manutenção, integridade e offline | Parcial | Revisar policies/RLS e migrations do Supabase, testar isolamento com duas contas e testar falhas de rede. O cache offline não substitui política de backup nem mantém todas as telas disponíveis. |

### Recurso Premium adicional

O perfil agora tem um relatório dos últimos seis meses com distância, quantidade de viagens, velocidade média em movimento, combustível estimado e distância por mês. A consulta tem autenticação e bloqueio Premium na API. Para disponibilizá-lo ao usuário, publicar `api/premium/summary.js` no repositório da API e redeployar na Vercel; sem esse endpoint, o restante do perfil continua acessível, mas o cartão do relatório não aparece.

## Feedback do professor — 30/11/2026

| Pedido | Estado no código | Observação |
|---|---|---|
| Relógio com tela única, métricas e pausa/retomada | Implementado | A prévia quadrada mostra duração, distância, velocidade e alterna pausa/retomada. Na tela de viagem ativa, o botão de relógio abre o layout compacto ligado ao GPS real e mantém a ação de finalizar. |
| Termos de uso e privacidade | Implementado no app | Acessíveis pelo Perfil. Os textos refletem o estado atual e indicam itens ainda ausentes (exclusão de conta); revisão jurídica é necessária antes de distribuição pública. |
| README no GitHub | Preparado | README agora documenta execução, build, recursos e publicação. O checkout atual não possui remote configurado; as alterações precisam ser sincronizadas com o repositório oficial pelo proprietário. |
| Paywall Premium | Implementado em modo de demonstração | Explica benefícios, R$ 0,00 e que não há cobrança via loja. Ativação ainda depende da allowlist/endpoint de teste; não é pagamento real. |
| Marcador de viagem offline | Implementado | Viagens salvas localmente exibem etiqueta OFFLINE na lista. O mapa-base continua exigindo tiles/conexão. |
| Design do cadastro de moto | Polido | Formulário agora tem cabeçalho visual, seções e hierarquia; mantém validações e campos existentes. |
| Release do APK no GitHub | Preparado | Workflow `.github/workflows/android-release.yml` publica uma Release ao enviar tag `v*`; requer configurar variáveis de Actions. Para atualizações assinadas e Play Store, falta keystore privado persistente. |
| Remover botões sem utilidade | Revisado | Removido botão duplicado de cadastro no estado vazio da garagem; mantidas ações funcionais de sincronização, edição, exclusão e retorno de resolução. |
