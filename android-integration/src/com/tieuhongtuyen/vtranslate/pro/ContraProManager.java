package com.tieuhongtuyen.vtranslate.pro;

import android.content.Context;
import android.content.SharedPreferences;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;
import org.json.JSONArray;
import org.json.JSONObject;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.security.KeyStore;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

/**
 * ConTra authenticated entitlement client.
 * No account ID or privileged key is accepted from or stored in the client.
 */
public final class ContraProManager {
    private static final String BASE = "https://sfibzrpvfbvscbghbnjv.supabase.co";
    private static final String API_KEY = "sb_publishable_Bsm_P8Cs6Nt32ajDPImNZw_lFOyd2dS";
    private static final String PREFS = "contra_secure_entitlements";
    private static final String KEY_ALIAS = "contra.entitlements.aes.v1";
    private static final long MAX_CACHE_AGE_MS = 6L * 60L * 60L * 1000L;
    private static final ExecutorService EXECUTOR = Executors.newSingleThreadExecutor();

    public interface Callback {
        void onResult(boolean success, String message);
    }

    public static void requireFeature(android.content.Context context, String featureKey) {
        if (context == null || !hasFeature(context, featureKey)) {
            throw new SecurityException("Tính năng này yêu cầu gói PRO (" + featureKey + "). Hãy liên kết tài khoản và đồng bộ quyền.");
        }
    }

    public static void requireFeatureForOwner(Object owner, String featureKey) {
        try {
            java.lang.reflect.Field field = owner.getClass().getDeclaredField("context");
            field.setAccessible(true);
            Object value = field.get(owner);
            if (!(value instanceof android.content.Context)) throw new SecurityException("Không xác định được ngữ cảnh ứng dụng.");
            requireFeature((android.content.Context) value, featureKey);
        } catch (SecurityException e) {
            throw e;
        } catch (Exception e) {
            throw new SecurityException("Không thể xác minh quyền PRO.", e);
        }
    }

    private ContraProManager() {}

    public static void refreshAsync(Context context, Callback callback) {
        final Context app = context.getApplicationContext();
        EXECUTOR.execute(() -> {
            boolean ok = refreshNow(app);
            if (callback != null) callback.onResult(ok, ok ? "Đã đồng bộ quyền." : "Không thể xác thực quyền. Kiểm tra mạng hoặc liên kết tài khoản.");
        });
    }

    public static void linkAsync(Context context, String claimToken, Callback callback) {
        final Context app = context.getApplicationContext();
        EXECUTOR.execute(() -> {
            boolean ok = false;
            String message = "Không thể liên kết tài khoản.";
            try {
                if (claimToken == null || claimToken.trim().isEmpty()) throw new Exception("Vui lòng nhập mã liên kết.");
                JSONObject session = ensureSession(app);
                String access = session.getString("access_token");
                JSONObject body = new JSONObject();
                body.put("p_claim_token", claimToken.trim());
                JSONObject claim = request("POST", BASE + "/rest/v1/rpc/claim_contra_account", body.toString(), access);
                if (!claim.optBoolean("ok", false)) throw new Exception("Mã liên kết không hợp lệ hoặc đã được sử dụng: " + claim.optString("code", "CLAIM_FAILED"));
                put(app, "linked", "true");
                put(app, "account_id", claim.optString("account_id", ""));
                if (!fetchEntitlements(app, access)) throw new Exception("Đã liên kết; quyền sẽ được đồng bộ lại khi có mạng.");
                ok = true;
                message = "Đã liên kết tài khoản và đồng bộ quyền.";
            } catch (Exception e) {
                message = safeMessage(e);
            }
            if (callback != null) callback.onResult(ok, message);
        });
    }

    public static boolean hasFeature(Context context, String featureKey) {
        try {
            if (!"true".equals(get(context, "linked"))) return false;
            String checked = get(context, "checked_at_ms");
            if (checked == null || System.currentTimeMillis() - Long.parseLong(checked) > MAX_CACHE_AGE_MS) return false;
            String raw = get(context, "feature_keys");
            if (raw == null) return false;
            JSONArray keys = new JSONArray(raw);
            for (int i = 0; i < keys.length(); i++) if (featureKey.equals(keys.optString(i))) return true;
        } catch (Exception ignored) {}
        return false;
    }

    public static boolean isLinked(Context context) {
        return "true".equals(get(context, "linked"));
    }

    public static boolean refreshNow(Context context) {
        try {
            JSONObject session = ensureSession(context);
            return fetchEntitlements(context, session.getString("access_token"));
        } catch (Exception ignored) {
            return false;
        }
    }

