.class public final Ld9/b;
.super Ljava/lang/Object;
.source "r8-map-id-bb02574aded0af919213c57d0f50d148c88c98caef131a68fe409deb0c1a7260"


# static fields
.field public static final e:Ljava/util/UUID;


# instance fields
.field public final a:Landroid/content/Context;

.field public final b:Lsb/n;

.field public final c:Lsb/n;

.field public final d:Lsb/n;


# direct methods
.method static constructor <clinit>()V
    .locals 5

    .line 1
    new-instance v0, Ljava/util/UUID;

    .line 2
    .line 3
    const-wide v1, -0x121074568629b532L    # -3.563403477674908E221

    .line 4
    .line 5
    .line 6
    .line 7
    .line 8
    const-wide v3, -0x5c37d8232ae2de13L

    .line 9
    .line 10
    .line 11
    .line 12
    .line 13
    invoke-direct {v0, v1, v2, v3, v4}, Ljava/util/UUID;-><init>(JJ)V

    .line 14
    .line 15
    .line 16
    sput-object v0, Ld9/b;->e:Ljava/util/UUID;

    .line 17
    .line 18
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    .line 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 2
    .line 3
    .line 4
    iput-object p1, p0, Ld9/b;->a:Landroid/content/Context;

    .line 5
    .line 6
    new-instance p1, Ld9/a;

    .line 7
    .line 8
    const/4 v0, 0x0

    .line 9
    invoke-direct {p1, p0, v0}, Ld9/a;-><init>(Ld9/b;I)V

    .line 10
    .line 11
    .line 12
    invoke-static {p1}, Ln6/v8;->b(Lhc/a;)Lsb/n;

    .line 13
    .line 14
    .line 15
    move-result-object p1

    .line 16
    iput-object p1, p0, Ld9/b;->b:Lsb/n;

    .line 17
    .line 18
    new-instance p1, Ld9/a;

    .line 19
    .line 20
    const/4 v0, 0x1

    .line 21
    invoke-direct {p1, p0, v0}, Ld9/a;-><init>(Ld9/b;I)V

    .line 22
    .line 23
    .line 24
    invoke-static {p1}, Ln6/v8;->b(Lhc/a;)Lsb/n;

    .line 25
    .line 26
    .line 27
    move-result-object p1

    .line 28
    iput-object p1, p0, Ld9/b;->c:Lsb/n;

    .line 29
    .line 30
    new-instance p1, Ld9/a;

    .line 31
    .line 32
    const/4 v0, 0x2

    .line 33
    invoke-direct {p1, p0, v0}, Ld9/a;-><init>(Ld9/b;I)V

    .line 34
    .line 35
    .line 36
    invoke-static {p1}, Ln6/v8;->b(Lhc/a;)Lsb/n;

    .line 37
    .line 38
    .line 39
    move-result-object p1

    .line 40
    iput-object p1, p0, Ld9/b;->d:Lsb/n;

    .line 41
    .line 42
    return-void
.end method

.method public static a([B)Ljava/lang/String;
    .locals 1
    # Legacy identifier hashing retired.
    const-string v0, ""
    return-object v0
.end method

