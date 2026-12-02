package org.koreader.koboard;

import android.text.Editable;
import android.text.Selection;
import android.text.TextUtils;
import android.util.Base64;
import android.view.KeyCharacterMap;
import android.view.KeyEvent;
import android.view.View;
import android.view.inputmethod.BaseInputConnection;
import android.view.inputmethod.ExtractedText;
import android.view.inputmethod.ExtractedTextRequest;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;

public class KOBoardIC extends BaseInputConnection {
    private final File actionFile;
    private final File actionTempFile;
    private boolean synchronizing;

    public KOBoardIC(View targetView, File extFilesDir) {
        super(targetView, true);
        this.actionFile = new File(extFilesDir, "koboard_input");
        this.actionTempFile = new File(extFilesDir, "koboard_input.tmp");
    }

    private synchronized void publish(String action) {
        try {
            FileWriter writer = new FileWriter(actionTempFile, false);
            writer.write(action);
            writer.write("\n");
            writer.close();
            if (!actionTempFile.renameTo(actionFile)) {
                // Some Java implementations do not replace an existing target.
                // Lua only renames actionFile away, so a brief missing target is
                // safe: the next poll will claim this complete snapshot.
                actionFile.delete();
                actionTempFile.renameTo(actionFile);
            }
        } catch (IOException ignored) {
        }
    }

    public void setEditorState(String text, int selectionStart, int selectionEnd) {
        Editable editable = getEditable();
        if (editable == null) return;
        synchronizing = true;
        editable.replace(0, editable.length(), text == null ? "" : text);
        int start = Math.max(0, Math.min(selectionStart, editable.length()));
        int end = Math.max(0, Math.min(selectionEnd, editable.length()));
        Selection.setSelection(editable, start, end);
        synchronizing = false;
    }

    private void emitState() {
        if (synchronizing) return;
        Editable editable = getEditable();
        if (editable == null) return;
        int start = Selection.getSelectionStart(editable);
        int end = Selection.getSelectionEnd(editable);
        if (start < 0) start = editable.length();
        if (end < 0) end = start;
        String encoded = Base64.encodeToString(
            editable.toString().getBytes(java.nio.charset.StandardCharsets.UTF_8),
            Base64.NO_WRAP
        );
        publish("ST:" + start + ":" + end + ":" + encoded);
    }

    @Override
    public boolean commitText(CharSequence text, int newCursorPosition) {
        synchronizing = true;
        boolean handled = super.commitText(text, newCursorPosition);
        synchronizing = false;
        emitState();
        return handled;
    }

    @Override
    public boolean setComposingText(CharSequence text, int newCursorPosition) {
        synchronizing = true;
        boolean handled = super.setComposingText(text, newCursorPosition);
        synchronizing = false;
        emitState();
        return handled;
    }

    @Override
    public boolean finishComposingText() {
        boolean handled = super.finishComposingText();
        emitState();
        return handled;
    }

    @Override
    public CharSequence getTextBeforeCursor(int n, int flags) {
        return super.getTextBeforeCursor(n, flags);
    }

    @Override
    public CharSequence getTextAfterCursor(int n, int flags) {
        return super.getTextAfterCursor(n, flags);
    }

    @Override
    public CharSequence getSelectedText(int flags) {
        return super.getSelectedText(flags);
    }

    @Override
    public int getCursorCapsMode(int reqModes) {
        Editable editable = getEditable();
        if (editable == null) return 0;
        int cursor = Selection.getSelectionStart(editable);
        if (cursor < 0) cursor = editable.length();
        return TextUtils.getCapsMode(editable, cursor, reqModes);
    }

    @Override
    public ExtractedText getExtractedText(ExtractedTextRequest request, int flags) {
        Editable editable = getEditable();

        ExtractedText result = new ExtractedText();
        result.text = editable == null ? "" : editable.toString();
        result.startOffset = 0;
        result.partialStartOffset = -1;
        result.partialEndOffset = -1;

        if (editable != null) {
            int selectionStart = Selection.getSelectionStart(editable);
            int selectionEnd = Selection.getSelectionEnd(editable);

            result.selectionStart = selectionStart >= 0
                ? selectionStart
                : editable.length();

            result.selectionEnd = selectionEnd >= 0
                ? selectionEnd
                : editable.length();
        } else {
            result.selectionStart = 0;
            result.selectionEnd = 0;
        }

        return result;
    }

    @Override
    public boolean deleteSurroundingText(int beforeLength, int afterLength) {
        synchronizing = true;
        boolean handled = super.deleteSurroundingText(beforeLength, afterLength);
        synchronizing = false;
        emitState();
        return handled;
    }

    @Override
    public boolean deleteSurroundingTextInCodePoints(int beforeLength, int afterLength) {
        synchronizing = true;
        boolean handled = super.deleteSurroundingTextInCodePoints(beforeLength, afterLength);
        synchronizing = false;
        emitState();
        return handled;
    }

    @Override
    public boolean setSelection(int start, int end) {
        boolean handled = super.setSelection(start, end);
        emitState();
        return handled;
    }

    // The printable character a key event types, or null. Control characters
    // (Enter, Tab...) and dead keys are left to KOReader as before.
    private static String typedText(KeyEvent event) {
        if (event.getAction() == KeyEvent.ACTION_MULTIPLE
                && event.getKeyCode() == KeyEvent.KEYCODE_UNKNOWN) {
            String chars = event.getCharacters();
            return TextUtils.isEmpty(chars) ? null : chars;
        }
        int unicode = event.getUnicodeChar(event.getMetaState());
        if (unicode == 0 || (unicode & KeyCharacterMap.COMBINING_ACCENT) != 0) return null;
        if (Character.isISOControl(unicode)) return null;
        return new String(Character.toChars(unicode));
    }

    @Override
    public boolean sendKeyEvent(KeyEvent event) {
        if (event != null
                && event.getKeyCode() == KeyEvent.KEYCODE_DEL
                && event.getAction() == KeyEvent.ACTION_DOWN) {
            synchronizing = true;
            boolean handled = super.deleteSurroundingText(1, 0);
            synchronizing = false;
            emitState();
            return handled;
        }
        // Many keyboards (Boox's among them) send some characters, often the
        // space, as key events rather than committed text. The default sends
        // those to the window's input queue, which NativeActivity hands to
        // KOReader's native input, where a plain character key does nothing:
        // the character was lost. Type it into the editor instead.
        if (event != null) {
            String typed = typedText(event);
            if (typed != null) {
                if (event.getAction() == KeyEvent.ACTION_UP) return true;
                int repeat = event.getAction() == KeyEvent.ACTION_DOWN ? 1 : Math.max(1, event.getRepeatCount());
                StringBuilder text = new StringBuilder();
                for (int i = 0; i < repeat; i++) text.append(typed);
                return commitText(text, 1);
            }
        }
        return super.sendKeyEvent(event);
    }
}
