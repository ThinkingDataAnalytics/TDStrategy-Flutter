package cn.thinkingdata.td_strategy;

import android.content.Context;

import androidx.annotation.NonNull;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import cn.thinkingdata.strategy.TDStrategy;
import cn.thinkingdata.strategy.TDStrategySettings;
import cn.thinkingdata.strategy.core.result.TDStrategyResult;
import cn.thinkingdata.strategy.core.result.TDStrategyResultListener;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;

public class TDStrategyPlugin implements FlutterPlugin, MethodCallHandler {

    private MethodChannel channel;
    private Context mContext;
    private EventChannel.EventSink eventSink;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding flutterPluginBinding) {
        mContext = flutterPluginBinding.getApplicationContext();
        channel = new MethodChannel(flutterPluginBinding.getBinaryMessenger(), "thinkingdata.cn/Strategy");
        channel.setMethodCallHandler(this);
        EventChannel eventChannel = new EventChannel(flutterPluginBinding.getBinaryMessenger(), "thinkingdata.cn/Strategy/event");
        eventChannel.setStreamHandler(new EventChannel.StreamHandler() {
            @Override
            public void onListen(Object arguments, EventChannel.EventSink events) {
                eventSink = events;
            }

            @Override
            public void onCancel(Object arguments) {
                eventSink = null;
            }
        });
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
        try {
            if ("enableLog".equals(call.method)) {
                boolean enableLog = ( boolean ) call.arguments;
                TDStrategy.enableLog(enableLog);
                result.success(null);
            } else if ("initWithConfig".equals(call.method)) {
                TDStrategySettings settings = new TDStrategySettings(call.argument("appId"), call.argument("serverUrl"));
                Integer mode = call.argument("mode");
                if (mode != null && mode == 1) {
                    settings.mode = TDStrategy.TDStrategyMode.DEBUG;
                }
                TDStrategy.init(mContext, settings);
                result.success(null);
            } else if ("fetch".equals(call.method)) {
                TDStrategy.fetch();
                result.success(null);
            } else if ("setTriggerListener".equals(call.method)) {
                TDStrategy.setTriggerListener(new TDStrategyResultListener() {
                    @Override
                    public void onTriggerResult(TDStrategyResult tdStrategyResult) {
                        if (eventSink != null) {
                            Map<String,Object> map = new HashMap<>();
                            map.put("appId",tdStrategyResult.appId);
                            map.put("taskId",tdStrategyResult.taskId);
                            map.put("channelMsgType",tdStrategyResult.channelMsgType);
                            map.put("pushId",tdStrategyResult.pushId);
                            map.put("content",jsonToMap(tdStrategyResult.content));
                            map.put("userParams",jsonToMap(tdStrategyResult.userParams));
                            map.put("opsProperties",jsonToMap(tdStrategyResult.opsProperties));
                            eventSink.success(map);
                        }
                    }
                });
                result.success(null);
            } else {
                result.notImplemented();
            }
        } catch (Exception ignore) {
        }
    }

    public static Map<String, Object> jsonToMap(JSONObject jsonObject) {
        Map<String, Object> map = new HashMap<>();
        if (jsonObject == null) return map;
        Iterator<String> keys = jsonObject.keys();
        while (keys.hasNext()) {
            String key = keys.next();
            Object value = jsonObject.opt(key);
            if (value instanceof JSONObject) {
                value = jsonToMap(( JSONObject ) value);
            }
            else if (value instanceof JSONArray) {
                value = jsonToList(( JSONArray ) value);
            }
            map.put(key, value);
        }
        return map;
    }

    private static List<Object> jsonToList(JSONArray jsonArray) {
        List<Object> list = new ArrayList<>();
        if (jsonArray == null) return list;
        for (int i = 0; i < jsonArray.length(); i++) {
            Object value = jsonArray.opt(i);
            if (value instanceof JSONObject) {
                list.add(jsonToMap(( JSONObject ) value));
            }
            else if (value instanceof JSONArray) {
                list.add(jsonToList(( JSONArray ) value));
            } else {
                list.add(value);
            }
        }
        return list;
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
    }
}
