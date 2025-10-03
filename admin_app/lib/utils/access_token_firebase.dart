
import 'package:googleapis_auth/auth_io.dart';

class AccessTokenFirebase{
  static String firebaseMessagingScope="https://www.googleapis.com/auth/firebase.messaging";

  Future<String> getAccessToken() async{
    final client=await clientViaServiceAccount(ServiceAccountCredentials.fromJson(
        {
          "type": "service_account",
          "project_id": "night-watch-app-1d9bd",
          "private_key_id": "de01735fe1f28d2b442c7a86adbd05e9f276b5da",
          "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQD7IL7DpWzr5jfi\nuklDlo69igMXEusfh7KuUI+H/ceC25kFXNMcGunQtRHl3c4nS00T0xF7p/5PXS/1\niQw6z+mWG0r8DPsgPxSz3LaozJaOrKe1VCErl1zYtSBGy6f14f1aQwyclBM7hLxr\nFufy2d6Ed7j4HsdE9do2t5RNtVyysb0F5ZdYL2fElRXMlVhCyp5Z/c9uiJQL8TFE\nCA7M6jMbuCvQBSKQ1qKEEu8ENqda3EjH+yfyu8iSMhKFGolM4Aker+MIuVt7dyNq\nzSdaPfiftoa2uATryahTuhVE4vjfo3Sm5bG9OejDG7GiStBMEkiAcKhdKydUuYoX\nkBIRj2WxAgMBAAECggEAFELKkU9d79RlquG7unvBrXIemLR6itMwa9btFZw4hgrA\nmEmqcKiNN7z8Ii8YjFwLbm+HiBIANxf+IBG8Dlyq7GTsUlSbyDi+q1pB1HGZLg6p\nAzyz5mfyYjuOzJduyCxA/BDPyiw6NwGZEAzLjvDb/pUIM+CL1Dj/r411JiXdQj9i\n5lj/BKjPgst3eRzIzUV+AzDaXT5bCaSWFBK51qk+YH7z0S17sLpSK9z68RfFrJQz\nyQoPB2HPNAzquRrCzq2CbcN/cIRsgWrUYYWGTurqH0FEimY6VekOjz7SVR8+Jt9D\n5l52iN+iP8msXSVZPfNUWBhRQj3BuZLj+tnfLL354QKBgQD+Af/7Mg9Wv8bPwNeY\nHNb8Sm1x3dFfAAy4dBCOjEZ4bowPuvCfqFljMZV1QcfHNil/svi6/zMk6bTE4mmy\n1owzsuXxh39EFiAkUxarBoAep3Vdzicy8xuIUbZGO9R9zx3o0cUuJ0zqeyhU4s1m\n84VTHaqXAdd+1LV5CIOOPMvumQKBgQD9GPaDf2N6RS0PL8ZGpTkrQ1n3pRBgQgQB\nGI1N+lXf0v5XYr/KJGdR205/TLL1uEz/S99YR89MZRzYXui200VgVncRxfv/JagO\nAxFlI3v0ir4hr7ZUzyT2t/GsUuMu+R3TaMEXMKGUTVQdTrfztF5Fa9gJiOK0g/TJ\n7ILd51kW2QKBgQCNoRPYPltrJVd3c7FCsaH13pIT0XjynZZ6Ks0ojnKkqA8UnkmY\n3EerFXSeguUf4MVW3LXvnmgoBt+ygAQroZFfKjsoZ0LA9g1J88JJ7j/1162Ldm1I\n7WDGq7kUhDvBQoEM1ho519P9Ulp0qlmZM+N9Kqd5t58uqu/c4rBn2OJk0QKBgQCd\nlMFHNjVVl2RqpDArJAvoJ9MIITmE9RVRKVwxRL/az5+UAOOwk+HQUV8aW0LBQrKN\n8Utpx6wFwJ6pCM6Tpg734F3aLw6q2WM89iQKeIFgzFF8384CF8bH5dcOl7zjLi+n\nxP0T1y+DCnJonO5jSdW4G2Ey7otYISBz6FHCn5wUYQKBgCMGMuhm7zGh4ktDrQrZ\n9J2xXHctRQQ9KnpDCMPWlfs8/KfdGI33nj8j2G32H5PEe3C8ckxWNJnebyhaY5zR\ni6ebmg8VRoNIhwIhSfqK3/OG3aY8I92+/642E0u6cWe6igCNY3AJFkJPS+3yBkcr\ncudArB9FGtnUrWIi8S27fg/G\n-----END PRIVATE KEY-----\n",
          "client_email": "firebase-adminsdk-fbsvc@night-watch-app-1d9bd.iam.gserviceaccount.com",
          "client_id": "112692747035203625888",
          "auth_uri": "https://accounts.google.com/o/oauth2/auth",
          "token_uri": "https://oauth2.googleapis.com/token",
          "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
          "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40night-watch-app-1d9bd.iam.gserviceaccount.com",
          "universe_domain": "googleapis.com"
        }
    ), [firebaseMessagingScope]);
    final accessToken=client.credentials.accessToken.data;
    return accessToken;
  }
}