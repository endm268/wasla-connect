package app.wasla.wasla_connect

import android.content.ContentResolver
import android.content.SharedPreferences
import android.net.Uri
import android.provider.DocumentsContract as Docs
import android.provider.DocumentsContract.Document as Doc
import android.util.Base64
import java.io.InputStream
import java.io.OutputStream
import java.util.UUID

/** Only opaque handles issued while walking an explicitly granted tree cross the wire. */
internal class SharedFolders(private val resolver: ContentResolver, private val journal: SharedPreferences, private val receipts: CopyReceipts, private val label: (Int) -> String) {
    private data class Node(val tree: Uri, val uri: Uri)
    private data class Pending(val file: Node, val parent: Node, val name: String, val size: Long,
                               val stream: OutputStream, val job: String?, val item: String?, val expected: String?,
                               val hash: java.security.MessageDigest = sha(), var written: Long = 0)
    companion object {
        private fun sha() = java.security.MessageDigest.getInstance("SHA-256")
        private fun hex(bytes: ByteArray) = bytes.joinToString("") { "%02x".format(it) }
    }
    private fun stable(n: Node) = Base64.encodeToString(sha().digest((n.tree.toString() + "\u0000" + Docs.getDocumentId(n.uri)).toByteArray()), Base64.NO_WRAP or Base64.URL_SAFE)
    private fun digest(n: Node): String {
        checkTree(n)
        val hash = sha()
        requireNotNull(resolver.openInputStream(n.uri)).use { input ->
            val buf = ByteArray(128 * 1024)
            while (true) { val count = input.read(buf); if (count < 0) break; hash.update(buf,0,count) }
        }
        return hex(hash.digest())
    }
    fun location(id: String): Uri? = nodes[id]?.also(::checkTree)?.uri
    private fun receipt(parent: Node, job: String?, item: String?): Node? {
        if (job == null || item == null) return null
        require(job.matches(Regex("[0-9a-f]{32}")) && item.matches(Regex("[0-9a-f]{64}")))
        val raw = receipts.lookup(job,item,key(parent)) ?: return null
        val n = Node(parent.tree, Uri.parse(raw))
        return n.takeIf { runCatching { children(parent).first.any { it["id"] == key(n) } }.getOrDefault(false) }
    }
    private val nodes = mutableMapOf<String, Node>()
    private val handles = mutableMapOf<Node, String>()
    private val inputs = mutableMapOf<String, Pair<Node, InputStream>>()
    private val uploads = mutableMapOf<String, Pending>()
    private val columns = arrayOf(Doc.COLUMN_DOCUMENT_ID, Doc.COLUMN_DISPLAY_NAME, Doc.COLUMN_MIME_TYPE, Doc.COLUMN_SIZE, Doc.COLUMN_FLAGS)
    private fun id() = UUID.randomUUID().toString()
    private fun key(n: Node): String = handles.getOrPut(n) { stable(n).also { nodes[it] = n } }
    private fun grants() = resolver.persistedUriPermissions.filter { it.isReadPermission }
    private fun writable(tree: Uri) = grants().any { it.uri == tree && it.isWritePermission }
    private fun supportsCreate(c: android.database.Cursor) = c.getInt(4) and Doc.FLAG_DIR_SUPPORTS_CREATE != 0
    private fun checkTree(n: Node) = check(grants().any { it.uri == n.tree }) { label(R.string.grant_gone) }
    private fun node(args: Map<*, *>): Node = requireNotNull(nodes[args["id"] as String]).also(::checkTree)
    private fun doc(tree: Uri, documentId: String) = Node(tree, Docs.buildDocumentUriUsingTree(tree, documentId))

