package app.wasla.wasla_connect

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

internal class CopyReceipts(context: Context) : SQLiteOpenHelper(context, "copy-receipts.db", null, 1) {
    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL("CREATE TABLE copies(job TEXT, item TEXT, parent TEXT, uri TEXT NOT NULL, PRIMARY KEY(job,item,parent))")
    }
    override fun onUpgrade(db: SQLiteDatabase, old: Int, new: Int) {}
    fun lookup(job: String, item: String, parent: String): String? =
        readableDatabase.rawQuery("SELECT uri FROM copies WHERE job=? AND item=? AND parent=?", arrayOf(job,item,parent)).use {
            if (it.moveToFirst()) it.getString(0) else null
        }
    fun save(job: String, item: String, parent: String, uri: String) {
        writableDatabase.execSQL("INSERT OR REPLACE INTO copies VALUES(?,?,?,?)", arrayOf(job,item,parent,uri))
    }
    fun finish(job: String) { writableDatabase.delete("copies","job=?",arrayOf(job)) }
}
