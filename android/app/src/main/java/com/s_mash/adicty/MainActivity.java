package com.s_mash.adicty;

import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final String METHOD_CHANNEL = "adicty/process_text";
    private static final String EVENT_CHANNEL = "adicty/process_text/events";
    private static final String BROWSER_CHANNEL = "adicty/browser";

    @Nullable
    private String initialSelectedText;

    @Nullable
    private String pendingSelectedText;

    @Nullable
    private EventChannel.EventSink eventSink;

    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        captureInitialSelection(getIntent());
    }

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), METHOD_CHANNEL)
                .setMethodCallHandler(this::handleMethodCall);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), BROWSER_CHANNEL)
                .setMethodCallHandler(this::handleBrowserMethodCall);

        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), EVENT_CHANNEL)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        eventSink = events;
                        flushPendingSelection();
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        eventSink = null;
                    }
                });
    }

    @Override
    protected void onNewIntent(@NonNull Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        captureIncomingSelection(intent);
    }

    private void handleMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        if ("getInitialSelectedText".equals(call.method)) {
            result.success(initialSelectedText);
            initialSelectedText = null;
            return;
        }

        result.notImplemented();
    }

    private void handleBrowserMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        if ("openUrl".equals(call.method)) {
            final String url = call.argument("url");
            result.success(openUrl(url));
            return;
        }

        result.notImplemented();
    }

    private void captureInitialSelection(@Nullable Intent intent) {
        initialSelectedText = extractSelectedText(intent);
    }

    private void captureIncomingSelection(@Nullable Intent intent) {
        final String text = extractSelectedText(intent);
        if (text == null || text.isEmpty()) {
            return;
        }

        pendingSelectedText = text;
        flushPendingSelection();
    }

    private void flushPendingSelection() {
        if (eventSink == null || pendingSelectedText == null || pendingSelectedText.isEmpty()) {
            return;
        }

        eventSink.success(pendingSelectedText);
        pendingSelectedText = null;
    }

    @Nullable
    private String extractSelectedText(@Nullable Intent intent) {
        if (intent == null) {
            return null;
        }

        final CharSequence selectedText = intent.getCharSequenceExtra(Intent.EXTRA_PROCESS_TEXT);
        if (selectedText == null) {
            return null;
        }

        final String sanitized = selectedText.toString().trim();
        return sanitized.isEmpty() ? null : sanitized;
    }

    private boolean openUrl(@Nullable String url) {
        if (url == null || url.trim().isEmpty()) {
            return false;
        }

        try {
            final Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
            startActivity(intent);
            return true;
        } catch (Exception exception) {
            return false;
        }
    }
}
