# src/main/ridgun/stable/borrowed.ridgun: function reference

Source: `src/main/ridgun/stable/borrowed.ridgun` (module `borrowed`, 1.1.68.155). It imports nothing; stable/main.ridgun and lineedit.ridgun import it.

## (top of file)
The functions of the libraries `str`, `list`, `cli` and `io` of .stable/deps that stable and lineedit call, with the functions those call (37), each as its library writes it. Those libraries declare names that start with the word of their own module, which ADR-0028 rule 2 refuses, and while `str` or `list` is a module in sight the built-ins `str len` and `list dir` read as names of that module. The libraries belong to their own project, so stable imports none of them (ASSUMPTIONS A120). When the libraries keep rule 2, stable imports them again and this file goes.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `is ascii space _` | 16 | As `is ascii space _` of .stable/deps/str.ridgunlib writes it. |  |
| `str index of from _ _ _ _ _` | 20 | As `str index of from _ _ _ _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `str index of _ _` | 27 | As `str index of _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `str ends with _ _` | 31 | As `str ends with _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `first non space idx _ _ _` | 41 | As `first non space idx _ _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `last non space end _ _` | 47 | As `last non space end _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `str trim _` | 53 | As `str trim _` of .stable/deps/str.ridgunlib writes it. |  |
| `str replace _ _ _` | 63 | As `str replace _ _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `str split chars _ _ _ _` | 68 | As `str split chars _ _ _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `str split onech loop _ _ _ _ _ _` | 73 | As `str split onech loop _ _ _ _ _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `str split loop _ _ _ _ _ _ _ _` | 82 | As `str split loop _ _ _ _ _ _ _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `str split _ _` | 91 | As `str split _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `str repeat loop _ _ _` | 99 | As `str repeat loop _ _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `str repeat _ _` | 105 | As `str repeat _ _` of .stable/deps/str.ridgunlib writes it. |  |
| `list nth _ _` | 112 | As `list nth _ _` of .stable/deps/list.ridgunlib writes it. |  |
| `l dedup strs _ _` | 115 | As `l dedup strs _ _` of .stable/deps/list.ridgunlib writes it. |  |
| `list str dedup _` | 121 | As `list str dedup _` of .stable/deps/list.ridgunlib writes it. |  |
| `list sort texts _` | 125 | As `list sort texts _` of .stable/deps/list.ridgunlib writes it. |  |
| `cl str contains char _ _ _ _` | 130 | As `cl str contains char _ _ _ _` of .stable/deps/cli.ridgunlib writes it. |  |
| `cl is bundled short _ _` | 136 | As `cl is bundled short _ _` of .stable/deps/cli.ridgunlib writes it. |  |
| `cl list contains str _ _` | 145 | As `cl list contains str _ _` of .stable/deps/cli.ridgunlib writes it. |  |
| `cli has flag _ _ _` | 151 | As `cli has flag _ _ _` of .stable/deps/cli.ridgunlib writes it. |  |
| `cl is flag tok _` | 160 | As `cl is flag tok _` of .stable/deps/cli.ridgunlib writes it. |  |
| `cli positionals with opts _ _` | 166 | As `cli positionals with opts _ _` of .stable/deps/cli.ridgunlib writes it. |  |
| `cli positionals _` | 178 | As `cli positionals _` of .stable/deps/cli.ridgunlib writes it. |  |
| `env get or _ _` | 181 | As `env get or _ _` of .stable/deps/cli.ridgunlib writes it. |  |
| `file exists _` | 189 | As `file exists _` of .stable/deps/io.ridgunlib writes it. |  |
| `is file _` | 194 | As `is file _` of .stable/deps/io.ridgunlib writes it. |  |
| `is dir _` | 201 | As `is dir _` of .stable/deps/io.ridgunlib writes it. |  |
| `is symlink _` | 208 | As `is symlink _` of .stable/deps/io.ridgunlib writes it. |  |
| `file mode _` | 217 | As `file mode _` of .stable/deps/io.ridgunlib writes it. |  |
| `has unsafe posix char _ _ _` | 227 | As `has unsafe posix char _ _ _` of .stable/deps/posix.ridgunlib writes it. |  |
| `is safe posix path _` | 234 | As `is safe posix path _` of .stable/deps/posix.ridgunlib writes it. |  |
| `lstat exists _` | 239 | As `lstat exists _` of .stable/deps/posix.ridgunlib writes it. |  |
| `lstat kind _` | 242 | As `lstat kind _` of .stable/deps/posix.ridgunlib writes it. |  |
| `lstat mode _` | 245 | As `lstat mode _` of .stable/deps/posix.ridgunlib writes it. |  |
| `lstat symlink target _` | 248 | As `lstat symlink target _` of .stable/deps/posix.ridgunlib writes it. |  |
