package org.metanorma.fop.fonts;

import java.io.File;
import java.io.IOException;
import java.io.RandomAccessFile;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.channels.FileChannel;
import java.nio.charset.StandardCharsets;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Extracts one CFF-flavoured face from an OpenType font collection (.ttc) as a
 * standalone .otf file.
 *
 * Apache FOP can read TrueType flavours of a TTC (TTFFile), but not CFF faces
 * (OTFFile delegates to Fontbox's CFFParser, which rejects a 'ttcf' file).
 * Rewriting the selected face's table directory and tables into a normal OTTO
 * file lets FOP's OTFFile load it like any other CFF OpenType font.
 */
public final class CffTtcExtractor {

    private static final Map<String, File> EXTRACTED = new HashMap<>();

    private CffTtcExtractor() {
    }

    /**
     * Returns a temporary standalone .otf file for the collection face whose
     * full name (name ID 4) is +fullName+, or null when the file is not a
     * 'ttcf' collection, the face is missing, or the face has no CFF table.
     */
    public static synchronized File extractFace(File ttcFile, String fullName) {
        if (ttcFile == null || fullName == null) {
            return null;
        }
        String key = ttcFile.getAbsolutePath() + '\n' + fullName;
        File cached = EXTRACTED.get(key);
        if (cached != null && cached.isFile()) {
            return cached;
        }
        try {
            File out = doExtract(ttcFile, fullName);
            if (out != null) {
                out.deleteOnExit();
                EXTRACTED.put(key, out);
                return out;
            }
        } catch (IOException | RuntimeException ex) {
            // not extractable: the caller reports the file as cannot be loaded
        }
        return null;
    }

    private static File doExtract(File ttcFile, String fullName) throws IOException {
        try (RandomAccessFile raf = new RandomAccessFile(ttcFile, "r")) {
            byte[] tag = new byte[4];
            raf.readFully(tag);
            if (!"ttcf".equals(new String(tag, StandardCharsets.ISO_8859_1))) {
                return null;
            }
            raf.readInt(); // version
            int numFonts = raf.readInt();
            if (numFonts <= 0) {
                return null;
            }
            long[] offsets = new long[numFonts];
            for (int i = 0; i < numFonts; i++) {
                offsets[i] = Integer.toUnsignedLong(raf.readInt());
            }
            for (long faceOffset : offsets) {
                List<TableRecord> tables = readTableRecords(raf, faceOffset);
                if (tables == null) {
                    continue;
                }
                boolean hasCff = false;
                TableRecord nameTable = null;
                for (TableRecord table : tables) {
                    if ("CFF ".equals(table.tagName())) {
                        hasCff = true;
                    } else if ("name".equals(table.tagName())) {
                        nameTable = table;
                    }
                }
                if (!hasCff || nameTable == null) {
                    continue;
                }
                if (!hasFullName(raf, nameTable, fullName)) {
                    continue;
                }
                return writeFace(ttcFile, tables);
            }
        }
        return null;
    }

    private static List<TableRecord> readTableRecords(RandomAccessFile raf, long offset) throws IOException {
        raf.seek(offset);
        byte[] version = new byte[4];
        raf.readFully(version);
        if (!"OTTO".equals(new String(version, StandardCharsets.ISO_8859_1))) {
            return null;
        }
        int numTables = raf.readUnsignedShort();
        raf.skipBytes(6); // searchRange, entrySelector, rangeShift
        List<TableRecord> tables = new ArrayList<>(numTables);
        for (int i = 0; i < numTables; i++) {
            TableRecord record = new TableRecord();
            record.tag = new byte[4];
            raf.readFully(record.tag);
            record.checksum = Integer.toUnsignedLong(raf.readInt());
            record.offset = Integer.toUnsignedLong(raf.readInt());
            record.length = Integer.toUnsignedLong(raf.readInt());
            tables.add(record);
        }
        return tables;
    }

    // FOP's TTFFile.readName picks the full name (name ID 4) from platform 1
    // or 3 (encoding 0/1); a Windows Unicode (3, 1033) record wins. Match
    // that selection so the face chosen is the one FOP would select.
    private static boolean hasFullName(RandomAccessFile raf, TableRecord nameTable, String fullName)
            throws IOException {
        raf.seek(nameTable.offset);
        raf.readUnsignedShort(); // format
        int count = raf.readUnsignedShort();
        int stringOffset = raf.readUnsignedShort();
        String resolved = "";
        for (int i = 0; i < count; i++) {
            int platformID = raf.readUnsignedShort();
            int encodingID = raf.readUnsignedShort();
            int languageID = raf.readUnsignedShort();
            int nameID = raf.readUnsignedShort();
            int length = raf.readUnsignedShort();
            int offset = raf.readUnsignedShort();
            if (nameID != 4) {
                continue;
            }
            if (!((platformID == 1 || platformID == 3) && (encodingID == 0 || encodingID == 1))) {
                continue;
            }
            long position = raf.getFilePointer();
            byte[] bytes = new byte[length];
            raf.seek(nameTable.offset + stringOffset + offset);
            raf.readFully(bytes);
            raf.seek(position);
            String text = decodeName(bytes, platformID);
            if (resolved.isEmpty() || (platformID == 3 && languageID == 1033)) {
                resolved = text;
            }
        }
        return fullName.equals(resolved);
    }

    private static String decodeName(byte[] bytes, int platformID) {
        if (platformID == 3) {
            return new String(bytes, StandardCharsets.UTF_16BE);
        }
        return new String(bytes, StandardCharsets.ISO_8859_1);
    }

    private static File writeFace(File ttcFile, List<TableRecord> tables) throws IOException {
        List<TableRecord> sorted = new ArrayList<>(tables);
        sorted.sort(Comparator.comparing(TableRecord::tagName));
        int numTables = sorted.size();
        int entrySelector = 31 - Integer.numberOfLeadingZeros(numTables);
        int searchRange = (1 << entrySelector) * 16;
        int rangeShift = numTables * 16 - searchRange;
        long headerSize = 12L + 16L * numTables;
        long dataStart = (headerSize + 3L) & ~3L;

        List<Long> newOffsets = new ArrayList<>(numTables);
        long position = dataStart;
        for (TableRecord record : sorted) {
            newOffsets.add(position);
            position += (record.length + 3L) & ~3L;
        }

        File out = File.createTempFile("mn2pdf-ttc-", ".otf");
        boolean ok = false;
        try (FileChannel in = FileChannel.open(ttcFile.toPath(), StandardOpenOption.READ);
             FileChannel outChannel = FileChannel.open(out.toPath(),
                     StandardOpenOption.WRITE, StandardOpenOption.TRUNCATE_EXISTING)) {
            ByteBuffer header = ByteBuffer.allocate((int) dataStart).order(ByteOrder.BIG_ENDIAN);
            header.put("OTTO".getBytes(StandardCharsets.ISO_8859_1));
            header.putShort((short) numTables);
            header.putShort((short) searchRange);
            header.putShort((short) entrySelector);
            header.putShort((short) rangeShift);
            for (int i = 0; i < numTables; i++) {
                TableRecord record = sorted.get(i);
                header.put(record.tag);
                header.putInt((int) record.checksum);
                header.putInt((int) (long) newOffsets.get(i));
                header.putInt((int) record.length);
            }
            while (header.position() < dataStart) {
                header.put((byte) 0);
            }
            header.flip();
            while (header.hasRemaining()) {
                outChannel.write(header);
            }

            for (TableRecord record : sorted) {
                long sourcePosition = record.offset;
                long remaining = record.length;
                while (remaining > 0) {
                    long transferred = in.transferTo(sourcePosition, remaining, outChannel);
                    if (transferred <= 0) {
                        throw new IOException("truncated table " + record.tagName());
                    }
                    sourcePosition += transferred;
                    remaining -= transferred;
                }
                long padding = (4L - (record.length % 4L)) % 4L;
                if (padding > 0) {
                    outChannel.write(ByteBuffer.allocate((int) padding));
                }
            }
            ok = true;
        } finally {
            if (!ok) {
                out.delete();
            }
        }
        return out;
    }

    private static final class TableRecord {
        private byte[] tag;
        private long checksum;
        private long offset;
        private long length;

        private String tagName() {
            return new String(tag, StandardCharsets.ISO_8859_1);
        }
    }
}
