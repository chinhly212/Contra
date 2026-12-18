.class public final synthetic Ld9/f;
.super Ljava/lang/Object;

# interfaces
.implements Lv6/c;
.implements Lv6/d;

# instance fields
.field public final synthetic p:Ld9/k;

# direct methods
.method public synthetic constructor <init>(Ld9/k;)V
    .locals 0
    iput-object p1, p0, Ld9/f;->p:Ld9/k;
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

# virtual methods
.method public onComplete(Lv6/h;)V
    .locals 0
    # Retired activation/lock completion callback.
    return-void
.end method

.method public onFailure(Ljava/lang/Exception;)V
    .locals 0
    # Retired activation/lock failure callback.
    return-void
.end method
