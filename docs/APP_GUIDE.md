# Guia do Moto Ride

## 1. Visão geral

O Moto Ride é um aplicativo Flutter com foco em Android. O cliente mantém a interface, captura localização durante uma viagem e envia operações autenticadas à API. A API, implantada como funções serverless na Vercel, valida o token Supabase e acessa o banco Supabase. Os mapas usam tiles do OpenStreetMap.

```text
Flutter (Android / Web)
  ├─ Supabase Auth: login Google e access token
  ├─ API Vercel: perfil, motos, viagens e recursos Premium
  │    └─ Supabase: usuarios, motocicletas, viagens
  ├─ Hive local: preferências e viagens marcadas para offline
  └─ GPS / flutter_map / tiles OpenStreetMap
```

## 2. Organização do código

| Caminho | Responsabilidade |
|---|---|
| `lib/main.dart` | Inicialização do Hive/Supabase, temas, navegação raiz e orientação vertical. |
| `lib/auth/` | Gate de sessão e login OAuth Google. |
| `lib/screens/home_page.dart` | Painel, garagem resumida, métricas e início da viagem. |
| `lib/screens/active_ride_page.dart` | Permissões, mapa GPS, gravação, pausa, segundo plano e finalização. |
| `lib/screens/routes_page.dart` | Histórico, filtro/ordenação, armazenamento offline e ações de viagem. |
| `lib/screens/route_detail_page.dart` | Métricas, mapa e pontos GPS de uma viagem. |
| `lib/screens/bikes_page.dart` | Cadastro, edição, validação e exclusão de motos. |
| `lib/screens/profile_page.dart` | Perfil, tema, Premium demonstrativo, smartwatch e documentos legais. |
| `lib/screens/legal_page.dart` | Texto de Termos de Uso e Política de Privacidade. |
| `lib/screens/terms_acceptance_gate.dart` | Leitura e aceite obrigatório antes do login. |
| `lib/services/strava_api.dart` | Cliente HTTP autenticado para API Vercel. |
| `lib/services/app_preferences.dart` | Preferências Hive de tema, relógio e versão aceita dos termos. |
| `lib/services/offline_route_store.dart` | Armazenamento local de cópias de viagem e pontos GPS. |
| `android/app/src/main/AndroidManifest.xml` | Permissões de localização/serviço foreground e deep link OAuth. |
| `.github/workflows/android-release.yml` | Build e publicação automatizada do APK por tag. |

## 3. Inicialização, login e aceite dos termos

1. `main()` inicializa Flutter, Hive e preferências locais.
2. Supabase é inicializado com URL e publishable key informadas por `--dart-define`.
3. `TermsAcceptanceGate` é mostrado antes do `AuthGate` enquanto não houver aceite da versão atual.
4. O usuário rola o documento até o final, marca a caixa de aceite e confirma.
5. O aceite da versão é persistido localmente no Hive. Atualizar `termsVersion` em `AppPreferences` força uma nova leitura/aceite naquele aparelho.
6. Supabase Auth executa o OAuth Google. A API recebe o access token como Bearer e procura/cria/vincula a linha do usuário.

O aceite persiste por instalação/aparelho, não é uma prova sincronizada pelo servidor. Limpar dados/reinstalar pode mostrar novamente os termos. Uma nova conta criada no mesmo aparelho não vê novamente os termos enquanto a versão continuar igual.

## 4. Viagens e GPS

1. Ao abrir a configuração de viagem, o app verifica serviços e pede permissão de localização em primeiro plano; o mapa é centralizado na posição atual quando disponível.
2. O usuário informa título e seleciona uma moto.
3. Ao iniciar, o app pede autorização de localização em segundo plano no Android quando necessária e cria a notificação persistente do serviço de localização.
4. O stream usa alta precisão e amostras filtradas por distância. O app ignora leituras de baixa qualidade/ruído segundo os limites implementados no código.
5. Pausar interrompe a coleta e o cronômetro ativo; retomar subscreve novamente o GPS.
6. Finalizar pede confirmação, calcula métricas e envia viagem/pontos GPS ao endpoint `POST /api/viagens`.

Métricas incluem distância acumulada, duração, tempo em movimento/parado e velocidades. São estimativas do GPS, não dados certificados. No Android, conceda localização precisa, permissão permanente quando solicitada e remova restrição agressiva de bateria caso o fabricante interrompa o serviço. A viagem não é recuperada automaticamente se o Android encerrar o processo antes de salvar.

## 5. Motos e consumo

Modelo e cilindrada são obrigatórios. Placa, ano, cor e capacidade do tanque são opcionais. A placa aceita formatos antigos (`ABC1234`) e Mercosul (`ABC1D23`).

