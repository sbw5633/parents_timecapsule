/// iOS / Android에서 소셜 로그인을 사용하기 위한 설정 예시입니다.
///
/// 실제 프로젝트에서는 각 플랫폼의 설정 파일(Info.plist, AndroidManifest.xml 등)에
/// 아래 내용을 참고하여 직접 추가해 주세요.

// ---------------------------------------------------------------------------
// iOS: Info.plist 설정 예시 (Google / Kakao URL Scheme)
// ---------------------------------------------------------------------------

/*
<key>CFBundleURLTypes</key>
<array>
  <!-- Google Sign-In용 URL 스킴 -->
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <!-- GoogleService-Info.plist에 있는 REVERSED_CLIENT_ID 값 입력 -->
      <string>com.googleusercontent.apps.XXXXXXXXXXXXXXXXXXXX</string>
    </array>
  </dict>

  <!-- Kakao 로그인용 URL 스킴 -->
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <!-- 카카오 네이티브 앱 키 앞에 'kakao' 접두사를 붙인 값 -->
      <!-- 예: kakao613cc2d44596d05f91976837965da96d -->
      <string>kakaoYOUR_NATIVE_APP_KEY</string>
    </array>
  </dict>
</array>
*/

// ---------------------------------------------------------------------------
// Android: AndroidManifest.xml 설정 예시 (Kakao 핸들러 액티비티)
// ---------------------------------------------------------------------------

/*
<!-- Kakao 로그인용 리다이렉트 Activity -->
<activity
    android:name="com.kakao.sdk.auth.AuthCodeHandlerActivity"
    android:launchMode="singleTask"
    android:exported="true">
    <intent-filter>
        <action android:name="android.intent.action.VIEW" />

        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />

        <!-- 카카오 네이티브 앱 키 앞에 'kakao' 접두사를 붙인 값 -->
        <!-- 예: kakao613cc2d44596d05f91976837965da96d -->
        <data android:host="oauth"
              android:scheme="kakaoYOUR_NATIVE_APP_KEY" />
    </intent-filter>
</activity>
*/

// ---------------------------------------------------------------------------
// Android: android/app/build.gradle signingConfigs 예시
// ---------------------------------------------------------------------------

/*
android {
    ...

    signingConfigs {
        release {
            // 실제 프로젝트에서는 keystore 파일과 비밀번호를
            // 안전한 방법으로 관리해야 합니다.
            storeFile file("../keystore/parents_timecapsule.jks")
            storePassword System.getenv("KEYSTORE_PASSWORD")
            keyAlias "parents_timecapsule"
            keyPassword System.getenv("KEY_PASSWORD")
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled false
            shrinkResources false
        }
    }
}
*/

