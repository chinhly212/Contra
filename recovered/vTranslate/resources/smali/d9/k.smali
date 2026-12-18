.class public final Ld9/k;

# Legacy VT activation IDs retired; active-device telemetry remains separate.
.super Ljava/lang/Object;
.source "r8-map-id-bb02574aded0af919213c57d0f50d148c88c98caef131a68fe409deb0c1a7260"


# instance fields
.field public final A:J

.field public final a:Lfa/s2;

.field public final b:Lfa/w2;

.field public final c:Ld9/l;

.field public final d:Ld9/c;

.field public final e:Ld9/d;

.field public final f:Lhf/x0;

.field public final g:Lhf/i0;

.field public final h:Lcom/google/firebase/database/DatabaseReference;

.field public final i:Lcom/google/firebase/remoteconfig/FirebaseRemoteConfig;

.field public final j:Lhf/x0;

.field public final k:Lhf/i0;

.field public final l:Lhf/x0;

.field public final m:Lhf/i0;

.field public final n:Lhf/x0;

.field public final o:Lhf/i0;

.field public final p:Lhf/x0;

.field public final q:Lhf/i0;

.field public final r:Lkf/c;

.field public s:J

.field public t:Z

.field public w:I

.field public x:J

.field public final y:I

.field public final z:J


# direct methods
.method static constructor <clinit>()V
    .locals 0

    # Legacy hard-coded VT member-code list retired.
    return-void
.end method

.method public static final a(Ld9/k;Lyb/c;)Ljava/lang/Object;
    .locals 1
    # Compatibility stub; intentionally performs no operation.
    sget-object v0, Lsb/d0;->a:Lsb/d0;
    return-object v0
.end method

.method public static final b(Ld9/k;Ljava/lang/Object;JLyb/c;)Ljava/lang/Object;
    .locals 1
    # Compatibility stub; intentionally performs no operation.
    sget-object v0, Lsb/d0;->a:Lsb/d0;
    return-object v0
.end method