Consumo km/L é Premium. Para usuário Premium, o formulário exige valor válido ou a opção “Não sei”; ao marcar desconhecido, o campo desaparece. Sem valor conhecido não há estimativa de combustível. O servidor também aplica a regra e não confia apenas no cliente.

Fórmula de combustível estimado:

```text
litros estimados = distância da viagem em km ÷ consumo informado em km/L
```

O resultado é estimativa e não medição de combustível abastecido.

## 6. Histórico e uso offline

O usuário Premium pode salvar uma cópia local de uma viagem. Essa cópia contém os dados/métricas e pontos GPS no Hive, identificada por usuário. O histórico pode abrir as viagens guardadas quando a API não está acessível.

Limitações: o app não baixa nem armazena tiles do mapa; mapa base exige rede. Dados locais não são cópia de segurança nem sincronização bidirecional. Excluir cópia offline remove o cache local e não apaga o registro remoto.

## 7. Free e Premium

O paywall compara funcionalidades. O Premium atual é uma demonstração de R$ 0,00, liberada pela API a contas autorizadas; não há compra, renovação nem cobrança Google Play/App Store. A API protege dados de consumo/combustível e endpoints Premium pelo estado `usuarios.premium`.

Recursos Premium implementados incluem consumo km/L, estimativa de combustível, cópias offline e resumo de desempenho quando o endpoint estiver implantado. Não prometa disponibilidade comercial enquanto cobrança real/verificação de entitlement não forem implementadas.

## 8. Tema e smartwatch

O tema claro/escuro é preferência local. Cores de cartões devem vir de `Theme.of(context).colorScheme` para manter contraste nos dois modos; laranja e verde são cores de destaque do produto.

A opção smartwatch é um layout compacto/simulação de resolução no próprio app. A tela permite iniciar viagem, visualizar mapa compacto e controlar pausa/retomada/finalização. Isso não instala um aplicativo Wear OS e depende do GPS/permissões do telefone.

## 9. Configuração e comandos

### Edge

```powershell
flutter pub get
flutter run -d edge --web-port=3000 --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLICABLE --dart-define=STRAVA_API_URL=https://SUA-API.vercel.app
```

### Android conectado

```powershell
flutter devices
flutter run -d ID_DO_APARELHO --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLICABLE --dart-define=STRAVA_API_URL=https://SUA-API.vercel.app
```

### APK release

```powershell
flutter build apk --release --no-shrink --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLICABLE --dart-define=STRAVA_API_URL=https://SUA-API.vercel.app
```

Saída em `build/app/outputs/flutter-apk/app-release.apk`.

## 10. Dados, implantação e resolução de problemas

As migrations são mantidas no repositório da API em `supabase/migrations`. Aplique-as no Supabase antes de publicar o código que depende das colunas. Configure variáveis server-side na Vercel e faça deploy após alterações da API. Consulte o README da API para lista de endpoints/migrations.

| Sintoma | Verificações |
|---|---|
| API retorna 500 ou coluna ausente | Ver se migrations foram aplicadas e deployment Vercel é o atual. Conferir logs da Function. |
| Falha ao resolver host | Testar internet/DNS do aparelho; Wi-Fi no notebook não significa conexão do celular. |
| Login volta à tela sem autenticar | Redirect URLs do Supabase, deep link Android e logs de OAuth; executar o app com variáveis corretas. |
| GPS fica em 0 km | Sair para área aberta, habilitar localização precisa, aguardar fix GPS e conferir precisão/tempo do stream. Trajetos muito curtos podem ficar abaixo dos filtros de ruído. |
| GPS para em segundo plano | Ver permissões Always/background, notificação, otimização de bateria do fabricante e se a viagem foi iniciada antes de minimizar. |
| Viagem não salva | Ver token/session, conectividade, ownership da moto e deployment/migrations da API. Uma resposta 500 deve ser conferida nos logs server-side sem compartilhar tokens. |
| Tiles do mapa vazios offline | Esperado: o app não baixa tiles; apenas cópia da viagem e pontos fica local. |

## 11. Privacidade e revisão pré-distribuição

O app manipula identificador Google, nome, e-mail, foto opcional, motos, horários, métricas e coordenadas GPS. Dados de viagem sincronizados são enviados à API/Supabase; tiles OSM são requisitados pela rede. O texto legal descreve os recursos conhecidos, mas requer revisão do responsável pelo projeto/assessor jurídico para distribuição pública. A exclusão de conta/dados ainda deve ser definida e implementada antes de um lançamento comercial.
