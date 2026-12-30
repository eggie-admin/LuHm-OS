package app.eggiebagelface.luhmshell

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.content.pm.ResolveInfo
import android.net.Uri
import android.os.Bundle
import android.provider.Telephony
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsController
import android.webkit.WebSettings
import android.webkit.WebView
import android.widget.GridView
import android.widget.LinearLayout
import android.widget.Toast
import androidx.webkit.WebViewAssetLoader
import androidx.webkit.WebViewClientCompat

/**
 * LuHm Shell v1 — Geoffrey's custom Android shell.
 *
 * One fixed stage (no scrolling): the Lum Stage page fills the screen in a
 * WebView; a translucent black-glass dock floats over the bottom edge with
 * Apps / Muse / Spotify / Phone / Messages; the Apps tile opens a
 * full-screen drawer grid of every installed app.
 *
 * v1 ships the bundled fallback stage (City Club plate + Lum plate art)
 * because the live Stage Space URL is not publicly reachable; the full
 * GLB stage page is self-contained in the workspace and lands in v1.1
 * via an asset-delivery pass (lum-v2.glb is 137 MB, over GitHub's
 * single-file limit).
 */
class MainActivity : Activity() {

    private lateinit var stageWebView: WebView
    private lateinit var drawerRoot: View
    private lateinit var drawerGrid: GridView
    private var drawerOpen = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        hideSystemBars()

        stageWebView = findViewById(R.id.stageWebView)
        drawerRoot = findViewById(R.id.drawerRoot)
        drawerGrid = findViewById(R.id.drawerGrid)

        setupStage()
        setupDock()
        setupDrawer()
    }

    override fun onResume() {
        super.onResume()
        hideSystemBars()
        stageWebView.onResume()
    }

    override fun onPause() {
        stageWebView.onPause()
        super.onPause()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // A HOME press while the drawer is open just comes home.
        if (drawerOpen) closeDrawer()
    }

    @Deprecated("Launcher: back never leaves the stage.")
    override fun onBackPressed() {
        if (drawerOpen) closeDrawer()
        // else: stay. A shell does not back out of itself.
    }

    private fun hideSystemBars() {
        window.insetsController?.let { controller ->
            controller.hide(WindowInsets.Type.statusBars() or WindowInsets.Type.navigationBars())
            controller.systemBarsBehavior =
                WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        }
    }

    private fun setupStage() {
        val assetLoader = WebViewAssetLoader.Builder()
            .setDomain("appassets.androidplatform.net")
            .addPathHandler("/assets/", WebViewAssetLoader.AssetsPathHandler(this))
            .build()

        stageWebView.webViewClient = object : WebViewClientCompat() {
            override fun shouldInterceptRequest(
                view: WebView,
                request: androidx.webkit.WebResourceRequestCompat
            ) = assetLoader.shouldInterceptRequest(request.url)

            // Non-deprecated path for older API levels WebViewAssetLoader covers.
            @Deprecated("Fallback for pre-compat callers")
            override fun shouldInterceptRequest(
                view: WebView,
                url: String
            ) = assetLoader.shouldInterceptRequest(Uri.parse(url))
        }

        stageWebView.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            mediaPlaybackRequiresUserGesture = false
            cacheMode = WebSettings.LOAD_DEFAULT
            useWideViewPort = true
            loadWithOverviewMode = true
        }
        stageWebView.setBackgroundColor(0xFF000000.toInt())
        stageWebView.loadUrl("https://appassets.androidplatform.net/assets/stage/index.html")
    }

    private fun setupDock() {
        findViewById<LinearLayout>(R.id.tileApps).setOnClickListener { openDrawer() }
        findViewById<LinearLayout>(R.id.tileClaude).setOnClickListener {
            launchPackage("com.anthropic.claude", "Muse")
        }
        findViewById<LinearLayout>(R.id.tileSpotify).setOnClickListener {
            launchPackage("com.spotify.music", "Spotify")
        }
        findViewById<LinearLayout>(R.id.tilePhone).setOnClickListener {
            startActivity(Intent(Intent.ACTION_DIAL).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        }
        findViewById<LinearLayout>(R.id.tileMessages).setOnClickListener { openMessages() }
    }

    private fun launchPackage(pkg: String, label: String) {
        val intent = packageManager.getLaunchIntentForPackage(pkg)
        if (intent != null) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
        } else {
            Toast.makeText(this, "$label isn't on this phone", Toast.LENGTH_SHORT).show()
        }
    }

    private fun openMessages() {
        val smsPkg = Telephony.Sms.getDefaultSmsPackage(this)
        if (smsPkg != null) {
            val intent = packageManager.getLaunchIntentForPackage(smsPkg)
            if (intent != null) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                return
            }
        }
        val fallback = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_APP_MESSAGING)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (fallback.resolveActivity(packageManager) != null) {
            startActivity(fallback)
        } else {
            Toast.makeText(this, "No messages app found", Toast.LENGTH_SHORT).show()
        }
    }

    private fun setupDrawer() {
        val apps = loadLaunchableApps()
        val adapter = AppDrawerAdapter(this, apps)
        drawerGrid.adapter = adapter
        drawerGrid.setOnItemClickListener { _, _, position, _ ->
            val app = apps[position]
            val intent = Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_LAUNCHER)
                component = ComponentName(app.activityInfo.packageName, app.activityInfo.name)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
            }
            closeDrawer()
            startActivity(intent)
        }
        drawerRoot.setOnClickListener { closeDrawer() }
    }

    private fun loadLaunchableApps(): List<ResolveInfo> {
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val found = packageManager.queryIntentActivities(intent, 0)
        return found
            .filter { it.activityInfo.packageName != packageName }
            .sortedBy { it.loadLabel(packageManager).toString().lowercase() }
    }

    private fun openDrawer() {
        drawerOpen = true
        drawerRoot.visibility = View.VISIBLE
    }

    private fun closeDrawer() {
        drawerOpen = false
        drawerRoot.visibility = View.GONE
    }
}
