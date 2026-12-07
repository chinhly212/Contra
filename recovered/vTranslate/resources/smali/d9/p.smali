.class public final Ld9/p;
.super Ljava/lang/Object;
.source "SupabasePermanentProCheck"

# interfaces
.implements Ljava/lang/Runnable;

.field private final a:Ld9/k;
.field private final b:Ljava/lang/String;

.method public constructor <init>(Ld9/k;Ljava/lang/String;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Ld9/p;->a:Ld9/k;
    iput-object p2, p0, Ld9/p;->b:Ljava/lang/String;
    return-void
.end method

.method public static a(Ld9/k;)V
    .locals 3
    invoke-virtual {p0}, Ld9/k;->c()Ljava/lang/String;
    move-result-object v0
    if-eqz v0, :return
    new-instance v1, Ld9/p;
    invoke-direct {v1, p0, v0}, Ld9/p;-><init>(Ld9/k;Ljava/lang/String;)V
    new-instance v2, Ljava/lang/Thread;
    invoke-direct {v2, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v2}, Ljava/lang/Thread;->start()V
:return
    return-void
.end method

.method public final run()V
    .locals 12
    :try_start_0
    # Let the existing Firebase license callback finish before applying PRO.
    const-wide/16 v0, 0x7d0
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    iget-object v0, p0, Ld9/p;->b:Ljava/lang/String;
    const-string v2, "UTF-8"
    invoke-static {v0, v2}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0

    new-instance v2, Ljava/lang/StringBuilder;
    const-string v3, "https://sfibzrpvfbvscbghbnjv.supabase.co/rest/v1/contra_entitlements?select=pro_forever&account_id=eq."
    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0

    new-instance v2, Ljava/net/URL;
    invoke-direct {v2, v0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V
    invoke-virtual {v2}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;
    move-result-object v1
    check-cast v1, Ljava/net/HttpURLConnection;

    const-string v2, "GET"
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V
    const/16 v2, 0x2710
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V
    const-string v2, "apikey"
    const-string v3, "sb_publishable_Bsm_P8Cs6Nt32ajDPImNZw_lFOyd2dS"
    invoke-virtual {v1, v2, v3}, Ljava/net/URLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v2, "Accept"
    const-string v3, "application/json"
    invoke-virtual {v1, v2, v3}, Ljava/net/URLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getResponseCode()I
    move-result v2
    const/16 v3, 0xc8
    if-ne v2, v3, :disconnect

    invoke-virtual {v1}, Ljava/net/URLConnection;->getInputStream()Ljava/io/InputStream;
    move-result-object v2
    new-instance v3, Ljava/io/InputStreamReader;
    const-string v4, "UTF-8"
    invoke-direct {v3, v2, v4}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V
    new-instance v4, Ljava/io/BufferedReader;
    invoke-direct {v4, v3}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    new-instance v5, Ljava/lang/StringBuilder;
    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

:read_loop
    invoke-virtual {v4}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;
    move-result-object v6
    if-eqz v6, :read_done
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    goto :read_loop

:read_done
    invoke-virtual {v4}, Ljava/io/BufferedReader;->close()V
    new-instance v2, Lorg/json/JSONArray;
    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v3
    invoke-direct {v2, v3}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I
    move-result v3
    if-lez v3, :disconnect
    const/4 v3, 0x0
    invoke-virtual {v2, v3}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;
    move-result-object v2
    if-eqz v2, :disconnect
    const-string v3, "pro_forever"
    const/4 v4, 0x0
    invoke-virtual {v2, v3, v4}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z
    move-result v2
    if-eqz v2, :disconnect

    # Match the existing permanent-license state transition.
    iget-object v2, p0, Ld9/p;->a:Ld9/k;
    iget-object v3, v2, Ld9/k;->j:Lhf/x0;
    sget-object v4, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
    const/4 v5, 0x0
    invoke-virtual {v3, v5, v4}, Lhf/x0;->g(Ljava/lang/Object;Ljava/lang/Object;)Z
    iget-object v3, v2, Ld9/k;->l:Lhf/x0;
    invoke-virtual {v3, v5}, Lhf/x0;->f(Ljava/lang/Object;)V
    iget-object v2, v2, Ld9/k;->b:Lfa/w2;
    const-wide/16 v3, -0x1
    invoke-virtual {v2, v3, v4}, Lfa/w2;->e(J)V

:disconnect
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
:try_end_0
    return-void

:catch_0
    move-exception v0
    return-void
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
.end method
