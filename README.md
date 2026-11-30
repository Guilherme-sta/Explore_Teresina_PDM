# Explore Teresina

Guia turístico em Flutter para Android e Web. O Firebase Authentication gerencia as contas. O Firestore fornece os locais e salva os favoritos por usuário. Os créditos das fotos estão em [assets/images/locais/CREDITOS.md](assets/images/locais/CREDITOS.md).

## Configuração

Use uma versão do Flutter com Dart compatível com o `pubspec.yaml`. Execute `flutter pub get`. Para utilizar outro projeto Firebase, configure-o com FlutterFire, habilite e-mail/senha e Google no Authentication e publique as regras do Firestore. Para o Google no Android, registre a impressão SHA do certificado usado na instalação. No Web, configure os domínios autorizados do Firebase Authentication.

### Google Maps no Android

Habilite o Maps SDK for Android e configure `MAPS_API_KEY` em `android/local.properties`. Restrinja a chave ao nome do pacote e à impressão SHA-1 do certificado. O arquivo é local.

```properties
MAPS_API_KEY=sua_chave_android
```

### Google Maps no Web

Habilite a Maps JavaScript API e restrinja a chave aos domínios de publicação e desenvolvimento. No PowerShell:

```powershell
$env:GOOGLE_MAPS_WEB_API_KEY = 'sua_chave_web'
flutter build web
./tool/configure_web_maps.ps1
```

Sirva `build/web` por HTTP em localhost para testes ou HTTPS em produção. O script configura o carregamento da API no artefato compilado. A chave Web é pública no navegador e deve ter restrições de origem. Sem a chave, execute simplesmente `flutter build web`. O app exibe um aviso de indisponibilidade no mapa.

## Verificações

```sh
flutter analyze
flutter test
flutter build apk
flutter build web
```
