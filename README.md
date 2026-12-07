# Moto Ride

Aplicativo Flutter para motociclistas: autenticação Google, cadastro da garagem, registro GPS de viagens, histórico, mapas e recursos Premium demonstrativos. O aplicativo se conecta à API serverless em Vercel, Supabase Auth e banco Supabase.

## Documentação

- [Guia completo do aplicativo](docs/APP_GUIDE.md): arquitetura, telas, fluxos, GPS, offline, Premium, permissões e solução de problemas.
- [Checklist de requisitos](CHECKLIST_REQUISITOS.md): situação conhecida dos requisitos e validações que dependem de aparelho/serviços.
- [Termos de uso e privacidade](lib/screens/legal_page.dart): textos exibidos no app. Revise antes de distribuição pública.

## Funcionalidades

- Login Google por Supabase Auth; aceite dos termos antes do primeiro acesso.
- Cadastro/edição/exclusão de motocicletas, com validação de placa, cilindrada, ano, cor e tanque.
- Registro de viagem por GPS com duração, distância, velocidades e caminho no mapa.
- Pausa/retomada, notificação e localização em segundo plano no Android durante viagem ativa.
- Histórico, pesquisa, ordenação, detalhe do percurso e cópias locais de viagem para uso offline.
- Tema claro/escuro, layout de demonstração compacto para smartwatch e paywall comparativo Free/Premium.

> Offline guarda a viagem e seus pontos GPS no aparelho, não os tiles do mapa. O Premium é um entitlement de demonstração administrado pela API; não há cobrança por Google Play/App Store nesta versão.

## Requisitos para desenvolver

- Flutter estável compatível com a restrição Dart em `pubspec.yaml` (projeto gerado e compilado com Flutter 3.47.4 / Dart 3.13.3).
- Android SDK e JDK compatível com o Gradle do projeto (JDK 21 funcionou neste ambiente).
- Supabase configurado, API Vercel publicada e internet para autenticação, sincronização e tiles OpenStreetMap.

## Configuração do cliente

O Flutter recebe estas três configurações por `--dart-define`:

| Nome | Valor | Sigilo |
|---|---|---|
| `SUPABASE_URL` | URL do projeto Supabase | Público |
| `SUPABASE_PUBLISHABLE_KEY` | Chave publishable/anon | Pública; protegida por Auth/RLS |
| `STRAVA_API_URL` | URL base da API Vercel | Público |

Nunca compile `SUPABASE_SERVICE_ROLE_KEY` no aplicativo. Essa chave existe somente na configuração da API na Vercel.

## Executar no Edge (PowerShell)

Na raiz do app:

```powershell
flutter pub get
flutter run -d edge --web-port=3000 --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLISHABLE --dart-define=STRAVA_API_URL=https://SUA-API.vercel.app
```

O GPS de navegador depende da permissão de localização e de um contexto seguro. Em desenvolvimento, `localhost` é permitido; localização do notebook não representa o GPS do celular.

## Executar no Android conectado

```powershell
flutter devices
flutter run -d ID_DO_APARELHO --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLISHABLE --dart-define=STRAVA_API_URL=https://SUA-API.vercel.app
```

No Android, permita localização precisa e, para gravação com tela bloqueada/minimizada, conceda a permissão permanente quando o app orientar. O sistema também pode exigir remover a otimização de bateria. O teste deve ser feito com localização e conectividade ativadas.

## Compilar APK de release

```powershell
flutter build apk --release --no-shrink --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLISHABLE --dart-define=STRAVA_API_URL=https://SUA-API.vercel.app
```

Saída: `build/app/outputs/flutter-apk/app-release.apk`. O build de demonstração usa assinatura de debug. Para entregar atualizações instaláveis por cima da versão anterior ou publicar na Play Store, configure uma chave de assinatura privada e preserve o mesmo certificado.

## Publicar APK como GitHub Release

O workflow `.github/workflows/android-release.yml` compila o APK ao enviar tag `v*`. Configure `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` e `STRAVA_API_URL` em **Settings → Secrets and variables → Actions → Variables** do repositório. Depois de enviar o código:

```powershell
git tag v1.1.0
git push origin v1.1.0
```

O GitHub Actions publica o artefato da compilação. Para produção, use um keystore dedicado armazenado em Secrets, nunca no repositório.

## Banco e API

O app espera as tabelas `usuarios`, `motocicletas` e `viagens`, com migrations correspondentes ao esquema. Aplique as migrations listadas no README do repositório da API antes do deploy. As operações de usuário passam pela API autenticada, que deriva o perfil do access token Supabase.

## Privacidade e limitações conhecidas

- A localização é solicitada ao entrar na configuração de viagem; o traçado só começa ao iniciar a gravação.
- A localização é usada enquanto a viagem está ativa. No Android, uma notificação informa a gravação em segundo plano.
- Viagens offline ficam no armazenamento local deste dispositivo/conta do app; não sincronizam automaticamente após reconexão.
- A qualidade de distância/velocidade varia com aparelho, sinal, ambiente e ruído do GPS.
- A demonstração compacta de smartwatch é uma adaptação visual no telefone; não é um app Wear OS independente.
- Antes de distribuição comercial, implemente cobrança real e reveja os textos legais/políticas de exclusão de conta.