.method public constructor <init>(Landroid/content/Context;Lfa/s2;Lfa/w2;Ld9/l;Ld9/c;Ld9/b;Ld9/d;)V
    .locals 0

    .line 1
    const-string p1, "dataStoreManager"

    .line 2
    .line 3
    invoke-static {p2, p1}, Lkotlin/jvm/internal/q;->f(Ljava/lang/Object;Ljava/lang/String;)V

    .line 4
    .line 5
    .line 6
    const-string p1, "legacyStorageDependency"

    .line 7
    .line 8
    invoke-static {p3, p1}, Lkotlin/jvm/internal/q;->f(Ljava/lang/Object;Ljava/lang/String;)V

    .line 9
    .line 10
    .line 11
    const-string p1, "legacyOverrideDependency"

    .line 12
    .line 13
    invoke-static {p4, p1}, Lkotlin/jvm/internal/q;->f(Ljava/lang/Object;Ljava/lang/String;)V

    .line 14
    .line 15
    .line 16
    const-string p1, "deviceTrackerManager"

    .line 17
    .line 18
    invoke-static {p5, p1}, Lkotlin/jvm/internal/q;->f(Ljava/lang/Object;Ljava/lang/String;)V

    .line 19
    .line 20
    .line 21
    const-string p1, "deviceFingerprintHelper"

    .line 22
    .line 23
    invoke-static {p6, p1}, Lkotlin/jvm/internal/q;->f(Ljava/lang/Object;Ljava/lang/String;)V

    .line 24
    .line 25
    .line 26
    const-string p1, "deviceHashResolver"

    .line 27
    .line 28
    invoke-static {p7, p1}, Lkotlin/jvm/internal/q;->f(Ljava/lang/Object;Ljava/lang/String;)V

    .line 29
    .line 30
    .line 31
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 32
    .line 33
    .line 34
    iput-object p2, p0, Ld9/k;->a:Lfa/s2;

    .line 35
    .line 36
    iput-object p3, p0, Ld9/k;->b:Lfa/w2;

    .line 37
    .line 38
    iput-object p4, p0, Ld9/k;->c:Ld9/l;

    .line 39
    .line 40
    iput-object p5, p0, Ld9/k;->d:Ld9/c;

    .line 41
    .line 42
    iput-object p7, p0, Ld9/k;->e:Ld9/d;

    .line 43
    .line 44
    invoke-virtual {p0}, Ld9/k;->c()Ljava/lang/String;

    .line 45
    .line 46
    .line 47
    move-result-object p1

    .line 48
    invoke-static {p1}, Lhf/o;->c(Ljava/lang/Object;)Lhf/x0;

    .line 49
    .line 50
    .line 51
    move-result-object p1

    .line 52
    iput-object p1, p0, Ld9/k;->f:Lhf/x0;

    .line 53
    .line 54
    new-instance p2, Lhf/i0;

    .line 55
    .line 56
    invoke-direct {p2, p1}, Lhf/i0;-><init>(Lhf/x0;)V

    .line 57
    .line 58
    .line 59
    iput-object p2, p0, Ld9/k;->g:Lhf/i0;

    .line 60
    .line 61
    sget-object p1, Lcom/tieuhongtuyen/vtranslate/core/security/string/ObfuscatedStrings;->INSTANCE:Lcom/tieuhongtuyen/vtranslate/core/security/string/ObfuscatedStrings;

    .line 62
    .line 63
    invoke-virtual {p1}, Lcom/tieuhongtuyen/vtranslate/core/security/string/ObfuscatedStrings;->getFirebaseDbUrl()Ljava/lang/String;

    .line 64
    .line 65
    .line 66
    move-result-object p1

    .line 67
    invoke-static {p1}, Lcom/google/firebase/database/FirebaseDatabase;->getInstance(Ljava/lang/String;)Lcom/google/firebase/database/FirebaseDatabase;

    .line 68
    .line 69
    .line 70
    move-result-object p1

    .line 71
    invoke-virtual {p1}, Lcom/google/firebase/database/FirebaseDatabase;->getReference()Lcom/google/firebase/database/DatabaseReference;

    .line 72
    .line 73
    .line 74
    move-result-object p1

    .line 75
    const-string p2, "getReference(...)"

    .line 76
    .line 77
    invoke-static {p1, p2}, Lkotlin/jvm/internal/q;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 78
    .line 79
    .line 80
    iput-object p1, p0, Ld9/k;->h:Lcom/google/firebase/database/DatabaseReference;

    .line 81
    .line 82
    invoke-static {}, Lcom/google/firebase/remoteconfig/FirebaseRemoteConfig;->getInstance()Lcom/google/firebase/remoteconfig/FirebaseRemoteConfig;

    .line 83
    .line 84
    .line 85
    move-result-object p1

    .line 86
    const-string p3, "getInstance(...)"

    .line 87
    .line 88
    invoke-static {p1, p3}, Lkotlin/jvm/internal/q;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 89
    .line 90
    .line 91
    iput-object p1, p0, Ld9/k;->i:Lcom/google/firebase/remoteconfig/FirebaseRemoteConfig;

    .line 92
    .line 93
    const/4 p3, 0x0

    .line 94
    invoke-static {p3}, Lhf/o;->c(Ljava/lang/Object;)Lhf/x0;

    .line 95
    .line 96
    .line 97
    move-result-object p4

    .line 98
    iput-object p4, p0, Ld9/k;->j:Lhf/x0;

    .line 99
    .line 100
    new-instance p5, Lhf/i0;

    .line 101
    .line 102
    invoke-direct {p5, p4}, Lhf/i0;-><init>(Lhf/x0;)V

    .line 103
    .line 104
    .line 105
    iput-object p5, p0, Ld9/k;->k:Lhf/i0;

    .line 106
    .line 107
    invoke-static {p3}, Lhf/o;->c(Ljava/lang/Object;)Lhf/x0;

    .line 108
    .line 109
    .line 110
    move-result-object p3

    .line 111
    iput-object p3, p0, Ld9/k;->l:Lhf/x0;

    .line 112
    .line 113
    new-instance p4, Lhf/i0;

    .line 114
    .line 115
    invoke-direct {p4, p3}, Lhf/i0;-><init>(Lhf/x0;)V

    .line 116
    .line 117
    .line 118
    iput-object p4, p0, Ld9/k;->m:Lhf/i0;

    .line 119
    .line 120
    sget-object p3, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;

    .line 121
    .line 122
    invoke-static {p3}, Lhf/o;->c(Ljava/lang/Object;)Lhf/x0;

    .line 123
    .line 124
    .line 125
    move-result-object p4

    .line 126
    new-instance p5, Lhf/i0;

    .line 127
    .line 128
    invoke-direct {p5, p4}, Lhf/i0;-><init>(Lhf/x0;)V

    .line 129
    .line 130
    .line 131
    invoke-static {p3}, Lhf/o;->c(Ljava/lang/Object;)Lhf/x0;

    .line 132
    .line 133
    .line 134
    move-result-object p4

    .line 135
    iput-object p4, p0, Ld9/k;->n:Lhf/x0;

    .line 136
    .line 137
    new-instance p5, Lhf/i0;

    .line 138
    .line 139
    invoke-direct {p5, p4}, Lhf/i0;-><init>(Lhf/x0;)V

    .line 140
    .line 141
    .line 142
    iput-object p5, p0, Ld9/k;->o:Lhf/i0;

    .line 143
    .line 144
    invoke-static {p3}, Lhf/o;->c(Ljava/lang/Object;)Lhf/x0;

    .line 145
    .line 146
    .line 147
    move-result-object p3

    .line 148
    iput-object p3, p0, Ld9/k;->p:Lhf/x0;

    .line 149
    .line 150
    new-instance p4, Lhf/i0;

    .line 151
    .line 152
    invoke-direct {p4, p3}, Lhf/i0;-><init>(Lhf/x0;)V

    .line 153
    .line 154
    .line 155
    iput-object p4, p0, Ld9/k;->q:Lhf/i0;

    .line 156
    .line 157
    sget-object p3, Lef/h0;->a:Lmf/e;

    .line 158
    .line 159
    sget-object p3, Lmf/d;->r:Lmf/d;

    .line 160
    .line 161
    invoke-static {p3}, Lef/a0;->b(Lwb/h;)Lkf/c;

    .line 162
    .line 163
    .line 164
    move-result-object p3

    .line 165
    iput-object p3, p0, Ld9/k;->r:Lkf/c;

    .line 166
    .line 167
    const/16 p3, 0xa

    .line 168
    .line 169
    iput p3, p0, Ld9/k;->y:I

    .line 170
    .line 171
    const-wide/32 p3, 0xea60

    .line 172
    .line 173
    .line 174
    iput-wide p3, p0, Ld9/k;->z:J

    .line 175
    .line 176
    const-wide/32 p3, 0x5265c00

    .line 177
    .line 178
    .line 179
    iput-wide p3, p0, Ld9/k;->A:J

    .line 180
    .line 181
    iget-object p3, p6, Ld9/b;->b:Lsb/n;

    .line 182
    .line 183
    invoke-virtual {p3}, Lsb/n;->getValue()Ljava/lang/Object;

    .line 184
    .line 185
    .line 186
    move-result-object p3

    .line 187
    check-cast p3, Ljava/lang/String;

    .line 188
    .line 189
    new-instance p4, Ljava/lang/StringBuilder;

    .line 190
    .line 191
    const-string p5, "=== MY DEVICE ID: "

    .line 192
    .line 193
    invoke-direct {p4, p5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 194
    .line 195
    .line 196
    invoke-virtual {p4, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 197
    .line 198
    .line 199
    const-string p3, " ==="

    .line 200
    .line 201
    invoke-virtual {p4, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 202
    .line 203
    .line 204
    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 205
    .line 206
    .line 207
    move-result-object p4

    .line 208
    const-string p5, "DeviceTracker"

    .line 209
    .line 210
    invoke-static {p5, p4}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 211
    .line 212
    .line 213
    invoke-virtual {p0}, Ld9/k;->c()Ljava/lang/String;

    .line 214
    .line 215
    .line 216
    move-result-object p4

    .line 217
    new-instance p6, Ljava/lang/StringBuilder;

    .line 218
    .line 219
    const-string p7, "=== DEVICE HASH: "

    .line 220
    .line 221
    invoke-direct {p6, p7}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 222
    .line 223
    .line 224
    invoke-virtual {p6, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 225
    .line 226
    .line 227
    invoke-virtual {p6, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 228
    .line 229
    .line 230
    invoke-virtual {p6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 231
    .line 232
    .line 233
    move-result-object p3

    .line 234
    invoke-static {p5, p3}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 235
    .line 236
    .line 237
    new-instance p3, Lcom/google/firebase/remoteconfig/FirebaseRemoteConfigSettings$Builder;

    .line 238
    .line 239
    invoke-direct {p3}, Lcom/google/firebase/remoteconfig/FirebaseRemoteConfigSettings$Builder;-><init>()V

    .line 240
    .line 241
    .line 242
    const-wide/16 p4, 0xe10

    .line 243
    .line 244
    invoke-virtual {p3, p4, p5}, Lcom/google/firebase/remoteconfig/FirebaseRemoteConfigSettings$Builder;->setMinimumFetchIntervalInSeconds(J)Lcom/google/firebase/remoteconfig/FirebaseRemoteConfigSettings$Builder;

    .line 245
    .line 246
    .line 247
    move-result-object p3

    .line 248
    invoke-virtual {p3}, Lcom/google/firebase/remoteconfig/FirebaseRemoteConfigSettings$Builder;->build()Lcom/google/firebase/remoteconfig/FirebaseRemoteConfigSettings;

    .line 249
    .line 250
    .line 251
    move-result-object p3

    .line 252
    const-string p4, "build(...)"

    .line 253
    .line 254
    invoke-static {p3, p4}, Lkotlin/jvm/internal/q;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 255
    .line 256
    .line 257
    invoke-virtual {p1, p3}, Lcom/google/firebase/remoteconfig/FirebaseRemoteConfig;->setConfigSettingsAsync(Lcom/google/firebase/remoteconfig/FirebaseRemoteConfigSettings;)Lv6/h;

    .line 258
    .line 259
    .line 260
    new-instance p3, Lsb/j;

    .line 283
    .line 284
    const-string p6, "tiktok_support_link"

    .line 285
    .line 286
    const-string p7, "https://www.tiktok.com/@tiu.hng.tuyn"

    .line 287
    .line 288
    invoke-direct {p3, p6, p7}, Lsb/j;-><init>(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 289
    .line 290
    .line 291
    filled-new-array {p3}, [Lsb/j;

    .line 292
    .line 293
    .line 294
    move-result-object p3

    .line 295
    invoke-static {p3}, Ltb/b0;->e([Lsb/j;)Ljava/util/Map;

    .line 296
    .line 297
    .line 298
    move-result-object p3

    .line 299
    invoke-virtual {p1, p3}, Lcom/google/firebase/remoteconfig/FirebaseRemoteConfig;->setDefaultsAsync(Ljava/util/Map;)Lv6/h;

    .line 300
    .line 301
    .line 302
    invoke-static {}, Lcom/google/firebase/database/FirebaseDatabase;->getInstance()Lcom/google/firebase/database/FirebaseDatabase;

    .line 303
    .line 304
    .line 305
    move-result-object p1

    .line 306
    const-string p3, ".info/serverTimeOffset"

    .line 307
    .line 308
    invoke-virtual {p1, p3}, Lcom/google/firebase/database/FirebaseDatabase;->getReference(Ljava/lang/String;)Lcom/google/firebase/database/DatabaseReference;

    .line 309
    .line 310
    .line 311
    move-result-object p1

    .line 312
    invoke-static {p1, p2}, Lkotlin/jvm/internal/q;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 313
    .line 314
    .line 315
    new-instance p2, La7/o;

    .line 316
    .line 317
    const/16 p3, 0x9

    .line 318
    .line 319
    invoke-direct {p2, p0, p3}, La7/o;-><init>(Ljava/lang/Object;I)V

    .line 320
    .line 321
    .line 322
    invoke-virtual {p1, p2}, Lcom/google/firebase/database/Query;->addValueEventListener(Lcom/google/firebase/database/ValueEventListener;)Lcom/google/firebase/database/ValueEventListener;

    .line 323
    .line 324
    .line 325
    invoke-virtual {p0}, Ld9/k;->d()V

    .line 326
    .line 327
    .line 328
    return-void
.end method






# virtual methods
.method public final c()Ljava/lang/String;
    .locals 1

    # Ignore old stored activation overrides; use only the device hash.
    iget-object v0, p0, Ld9/k;->e:Ld9/d;
    iget-object v0, v0, Ld9/d;->a:Ld9/b;
    iget-object v0, v0, Ld9/b;->c:Lsb/n;
    invoke-virtual {v0}, Lsb/n;->getValue()Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Ljava/lang/String;
    return-object v0
.end method

.method public final d()V
    .locals 16

    .line 1
    move-object/from16 v0, p0

    .line 2
    .line 3
    iget-object v1, v0, Ld9/k;->i:Lcom/google/firebase/remoteconfig/FirebaseRemoteConfig;

    .line 4
    .line 5
    invoke-virtual {v1}, Lcom/google/firebase/remoteconfig/FirebaseRemoteConfig;->fetchAndActivate()Lv6/h;

    .line 6
    .line 7
    .line 8
    move-result-object v1

    .line 9
    # Legacy remote activation/lock callback removed.

    # Legacy trial expiry and offline-license checks removed.

    invoke-virtual {v0}, Ld9/k;->c()Ljava/lang/String;

    .line 40
    .line 41
    .line 42
    move-result-object v1

    .line 43
    iget-object v2, v0, Ld9/k;->f:Lhf/x0;

    .line 44
    .line 45
    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    .line 46
    .line 47
    .line 48
    invoke-virtual {v2, v3, v1}, Lhf/x0;->g(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 49
    .line 50
    .line 51
    # Legacy per-member Firebase license listener and VT state removed.

    const-string v2, "Unknown"

    .line 81
    .line 82
    iget-object v4, v0, Ld9/k;->d:Ld9/c;

    .line 83
    .line 84
    iget-object v5, v4, Ld9/c;->a:Landroid/content/Context;

    .line 85
    .line 86
    invoke-static {v1}, Lcf/q;->m0(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;

    .line 87
    .line 88
    .line 89
    move-result-object v6

    .line 90
    invoke-virtual {v6}, Ljava/lang/Object;->toString()Ljava/lang/String;

    .line 91
    .line 92
    .line 93
    move-result-object v6

    .line 94
    sget-object v7, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    .line 95
    .line 96
    invoke-virtual {v6, v7}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    .line 97
    .line 98
    .line 99
    move-result-object v6

    .line 100
    const-string v8, "toUpperCase(...)"

    .line 101
    .line 102
    invoke-static {v6, v8}, Lkotlin/jvm/internal/q;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 103
    .line 104
    .line 105
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    .line 106
    .line 107
    .line 108
    move-result v9

    .line 109
    if-nez v9, :cond_1

    .line 110
    .line 111
    goto/16 :goto_1

    .line 112
    .line 113
    :cond_1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    .line 114
    .line 115
    .line 116
    move-result-wide v9

    .line 117
    iget-wide v11, v4, Ld9/c;->d:J

    .line 118
    .line 119
    sub-long v11, v9, v11

    .line 120
    .line 121
    const-wide/32 v13, 0x1b7740

    .line 122
    .line 123
    .line 124
    cmp-long v11, v11, v13

    .line 125
    .line 126
    if-gez v11, :cond_2

    .line 127
    .line 128
    goto/16 :goto_1

    .line 129
    .line 130
    :cond_2
    iput-wide v9, v4, Ld9/c;->d:J

    .line 131
    .line 132
    :try_start_0
    iget-object v11, v4, Ld9/c;->b:Lfa/w2;

    .line 133
    .line 134
    invoke-virtual {v11}, Lfa/w2;->b()Ljava/lang/String;

    .line 135
    .line 136
    .line 137
    move-result-object v11

    .line 138
    sget-object v12, Landroid/os/Build;->MANUFACTURER:Ljava/lang/String;

    .line 139
    .line 140
    const/4 v13, 0x0

    .line 141
    if-eqz v12, :cond_4

    .line 142
    .line 143
    invoke-virtual {v12}, Ljava/lang/String;->length()I

    .line 144
    .line 145
    .line 146
    move-result v14

    .line 147
    if-lez v14, :cond_3

    .line 148
    .line 149
    new-instance v14, Ljava/lang/StringBuilder;

    .line 150
    .line 151
    invoke-direct {v14}, Ljava/lang/StringBuilder;-><init>()V

    .line 152
    .line 153
    .line 154
    invoke-virtual {v12, v13}, Ljava/lang/String;->charAt(I)C

    .line 155
    .line 156
    .line 157
    move-result v15

    .line 158
    invoke-static {v15}, Ljava/lang/String;->valueOf(C)Ljava/lang/String;

    .line 159
    .line 160
    .line 161
    move-result-object v15

    .line 162
    const-string v13, "null cannot be cast to non-null type java.lang.String"

    .line 163
    .line 164
    invoke-static {v15, v13}, Lkotlin/jvm/internal/q;->d(Ljava/lang/Object;Ljava/lang/String;)V

    .line 165
    .line 166
    .line 167
    invoke-virtual {v15, v7}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    .line 168
    .line 169
    .line 170
    move-result-object v7

    .line 171
    invoke-static {v7, v8}, Lkotlin/jvm/internal/q;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 172
    .line 173
    .line 174
    invoke-virtual {v14, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    .line 175
    .line 176
    .line 177
    const/4 v7, 0x1

    .line 178
    invoke-virtual {v12, v7}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    .line 179
    .line 180
    .line 181
    move-result-object v7

    .line 182
    const-string v8, "substring(...)"

    .line 183
    .line 184
    invoke-static {v7, v8}, Lkotlin/jvm/internal/q;->e(Ljava/lang/Object;Ljava/lang/String;)V

    .line 185
    .line 186
    .line 187
    invoke-virtual {v14, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 188
    .line 189
    .line 190
    invoke-virtual {v14}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 191
    .line 192
    .line 193
    move-result-object v12

    .line 194
    :cond_3
    if-nez v12, :cond_5

    .line 195
    .line 196
    :cond_4
    const-string v12, "Thi\u1ebft b\u1ecb"

    .line 197
    .line 198
    :cond_5
    sget-object v7, Landroid/os/Build;->MODEL:Ljava/lang/String;

    .line 199
    .line 200
    if-nez v7, :cond_6

    .line 201
    .line 202
    const-string v7, "Android"

    .line 203
    .line 204
    :cond_6
    sget-object v8, Landroid/os/Build$VERSION;->RELEASE:Ljava/lang/String;

    .line 205
    .line 206
    if-nez v8, :cond_7

    .line 207
    .line 208
    const-string v8, "?"

    .line 209
    .line 210
    :cond_7
    new-instance v13, Ljava/lang/StringBuilder;

    .line 211
    .line 212
    invoke-direct {v13}, Ljava/lang/StringBuilder;-><init>()V

    .line 213
    .line 214
    .line 215
    invoke-virtual {v13, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 216
    .line 217
    .line 218
    const-string v12, " "

    .line 219
    .line 220
    invoke-virtual {v13, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 221
    .line 222
    .line 223
    invoke-virtual {v13, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 224
    .line 225
    .line 226
    const-string v7, " (Android "

    .line 227
    .line 228
    invoke-virtual {v13, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 229
    .line 230
    .line 231
    invoke-virtual {v13, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 232
    .line 233
    .line 234
    const-string v7, ")"

    .line 235
    .line 236
    invoke-virtual {v13, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 237
    .line 238
    .line 239
    invoke-virtual {v13}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    .line 240
    .line 241
    .line 242
    move-result-object v7
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    .line 243
    :try_start_1
    invoke-virtual {v5}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    .line 244
    .line 245
    .line 246
    move-result-object v8

    .line 247
    invoke-virtual {v5}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    .line 248
    .line 249
    .line 250
    move-result-object v5

    .line 251
    const/4 v12, 0x0

    .line 252
    invoke-virtual {v8, v5, v12}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    .line 253
    .line 254
    .line 255
    move-result-object v5

    .line 256
    iget-object v5, v5, Landroid/content/pm/PackageInfo;->versionName:Ljava/lang/String;
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 257
    .line 258
    if-nez v5, :cond_8

    .line 259
    .line 260
    goto :goto_0

    .line 261
    :cond_8
    move-object v2, v5

    .line 262
    :catch_0
    :goto_0
    :try_start_2
    new-instance v5, Ljava/text/SimpleDateFormat;

    .line 263
    .line 264
    const-string v8, "yyyy-MM-dd HH:mm:ss"

    .line 265
    .line 266
    invoke-static {}, Ljava/util/Locale;->getDefault()Ljava/util/Locale;

    .line 267
    .line 268
    .line 269
    move-result-object v12

    .line 270
    invoke-direct {v5, v8, v12}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    .line 271
    .line 272
    .line 273
    new-instance v8, Ljava/util/Date;

    .line 274
    .line 275
    invoke-direct {v8, v9, v10}, Ljava/util/Date;-><init>(J)V

    .line 276
    .line 277
    .line 278
    invoke-virtual {v5, v8}, Ljava/text/DateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    .line 279
    .line 280
    .line 281
    move-result-object v5

    .line 282
    const-string v8, "model"

    .line 283
    .line 284
    new-instance v9, Lsb/j;

    .line 285
    .line 286
    invoke-direct {v9, v8, v7}, Lsb/j;-><init>(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 287
    .line 288
    .line 289
    const-string v7, "app_version"

    .line 290
    .line 291
    new-instance v8, Lsb/j;

    .line 292
    .line 293
    invoke-direct {v8, v7, v2}, Lsb/j;-><init>(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 294
    .line 295
    .line 296
    const-string v2, "last_active"

    .line 297
    .line 298
    new-instance v7, Lsb/j;

    .line 299
    .line 300
    invoke-direct {v7, v2, v5}, Lsb/j;-><init>(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 301
    .line 302
    .line 303
    filled-new-array {v9, v8, v7}, [Lsb/j;

    .line 304
    .line 305
    .line 306
    move-result-object v2

    .line 307
    invoke-static {v2}, Ltb/b0;->e([Lsb/j;)Ljava/util/Map;

    .line 308
    .line 309
    .line 310
    move-result-object v2

    .line 311
    iget-object v4, v4, Ld9/c;->c:Lcom/google/firebase/database/DatabaseReference;

    .line 312
    .line 313
    sget-object v5, Lcom/tieuhongtuyen/vtranslate/core/security/string/ObfuscatedStrings;->INSTANCE:Lcom/tieuhongtuyen/vtranslate/core/security/string/ObfuscatedStrings;

    .line 314
    .line 315
    invoke-virtual {v5}, Lcom/tieuhongtuyen/vtranslate/core/security/string/ObfuscatedStrings;->getNodeActiveDevices()Ljava/lang/String;

    .line 316
    .line 317
    .line 318
    move-result-object v5

    .line 319
    invoke-virtual {v4, v5}, Lcom/google/firebase/database/DatabaseReference;->child(Ljava/lang/String;)Lcom/google/firebase/database/DatabaseReference;

    .line 320
    .line 321
    .line 322
    move-result-object v4

    .line 323
    invoke-virtual {v4, v6}, Lcom/google/firebase/database/DatabaseReference;->child(Ljava/lang/String;)Lcom/google/firebase/database/DatabaseReference;

    .line 324
    .line 325
    .line 326
    move-result-object v4

    .line 327
    invoke-virtual {v4, v11}, Lcom/google/firebase/database/DatabaseReference;->child(Ljava/lang/String;)Lcom/google/firebase/database/DatabaseReference;

    .line 328
    .line 329
    .line 330
    move-result-object v4

    .line 331
    invoke-virtual {v4, v2}, Lcom/google/firebase/database/DatabaseReference;->updateChildren(Ljava/util/Map;)Lv6/h;

    .line 332
    .line 333
    .line 334
    move-result-object v2

    .line 335
    invoke-static {v2}, Lkotlin/jvm/internal/q;->c(Ljava/lang/Object;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1

    .line 336
    .line 337
    .line 338
    :catch_1
    :goto_1
    # Keep active-device reporting; do not attach the old license listener.
    return-void
.end method
