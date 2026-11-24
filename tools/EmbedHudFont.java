import java.io.*;
import java.awt.Font;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.tags.DefineFont3Tag;

// Embed actual bold outlines: no device-font substitution or bitmap glow.
public class EmbedHudFont {
    public static void main(String[] args) throws Exception {
        SWF swf;
        try (InputStream in = new FileInputStream(args[0])) { swf = new SWF(in, false); }
        DefineFont3Tag tag = new DefineFont3Tag(swf);
        tag.fontID = swf.getNextCharacterId();
        tag.fontName = "Roof HUD";
        tag.fontFlagsBold = true;
        tag.fontFlagsHasLayout = true;
        tag.fontBoundsTable = new java.util.ArrayList<>();
        tag.fontAdvanceTable = new java.util.ArrayList<>();
        tag.fontKerningTable = new java.util.ArrayList<>();
        Font font = Font.createFont(Font.TRUETYPE_FONT, new File(args[2]));
        java.awt.font.LineMetrics metrics = font.deriveFont(1024f).getLineMetrics("Hg", new java.awt.font.FontRenderContext(null,true,true));
        tag.fontAscent = Math.round(metrics.getAscent()*20);
        tag.fontDescent = Math.round(metrics.getDescent()*20);
        tag.fontLeading = Math.round(metrics.getLeading()*20);
        for (char c = 32; c < 127; c++) tag.addCharacter(c, font);
        tag.setModified(true);
        swf.addTag(1, tag);
        try (OutputStream out = new FileOutputStream(args[1])) { swf.saveTo(out); }
        System.out.println("Embedded Roof HUD bold font: " + tag.getCharacterCount() + " glyphs");
    }
}