    private fun info(n: Node): Map<String, Any> =
        resolver.query(n.uri, columns, null, null, null)!!.use { c ->
            check(c.moveToFirst()) { label(R.string.missing_folder) }
            mapOf("id" to key(n), "name" to (c.getString(1) ?: label(R.string.folder)),
                "dir" to (c.getString(2) == Doc.MIME_TYPE_DIR), "canCreate" to (writable(n.tree) && supportsCreate(c)),
                "size" to if (c.isNull(3)) -1L else c.getLong(3))
        }

    private fun children(n: Node, offset: Int = 0, limit: Int = Int.MAX_VALUE): Pair<List<Map<String, Any>>, Int?> {
        val uri = Docs.buildChildDocumentsUriUsingTree(n.tree, Docs.getDocumentId(n.uri))
        return resolver.query(uri, columns, null, null, null)!!.use { c ->
            c.moveToPosition(offset - 1)
            val writableTree = writable(n.tree)
            val page = buildList {
                while (size < limit && c.moveToNext()) {
                    val name = c.getString(1) ?: continue
                    if (name.startsWith(".wasla-part-")) continue
                    add(mapOf("id" to key(doc(n.tree, c.getString(0))), "name" to name,
                        "dir" to (c.getString(2) == Doc.MIME_TYPE_DIR), "canCreate" to (writableTree && supportsCreate(c)),
                        "size" to if (c.isNull(3)) -1L else c.getLong(3)))
                }
            }
            page to (c.position + 1).takeIf { it < c.count }
        }
    }

    private fun newName(args: Map<*, *>): String {
        val name = args["name"] as String
        require(name.isNotBlank() && name != "." && name != ".." && name.length <= 250 &&
            !name.startsWith(".wasla-part-") && name.none { it == '/' || it == '\\' || it.code < 32 }) { label(R.string.invalid_name) }
        return name
    }

    init {
        // Recover only known temporary documents whose names still match the journal.
        for ((handle, raw) in journal.all) {
            runCatching {
                val uri = Uri.parse(raw as String)
                val name = resolver.query(uri, arrayOf(Doc.COLUMN_DISPLAY_NAME), null, null, null)?.use {
                    if (it.moveToFirst()) it.getString(0) else null
                }
                if (name == ".wasla-part-$handle") Docs.deleteDocument(resolver, uri)
                journal.edit().remove(handle).apply()
            }
        }
    }

    private fun available(parent: Node, name: String): String {
        val taken = children(parent).first.map { it["name"] as String }.toHashSet()
        if (name !in taken) return name
        val dot = name.lastIndexOf('.').takeIf { it > 0 } ?: name.length
        var n = 2
        var candidate: String
        do { candidate = name.take(dot) + " (" + n++ + ")" + name.substring(dot) } while (candidate in taken)
        return candidate
    }

