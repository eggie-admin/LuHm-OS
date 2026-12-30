package app.eggiebagelface.luhmshell

import android.content.Context
import android.content.pm.ResolveInfo
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.ImageView
import android.widget.TextView

/** Grid adapter for the app drawer: icon + label for every launchable app. */
class AppDrawerAdapter(
    private val context: Context,
    private val apps: List<ResolveInfo>
) : BaseAdapter() {

    override fun getCount(): Int = apps.size
    override fun getItem(position: Int): ResolveInfo = apps[position]
    override fun getItemId(position: Int): Long = position.toLong()

    override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
        val view = convertView ?: LayoutInflater.from(context)
            .inflate(R.layout.drawer_item, parent, false)
        val app = apps[position]
        val pm = context.packageManager
        view.findViewById<ImageView>(R.id.appIcon).setImageDrawable(app.loadIcon(pm))
        view.findViewById<TextView>(R.id.appLabel).text = app.loadLabel(pm)
        return view
    }
}
