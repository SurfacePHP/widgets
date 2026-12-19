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
            RemoteViews view = new RemoteViews(context.getPackageName(),android.R.layout.simple_list_item_2);
            view.setTextViewText(android.R.id.text1, prefs.getString("title",
                    context.getApplicationInfo().loadLabel(context.getPackageManager()).toString()));
            view.setTextViewText(android.R.id.text2,prefs.getString("body",""));
            for (int id : new int[]{android.R.id.text1, android.R.id.text2}) {
                view.setTextColor(id, android.graphics.Color.WHITE);
                view.setInt(id,"setBackgroundColor",0xff22252c);
                Intent launch = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
                if (launch != null) view.setOnClickPendingIntent(id, PendingIntent.getActivity(context,0,launch,
                        PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT));
            }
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
