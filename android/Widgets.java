package dev.surfacephp.plugins.widgets;

import android.app.*;
import android.content.*;
import android.net.Uri;
import android.os.*;
import dev.surfacephp.app.SurfacePlugin;
import java.util.function.Consumer;
import org.json.*;
import android.appwidget.*;
import android.widget.RemoteViews;

public final class Widgets implements SurfacePlugin {
    static JSONObject result(Object value, String error) {
        try {
            return new JSONObject().put("ok", error == null)
                .put(error == null ? "value" : "error", error != null ? error : value == null ? JSONObject.NULL : value);
        } catch (JSONException impossible) { throw new AssertionError(impossible); }
    }

    public static final class Provider extends AppWidgetProvider {
        @Override public void onUpdate(Context context, AppWidgetManager manager, int[] ids) {
            SharedPreferences prefs = context.getSharedPreferences("surface_widget", 0);
            // The plugin is compiled in the host namespace; resolve merged resources there.
            String pkg = context.getPackageName();
            int layout = context.getResources().getIdentifier("surface_widget_content", "layout", pkg);
            int root = context.getResources().getIdentifier("surface_widget_root", "id", pkg);
            RemoteViews view = new RemoteViews(pkg, layout);
            view.setTextViewText(android.R.id.text1, prefs.getString("title",
                    context.getApplicationInfo().loadLabel(context.getPackageManager()).toString()));
            view.setTextViewText(android.R.id.text2,prefs.getString("body",""));
            Intent launch = context.getPackageManager().getLaunchIntentForPackage(pkg);
            if (launch != null) view.setOnClickPendingIntent(root, PendingIntent.getActivity(context,0,launch,
                    PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT));
            if (ids.length > 0) manager.updateAppWidget(ids,view);
        }
    }

    public void call(Activity host, String op, JSONObject args, Consumer<JSONObject> done) {
        AppWidgetManager manager = AppWidgetManager.getInstance(host);
        ComponentName provider = new ComponentName(host, Provider.class);
        JSONObject response;
        try {
            if ("pin".equals(op)) {
                response = result(manager.isRequestPinAppWidgetSupported()
                        && manager.requestPinAppWidget(provider,null,null),null);
            } else if ("update".equals(op)) {
                String title = args.getString("title"), body = args.getString("body");
                if (title.trim().isEmpty() || title.length()>120 || body.length()>1024) throw new IllegalArgumentException();
                host.getSharedPreferences("surface_widget",0).edit().putString("title",title).putString("body",body).apply();
                int[] ids = manager.getAppWidgetIds(provider);
                new Provider().onUpdate(host,manager,ids);
                response = result(ids.length,null);
            } else throw new IllegalArgumentException();
        } catch (Exception e) { response = result(null,"widget_unavailable"); }
        done.accept(response);
    }
}
