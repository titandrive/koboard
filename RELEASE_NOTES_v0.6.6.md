## Keyboards no longer lose typed characters

KOBoard v0.6.6 fixes characters (most often spaces) going missing while typing
with some Android keyboards, such as the Boox keyboard.

Some keyboards send certain characters as key presses instead of text. KOBoard
passed those key presses on to KOReader, which ignores a plain character key, so
the character was lost. KOBoard now types those characters into the text field.
Enter, Backspace and the arrow keys behave as before. Thanks to bomberstudios
for reporting this and pointing to the cause.

The in-plugin updater also now unpacks updates with Android's own unzip first,
which fixes updating on KOReader builds whose built-in unzip fails on some ZIPs.