    private static JSONObject ensureSession(Context context) throws Exception {
        String access = get(context, "access_token");
        String refresh = get(context, "refresh_token");
        String expires = get(context, "expires_at_ms");
        if (access != null && expires != null && System.currentTimeMillis() + 120000L < Long.parseLong(expires)) {
            JSONObject current = new JSONObject();
            current.put("access_token", access);
            return current;
        }
        if (refresh != null) {
            JSONObject renewed = request("POST", BASE + "/auth/v1/token?grant_type=refresh_token",
                    new JSONObject().put("refresh_token", refresh).toString(), null);
            saveSession(context, renewed);
            return renewed;
        }
        JSONObject created = request("POST", BASE + "/auth/v1/signup", new JSONObject().put("data", new JSONObject()).toString(), null);
        if (!created.has("access_token") || !created.has("refresh_token")) throw new Exception("Supabase chưa tạo được phiên ẩn danh.");
        saveSession(context, created);
        return created;
    }

    private static void saveSession(Context context, JSONObject session) throws Exception {
        long expiresIn = session.optLong("expires_in", 3600L);
        put(context, "access_token", session.getString("access_token"));
        put(context, "refresh_token", session.getString("refresh_token"));
        put(context, "expires_at_ms", Long.toString(System.currentTimeMillis() + expiresIn * 1000L));
    }

    private static boolean fetchEntitlements(Context context, String access) throws Exception {
        JSONObject response = request("POST", BASE + "/functions/v1/contra-my-entitlements", "{}", access);
        JSONArray keys = response.optJSONArray("feature_keys");
        if (keys == null || !response.has("account_id")) throw new Exception("Phản hồi quyền không hợp lệ.");
        put(context, "feature_keys", keys.toString());
        put(context, "account_id", response.getString("account_id"));
        put(context, "checked_at_ms", Long.toString(System.currentTimeMillis()));
        put(context, "linked", "true");
        return true;
    }

    private static JSONObject request(String method, String endpoint, String body, String bearer) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(endpoint).openConnection();
        c.setRequestMethod(method);
        c.setConnectTimeout(15000);
        c.setReadTimeout(20000);
        c.setRequestProperty("apikey", API_KEY);
        c.setRequestProperty("Accept", "application/json");
        c.setRequestProperty("Content-Type", "application/json");
        if (bearer != null) c.setRequestProperty("Authorization", "Bearer " + bearer);
        if (body != null) {
            c.setDoOutput(true);
            byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
            try (OutputStream out = c.getOutputStream()) { out.write(bytes); }
        }
        int status = c.getResponseCode();
        InputStream in = status >= 200 && status < 300 ? c.getInputStream() : c.getErrorStream();
        ByteArrayOutputStream buffer = new ByteArrayOutputStream();
        if (in != null) {
            try (InputStream stream = in) {
                byte[] chunk = new byte[4096];
                int n;
                while ((n = stream.read(chunk)) != -1) buffer.write(chunk, 0, n);
            }
        }
        String text = new String(buffer.toByteArray(), StandardCharsets.UTF_8);
        c.disconnect();
        if (status < 200 || status >= 300) throw new Exception("HTTP " + status + ": " + text);
        if (text.trim().isEmpty()) return new JSONObject();
        return new JSONObject(text);
    }

    private static String safeMessage(Exception e) {
        String s = e.getMessage();
        if (s == null || s.trim().isEmpty()) return "Lỗi kết nối Supabase.";
        return s.length() > 220 ? s.substring(0, 220) : s;
    }

    private static String get(Context context, String name) {
        try {
            String packed = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(name, null);
            if (packed == null) return null;
            byte[] all = Base64.decode(packed, Base64.NO_WRAP);
            byte[] iv = new byte[12];
            System.arraycopy(all, 0, iv, 0, iv.length);
            byte[] encrypted = new byte[all.length - iv.length];
            System.arraycopy(all, iv.length, encrypted, 0, encrypted.length);
            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.DECRYPT_MODE, secretKey(), new GCMParameterSpec(128, iv));
            return new String(cipher.doFinal(encrypted), StandardCharsets.UTF_8);
        } catch (Exception ignored) { return null; }
    }

    private static void put(Context context, String name, String value) throws Exception {
        Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
        cipher.init(Cipher.ENCRYPT_MODE, secretKey());
        byte[] encrypted = cipher.doFinal(value.getBytes(StandardCharsets.UTF_8));
        byte[] iv = cipher.getIV();
        byte[] all = new byte[iv.length + encrypted.length];
        System.arraycopy(iv, 0, all, 0, iv.length);
        System.arraycopy(encrypted, 0, all, iv.length, encrypted.length);
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putString(name, Base64.encodeToString(all, Base64.NO_WRAP)).apply();
    }

    private static SecretKey secretKey() throws Exception {
        KeyStore store = KeyStore.getInstance("AndroidKeyStore");
        store.load(null);
        java.security.Key existing = store.getKey(KEY_ALIAS, null);
        if (existing instanceof SecretKey) return (SecretKey) existing;
        KeyGenerator generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore");
        generator.init(new KeyGenParameterSpec.Builder(KEY_ALIAS,
                KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setRandomizedEncryptionRequired(true)
                .build());
        return generator.generateKey();
    }
}
