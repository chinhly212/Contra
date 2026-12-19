.class public final synthetic Ld9/a;
.super Ljava/lang/Object;
.source "r8-map-id-bb02574aded0af919213c57d0f50d148c88c98caef131a68fe409deb0c1a7260"

# interfaces
.implements Lhc/a;

# instance fields
.field public final synthetic p:I
.field public final synthetic q:Ld9/b;

# direct methods
.method public synthetic constructor <init>(Ld9/b;I)V
    .locals 0
    iput p2, p0, Ld9/a;->p:I
    iput-object p1, p0, Ld9/a;->q:Ld9/b;
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

# Legacy trial/member/device identifier generation retired.
# Keep lazy providers binary-compatible, but never read Android ID,
# MediaDrm deviceUniqueId, hardware fingerprint, or hash values.
.method public final invoke()Ljava/lang/Object;
    .locals 1
    const-string v0, ""
    return-object v0
.end method
