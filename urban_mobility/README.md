# Urban Mobility

App Flutter de mobilidade urbana com UI estilo Uber e mapa interativo TomTom.

## Visao geral
- UI em pt-BR com arquitetura em camadas (presentation, domain, data).
- Navegacao com abas: Inicio, Atividade, Conta.
- Mapa interativo via TomTom (Android/iOS) com Platform Views.
- Dados mockados para usuario, viagens e promos.

## Requisitos
- Flutter 3.x
- Android: minSdk 26
- iOS: 13.0+

## Configuracao da TomTom API
A chave fica em arquivos separados para facilitar criptografia e evitar commit:

```
secrets/tomtom.properties
secrets/tomtom.xcconfig
```

Edite e coloque sua chave:

```
TOMTOM_API_KEY=PASTE_YOUR_TOMTOM_API_KEY_HERE
```

Observacao:
- A pasta `secrets/` esta no `.gitignore`.
- No Android/iOS, o app agora le a chave e URLs do `secrets/` e expõe ao Dart.
- Para migrar para backend, ajuste `TOMTOM_SEARCH_BASE_URL` e
  `TOMTOM_ROUTING_BASE_URL` em `secrets/` ou via `dart-define`.
- Opcional: `TOMTOM_COUNTRY_SET=BR` e `TOMTOM_LANGUAGE=pt-BR`.

## Como rodar
```
flutter pub get
```

### Android
```
flutter run
```

### iOS
```
cd ios
pod install
cd ..
flutter run
```

## Estrutura principal
```
lib/
  core/           # tema, roteamento
  domain/         # entidades e contratos
  data/           # mocks e repositorios
  presentation/   # UI, controllers, widgets
```

## Observacoes importantes
- O mapa TomTom usa Platform Views nativas (Android/iOS).
- Se o mapa nao aparecer, verifique a chave TomTom e permissao de internet.
- O app solicita permissao de localizacao para centralizar o mapa.
