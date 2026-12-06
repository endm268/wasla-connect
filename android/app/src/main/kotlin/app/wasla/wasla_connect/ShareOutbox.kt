package app.wasla.wasla_connect

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Process
import android.provider.OpenableColumns
import android.util.Base64
import org.json.JSONObject
import java.io.File
import java.io.InputStream
import java.security.MessageDigest
import java.util.UUID

/** Only the local confirmation flow stages content. A paired peer can read its staged copies. */
internal class ShareOutbox(private val app: Context) {
    private val base=File(app.filesDir,"share-outbox")
    private val inputs=mutableMapOf<String,Pair<String, InputStream>>()
    init {
        // Incomplete batches are never offered to the computer.
        base.listFiles().orEmpty().filter { it.isDirectory }.forEach { peer ->
            peer.listFiles().orEmpty().filter { it.isDirectory && it.name.startsWith(".") }.forEach { it.deleteRecursively() }
        }
    }
    private var selected=listOf<Uri>()
    @Synchronized fun capture(intent: Intent?) {
        if(intent?.action !in setOf(Intent.ACTION_SEND,Intent.ACTION_SEND_MULTIPLE)) return
        val uris=linkedSetOf<Uri>()
        @Suppress("DEPRECATION")
        if(intent!!.action==Intent.ACTION_SEND) intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)?.let(uris::add)
        else intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)?.let(uris::addAll)
        intent.clipData?.let { data -> for(i in 0 until data.itemCount) data.getItemAt(i).uri?.let(uris::add) }
        selected=uris.filter { it.scheme=="content" && app.checkUriPermission(it, Process.myPid(),Process.myUid(),
            Intent.FLAG_GRANT_READ_URI_PERMISSION)==PackageManager.PERMISSION_GRANTED }
    }
    @Synchronized fun count()=selected.size
    @Synchronized fun dismiss() { selected=emptyList() }
    private fun peerDir(peer:String):File {
        require(peer.matches(Regex("[a-f0-9]{64}")))
        return File(base,peer)
    }
    fun stage(peer:String) {
        val batch=synchronized(this){selected}
        require(batch.isNotEmpty())
        val dir=peerDir(peer)
        val batchId=UUID.randomUUID().toString()
        val staging=File(dir,"."+batchId)
        check(staging.mkdirs())
        try {
            for(uri in batch) {
                val key=UUID.randomUUID().toString()
                val name=app.contentResolver.query(uri,arrayOf(OpenableColumns.DISPLAY_NAME),null,null,null)?.use {
                    if(it.moveToFirst()) it.getString(0) else null
                } ?: "File"
                val file=File(staging,key)
                val hash=MessageDigest.getInstance("SHA-256")
                requireNotNull(app.contentResolver.openInputStream(uri)).use { raw ->
                    java.security.DigestInputStream(raw,hash).use { input -> file.outputStream().use { out -> input.copyTo(out) } }
                }
                val digest=hash.digest().joinToString(""){"%02x".format(it)}
                File(staging,key+".json").writeText(JSONObject().put("name",name).put("hash",digest).toString())
            }
            check(staging.renameTo(File(dir,batchId)))
            synchronized(this) { if(selected===batch) selected=emptyList() }
        } finally { if(staging.exists()) staging.deleteRecursively() }
    }
    private fun file(peer:String,id:String):File {
        require(id.matches(Regex("share:[a-f0-9-]{36}:[a-f0-9-]{36}")))
        val (_,batch,item)=id.split(":")
        return File(File(peerDir(peer),batch),item)
    }
    @Synchronized fun handle(op:String,args:Map<*,*>):Map<String,Any?> {
        val peer=args["peer"] as String
        when(op){
            "shareList" -> {
                val items=mutableListOf<Map<String,Any>>()
                val after=args["after"] as? String
                for(dir in peerDir(peer).listFiles().orEmpty().filter{it.isDirectory && !it.name.startsWith(".")}.sortedBy{it.name}) {
                    for(meta in dir.listFiles().orEmpty().filter{it.extension=="json"}.sortedBy{it.name}) {
                        val cached=File(dir,meta.nameWithoutExtension)
                        if(!cached.isFile) continue
                        val key="share:"+dir.name+":"+cached.name
                        if(after!=null && key<=after) continue
                        val m=JSONObject(meta.readText())
                        items.add(mapOf("id" to ("share:"+dir.name+":"+cached.name),"name" to m.getString("name"),
                            "dir" to false,"size" to cached.length(),"hash" to m.getString("hash")))
                        if(items.size>=128) return mapOf("items" to items, "next" to key)
                    }
                }
                return mapOf("items" to items)
            }
            "shareOpen" -> {
                require(inputs.size<4)
                val handle=UUID.randomUUID().toString()
                inputs[handle]=peer to file(peer,args["id"] as String).inputStream()
                return mapOf("handle" to handle)
            }
            "shareRead","shareClose" -> {
                val id=args["handle"] as String
                val (owner,stream)=requireNotNull(inputs[id])
                require(owner==peer)
                if(op=="shareClose"){ inputs.remove(id);stream.close() }
                else {
                    val bytes=ByteArray(192*1024);val n=stream.read(bytes)
                    return mapOf("data" to if(n<0) "" else Base64.encodeToString(bytes,0,n,Base64.NO_WRAP))
                }
            }
            "shareAck" -> {
                val f=file(peer,args["id"] as String)
                check(!f.exists() || f.delete())
                File(f.parentFile,f.name+".json").delete()
                f.parentFile?.delete()
            }
            else -> error("Unknown share operation")
        }
        return emptyMap()
    }
    val reading: Boolean @Synchronized get() = inputs.isNotEmpty()
    @Synchronized fun reset() {inputs.values.forEach{runCatching{it.second.close()}};inputs.clear()}
}
