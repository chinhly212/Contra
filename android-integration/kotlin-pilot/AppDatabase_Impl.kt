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
import r4.g
import v7.b
import y9.c
import y9.e

class AppDatabase_Impl : AppDatabase() {
    @JvmField
    @Volatile
    var l: c? = null

    @JvmField
    @Volatile
    var m: e? = null

    override fun b(): h {
        return h(
            this,
            HashMap<Any?, Any?>(0),
            HashMap<Any?, Any?>(0),
            arrayOf("sessions", "translation_memory")
        )
    }

    override fun c(databaseConfiguration: p0): a {
        val callback = b(this)
        val builder = z0()
        builder.p = 2
        builder.q = databaseConfiguration
        builder.r = callback
        val context = databaseConfiguration.q as Context
        return g(context, "vTranslate_db", builder)
    }

    override fun d(autoMigrationSpecs: Map<*, *>): List<*> {
        return ArrayList<Any?>()
    }

    override fun f(): Set<*> {
        return HashSet<Any?>()
    }

    override fun g(): Map<*, *> {
        val result = HashMap<Class<*>, List<*>>()
        val empty = Collections.EMPTY_LIST
        result[c::class.java] = empty
        result[e::class.java] = empty
        return result
    }

    override fun j(): c {
        val cached = l
        if (cached != null) return cached
        return synchronized(this) {
            val current = l
            if (current != null) current
            else c(this).also { l = it }
        }
    }

    override fun k(): e {
        val cached = m
        if (cached != null) return cached
        return synchronized(this) {
            val current = m
            if (current != null) current
            else e(this).also { m = it }
        }
    }
}
