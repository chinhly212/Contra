.class public final Lfa/w2;
.super Ljava/lang/Object;
.source "r8-map-id-bb02574aded0af919213c57d0f50d148c88c98caef131a68fe409deb0c1a7260"


# static fields
.field private static final KEY_CACHED_EXPIRY:Ljava/lang/String; = "ce_enc"

.field private static final PREFS_NAME:Ljava/lang/String; = "secure_license_v1"


# instance fields
.field public final a:Landroid/content/Context;

.field public final b:Lsb/n;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    .line 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 2
    .line 3
    .line 4
    iput-object p1, p0, Lfa/w2;->a:Landroid/content/Context;

    .line 5
    .line 6
    new-instance p1, Lbf/o;

    .line 7
    .line 8
    const/4 v0, 0x5

    .line 9
    invoke-direct {p1, p0, v0}, Lbf/o;-><init>(Ljava/lang/Object;I)V

    .line 10
    .line 11
    .line 12
    invoke-static {p1}, Ln6/v8;->b(Lhc/a;)Lsb/n;

    .line 13
    .line 14
    .line 15
    move-result-object p1

    .line 16
    iput-object p1, p0, Lfa/w2;->b:Lsb/n;

    .line 17
    .line 18
    return-void
.end method

.method public static a(J)Ljava/lang/String;
    .locals 1
    # Legacy trial/license integrity helper retired.
    const/4 v0, 0x0
    return-object v0
.end method


# virtual methods
.method public final b()Ljava/lang/String;
    .locals 1
    # Do not generate or persist a legacy installation/member identifier.
    const-string v0, ""
    return-object v0
.end method

.method public final c()Landroid/content/SharedPreferences;
    .locals 2

    .line 1
    iget-object v0, p0, Lfa/w2;->b:Lsb/n;

    .line 2
    .line 3
    invoke-virtual {v0}, Lsb/n;->getValue()Ljava/lang/Object;

    .line 4
    .line 5
    .line 6
    move-result-object v0

    .line 7
    const-string v1, "getValue(...)"

    .line 8
    .line 9
    invoke-static {v0, v1}, Lkotlin/jvm/internal/q;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 10
    .line 11
    .line 12
    check-cast v0, Landroid/content/SharedPreferences;

    .line 13
    .line 14
    return-object v0
.end method

.method public final d(Ljava/lang/String;)V
    .locals 0
    # Legacy member-code persistence retired.
    return-void
.end method

.method public final e(J)V
    .locals 0
    # Legacy trial-expiry persistence retired.
    return-void
.end method
