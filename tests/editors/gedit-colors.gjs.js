// tests/editors/gedit-colors.gjs.js — what GtkSourceView paints in a Ridgun file with ridgun.lang.
// usage: gjs tests/editors/gedit-colors.gjs.js <folder of ridgun.lang> <scheme> <file>
//   RIDGUN_GSV=5 reads it as GNOME Text Editor does (GtkSourceView 5); default 300 (gedit)
// prints, for each line, each painted piece as `text{#rrggbb}` (the colour of the style scheme).
// The API of gedit is libgedit-gtksourceview-300, the one gedit 48 loads.
// aspect: result
const version = imports.gi.GLib.getenv('RIDGUN_GSV') || '300';
imports.gi.versions.Gtk = version === '5' ? '4.0' : '3.0';
imports.gi.versions.GtkSource = version;
const { GLib, GtkSource } = imports.gi;
if (version === '5') GtkSource.init();
const [langDir, schemeId, file] = ARGV;
const text = new TextDecoder().decode(GLib.file_get_contents(file)[1]);
const lm = new GtkSource.LanguageManager();
lm.set_search_path([langDir, ...lm.get_search_path()]);
const lang = lm.get_language('ridgun');
if (!lang) { printerr('ridgun.lang did not load'); imports.system.exit(1); }
const buffer = new GtkSource.Buffer({ language: lang });
const scheme = GtkSource.StyleSchemeManager.get_default().get_scheme(schemeId);
buffer.set_style_scheme(scheme);
buffer.set_text(text, -1);
buffer.ensure_highlight(buffer.get_start_iter(), buffer.get_end_iter());
const colour = (iter) => {
  let c = null;
  for (const tag of iter.get_tags()) {
    if (tag.foreground_set) {
      const v = tag.foreground_rgba;
      c = '#' + [v.red, v.green, v.blue].map((x) => Math.round(x * 255).toString(16).padStart(2, '0')).join('');
    }
  }
  return c;
};
text.split('\n').forEach((line, ln) => {
  let out = '', cur = null, piece = '';
  const flush = () => { if (piece) out += cur ? piece.replace(/(\s*)$/, `{${cur}}$1`) : piece; piece = ''; };
  const chars = [...line];
  chars.forEach((ch, i) => {
    const r = buffer.get_iter_at_line_offset(ln, i);
    const c = colour(Array.isArray(r) ? r[1] : r);
    if (c !== cur || /\s/.test(ch)) { flush(); cur = c; }
    piece += ch;
  });
  flush();
  print(out);
});
