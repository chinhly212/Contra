package com.tieuhongtuyen.vtranslate.data.db

import android.content.Context
import b0.z0
import hf.p0
import java.util.ArrayList
import java.util.Collections
import java.util.HashMap
import java.util.HashSet
import java.util.List
import java.util.Map
import java.util.Set
import n4.h
import q4.a

class AppDatabase_Impl : AppDatabase() {
    @JvmField
    @Volatile
    var l: y9.c? = null

    @JvmField
    @Volatile
    var m: y9.e? = null

    override fun b(): h {
        return h(
            this,
            HashMap<Any?, Any?>(0),
            HashMap<Any?, Any?>(0),
            arrayOf("sessions", "translation_memory")
        )
    }

    override fun c(databaseConfiguration: p0): a {
        val callback = v7.b(this)
        val builder = z0()
        builder.p = 2
        builder.q = databaseConfiguration
        builder.r = callback
        val context = databaseConfiguration.q as Context
        return r4.g(context, "vTranslate_db", builder)
    }

    override fun d(autoMigrationSpecs: MutableMap<Any?, Any?>): MutableList<Any?> {
        return ArrayList<Any?>()
    }

    override fun f(): MutableSet<Any?> {
        return HashSet<Any?>()
    }

    override fun g(): MutableMap<Any?, Any?> {
        val result = HashMap<Any?, Any?>()
        val empty = Collections.EMPTY_LIST
        result[y9.c::class.java] = empty
        result[y9.e::class.java] = empty
        return result
    }

    override fun j(): y9.c {
        val cached = l
        if (cached != null) return cached
        return synchronized(this) {
            val current = l
            if (current != null) current
            else y9.c(this).also { l = it }
        }
    }

    override fun k(): y9.e {
        val cached = m
        if (cached != null) return cached
        return synchronized(this) {
            val current = m
            if (current != null) current
            else y9.e(this).also { m = it }
        }
    }
}
