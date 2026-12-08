package cloud.amarcord.app

import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.ext.SdkExtensions
import cloud.amarcord.app.background.BackgroundEngineLock
import cloud.amarcord.app.background.BackgroundWorkerApiImpl
import cloud.amarcord.app.background.BackgroundWorkerFgHostApi
import cloud.amarcord.app.background.BackgroundWorkerLockApi
import cloud.amarcord.app.connectivity.ConnectivityApi
import cloud.amarcord.app.connectivity.ConnectivityApiImpl
import cloud.amarcord.app.core.HttpClientManager
import cloud.amarcord.app.core.ImmichPlugin
import cloud.amarcord.app.core.NetworkApiPlugin
import me.albemala.native_video_player.NativeVideoPlayerPlugin
import cloud.amarcord.app.images.LocalImageApi
import cloud.amarcord.app.images.LocalImagesImpl
import cloud.amarcord.app.images.RemoteImageApi
import cloud.amarcord.app.images.RemoteImagesImpl
import cloud.amarcord.app.passkey.PasskeyPlugin
import cloud.amarcord.app.permission.PermissionApi
import cloud.amarcord.app.permission.PermissionApiImpl
import cloud.amarcord.app.sync.NativeSyncApi
import cloud.amarcord.app.sync.NativeSyncApiImpl26
import cloud.amarcord.app.sync.NativeSyncApiImpl30
import cloud.amarcord.app.viewintent.ViewIntentPlugin
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    registerPlugins(this, flutterEngine)
    flutterEngine.plugins.add(PasskeyPlugin())
  }

  override fun onNewIntent(intent: Intent) {
    super.onNewIntent(intent)
    setIntent(intent)
  }

  companion object {
    fun registerPlugins(ctx: Context, flutterEngine: FlutterEngine) {
      HttpClientManager.initialize(ctx)
      NativeVideoPlayerPlugin.dataSourceFactory = HttpClientManager::createDataSourceFactory
      flutterEngine.plugins.add(NetworkApiPlugin())

      val messenger = flutterEngine.dartExecutor.binaryMessenger
      val backgroundEngineLockImpl = BackgroundEngineLock(ctx)
      BackgroundWorkerLockApi.setUp(messenger, backgroundEngineLockImpl)
      val nativeSyncApiImpl =
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R || SdkExtensions.getExtensionVersion(Build.VERSION_CODES.R) < 1) {
          NativeSyncApiImpl26(ctx)
        } else {
          NativeSyncApiImpl30(ctx)
        }
      val permissionApiImpl = PermissionApiImpl(ctx)
      NativeSyncApi.setUp(messenger, nativeSyncApiImpl)
      PermissionApi.setUp(messenger, permissionApiImpl)
      LocalImageApi.setUp(messenger, LocalImagesImpl(ctx))
      RemoteImageApi.setUp(messenger, RemoteImagesImpl(ctx))

      BackgroundWorkerFgHostApi.setUp(messenger, BackgroundWorkerApiImpl(ctx))
      ConnectivityApi.setUp(messenger, ConnectivityApiImpl(ctx))

      flutterEngine.plugins.add(ViewIntentPlugin())
      flutterEngine.plugins.add(backgroundEngineLockImpl)
      flutterEngine.plugins.add(nativeSyncApiImpl)
      flutterEngine.plugins.add(permissionApiImpl)
    }

    fun cancelPlugins(flutterEngine: FlutterEngine) {
      val nativeApi =
        flutterEngine.plugins.get(NativeSyncApiImpl26::class.java) as ImmichPlugin?
          ?: flutterEngine.plugins.get(NativeSyncApiImpl30::class.java) as ImmichPlugin?
      nativeApi?.detachFromEngine()
      val permissionApi = flutterEngine.plugins.get(PermissionApiImpl::class.java) as ImmichPlugin?
      permissionApi?.detachFromEngine()
    }
  }
}