    // Called on one worker thread, including grant removal and disconnect cleanup.
    fun handle(method: String, args: Map<*, *>): Map<String, Any?> {
        when (method) {
            "digest" -> return mapOf("hash" to digest(node(args)))
            "finishJob" -> { receipts.finish(args["job"] as String) }
            "roots" -> return mapOf("items" to grants().mapNotNull {
                runCatching { info(doc(it.uri, Docs.getTreeDocumentId(it.uri))) }.getOrNull()
            })
            "list" -> {
                val offset = (args["offset"] as? Number)?.toInt() ?: 0
                require(offset >= 0)
                val (items, next) = children(node(args), offset, 256)
                return mapOf("items" to items, "next" to next)
            }
            "removeRoot" -> {
                val n = node(args)
                check(n.uri == Docs.buildDocumentUriUsingTree(n.tree, Docs.getTreeDocumentId(n.tree)))
                reset()
                val grant = grants().first { it.uri == n.tree }
                val flags = android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    (if (grant.isWritePermission) android.content.Intent.FLAG_GRANT_WRITE_URI_PERMISSION else 0)
                resolver.releasePersistableUriPermission(n.tree, flags)
            }
            "mkdir" -> {
                val parent = node(args)
                val name = newName(args)
                val job = args["job"] as? String
                val item = args["item"] as? String
                receipt(parent,job,item)?.let { return info(it) }
                val created = requireNotNull(Docs.createDocument(resolver, parent.uri, Doc.MIME_TYPE_DIR, available(parent, name)))
                if (job != null && item != null) receipts.save(job,item,key(parent),created.toString())
                return info(Node(parent.tree, created))
            }
            "openRead" -> {
                require(inputs.size < 4)
                val n = node(args)
                val handle = id()
                inputs[handle] = n to requireNotNull(resolver.openInputStream(n.uri))
                return mapOf("handle" to handle)
            }
            "read" -> {
                val (n, stream) = requireNotNull(inputs[args["handle"] as String])
                checkTree(n)
                val buffer = ByteArray(192 * 1024)
                val length = stream.read(buffer)
                return mapOf("data" to if (length < 0) "" else Base64.encodeToString(buffer, 0, length, Base64.NO_WRAP))
            }
            "closeRead" -> inputs.remove(args["handle"] as String)?.second?.close()
            "openWrite" -> {
                require(uploads.size < 4)
                val parent = node(args)
                val name = newName(args)
                val size = (args["size"] as Number).toLong()
                require(size >= 0)
                val job = args["job"] as? String
                val item = args["item"] as? String
                val expected = args["hash"] as? String
                receipt(parent,job,item)?.let {
                    if (expected != null && digest(it) == expected) return mapOf("saved" to info(it))
                }
                val handle = id()
                val uri = requireNotNull(Docs.createDocument(resolver, parent.uri, "application/octet-stream", ".wasla-part-$handle"))
                try {
                    journal.edit().putString(handle, uri.toString()).commit()
                    uploads[handle] = Pending(Node(parent.tree, uri), parent, name, size, requireNotNull(resolver.openOutputStream(uri, "w")), job,item,expected)
                } catch (e: Exception) { runCatching { Docs.deleteDocument(resolver, uri) }; throw e }
                return mapOf("handle" to handle)
            }
            "write" -> {
                val u = requireNotNull(uploads[args["handle"] as String])
                checkTree(u.file)
                val bytes = Base64.decode(args["data"] as String, Base64.DEFAULT)
                require(bytes.size <= 192 * 1024 && u.written + bytes.size <= u.size)
                u.stream.write(bytes)
                if (u.expected != null) u.hash.update(bytes)
                u.written += bytes.size
            }
            "commit" -> {
                val u = requireNotNull(uploads[args["handle"] as String])
                checkTree(u.file)
                check(u.size == u.written) { label(R.string.partial) }
                check(u.expected == null || hex(u.hash.digest()) == u.expected) { label(R.string.partial) }
                u.stream.close()
                val uri = requireNotNull(Docs.renameDocument(resolver, u.file.uri, available(u.parent, u.name))) { label(R.string.commit_error) }
                if (u.job != null && u.item != null) receipts.save(u.job,u.item,key(u.parent),uri.toString())
                uploads.remove(args["handle"] as String)
                journal.edit().remove(args["handle"] as String).apply()
                return info(Node(u.file.tree, uri))
            }
            "cancel" -> uploads.remove(args["handle"] as String)?.let { discard(args["handle"] as String, it) }
            else -> error(label(R.string.unavailable_request))
        }
        return emptyMap()
    }

    private fun discard(handle: String, u: Pending) {
        runCatching { u.stream.close() }
        runCatching { Docs.deleteDocument(resolver, u.file.uri) }.onSuccess { journal.edit().remove(handle).apply() }
    }

    val transferring: Boolean get() = uploads.isNotEmpty() || inputs.isNotEmpty()

    fun reset() {
        uploads.forEach { (handle, upload) -> discard(handle, upload) }
        inputs.values.forEach { runCatching { it.second.close() } }
        uploads.clear(); inputs.clear(); nodes.clear(); handles.clear()
    }
}
