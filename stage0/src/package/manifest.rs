//! Parser for the documented core subset of `andlang.toml` ([pkg.manifest]).

use std::error::Error;
use std::fmt;

/// Parsed package manifest metadata and local path dependencies.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct Manifest {
    pub package: PackageMetadata,
    pub dependencies: Vec<PathDependency>,
    /// Dependencies another tool builds (D025); the compiler does not
    /// resolve them.
    pub providers: Vec<ProviderDependency>,
}

/// Metadata from the `[package]` table.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct PackageMetadata {
    pub name: String,
    pub version: String,
    pub edition: String,
    /// Package targets explicitly listed by `kind`; `None` means infer targets.
    pub kind: Option<Vec<PackageKind>>,
}

/// Core package targets listed by the optional `kind` array.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum PackageKind {
    Library,
    Binary,
}

/// A dependency whose source is a package directory on the local filesystem.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct PathDependency {
    pub name: String,
    pub path: String,
}

/// A dependency built by another tool, named by `provider` (D025): today
/// only `cargo`. The compiler records it and does not resolve it as an
/// Andlang package; a build driver builds it and supplies the link inputs.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ProviderDependency {
    pub name: String,
    pub provider: String,
    /// A local package of the provider, or else
    pub path: Option<String>,
    /// a package from the provider's registry, with a version requirement.
    pub package: Option<String>,
    pub version: Option<String>,
    pub features: Vec<String>,
    pub import: Vec<String>,
}

/// A location-aware manifest parse or validation failure.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct ManifestError {
    pub line: usize,
    pub column: usize,
    pub message: String,
}

impl fmt::Display for ManifestError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{}:{}: {}", self.line, self.column, self.message)
    }
}

impl Error for ManifestError {}

/// Parse the core `[package]` metadata and simple `[dependencies]` path tables.
///
/// Git dependencies, other manifest tables, and extension keys are rejected
/// rather than ignored, with one exception: a `[workspace]` table is read
/// past and not interpreted, since a build driver owns its meaning (D029).
/// Strings use TOML basic-string escapes. A leading byte order mark is
/// ignored, as in a source file.
pub fn parse_manifest(input: &str) -> Result<Manifest, ManifestError> {
    Parser::new(input).parse()
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
enum Section {
    Package,
    Dependencies,
    Workspace,
}

#[derive(Default)]
struct PackageFields {
    name: Option<String>,
    version: Option<String>,
    edition: Option<String>,
    kind: Option<Vec<PackageKind>>,
}

struct Parser<'a> {
    input: &'a str,
    pos: usize,
    section: Option<Section>,
    package_seen: bool,
    dependencies_seen: bool,
    workspace_seen: bool,
    package: PackageFields,
    dependencies: Vec<PathDependency>,
    providers: Vec<ProviderDependency>,
}

impl<'a> Parser<'a> {
    fn new(input: &'a str) -> Self {
        Self {
            input: input.strip_prefix('\u{feff}').unwrap_or(input),
            pos: 0,
            section: None,
            package_seen: false,
            dependencies_seen: false,
            workspace_seen: false,
            package: PackageFields::default(),
            dependencies: Vec::new(),
            providers: Vec::new(),
        }
    }

    fn parse(mut self) -> Result<Manifest, ManifestError> {
        while self.skip_empty_lines() {
            if self.peek() == Some(b'[') {
                self.parse_table()?;
            } else {
                self.parse_assignment(self.section.ok_or_else(|| {
                    self.make_error(self.pos, "key-value entries must be inside a supported table")
                })?)?;
            }
        }
        self.finish()
    }

    fn finish(self) -> Result<Manifest, ManifestError> {
        let Self { input, package_seen, package, dependencies, providers, .. } = self;
        if !package_seen {
            return Err(error_at(input, 0, "missing required [package] table"));
        }
        let package = PackageMetadata {
            name: required_field(input, package.name, "package.name")?,
            version: required_field(input, package.version, "package.version")?,
            edition: required_field(input, package.edition, "package.edition")?,
            kind: package.kind,
        };
        Ok(Manifest { package, dependencies, providers })
    }

    fn parse_table(&mut self) -> Result<(), ManifestError> {
        let start = self.pos;
        self.expect(b'[')?;
        self.skip_horizontal_space();
        let name = self.parse_key()?;
        self.skip_horizontal_space();
        self.expect(b']')?;
        self.finish_line()?;
        self.section = Some(match name.as_str() {
            "package" => {
                if std::mem::replace(&mut self.package_seen, true) {
                    return self.fail_at(start, "duplicate [package] table");
                }
                Section::Package
            }
            "dependencies" => {
                if std::mem::replace(&mut self.dependencies_seen, true) {
                    return self.fail_at(start, "duplicate [dependencies] table");
                }
                Section::Dependencies
            }
            "workspace" => {
                if std::mem::replace(&mut self.workspace_seen, true) {
                    return self.fail_at(start, "duplicate [workspace] table");
                }
                Section::Workspace
            }
            _ => return self.fail_at(start, format!("unsupported table `[{name}]`")),
        });
        Ok(())
    }

    fn parse_assignment(&mut self, section: Section) -> Result<(), ManifestError> {
        let key_offset = self.pos;
        let key = self.parse_key()?;
        self.skip_horizontal_space();
        self.expect(b'=')?;
        self.skip_horizontal_space();
        match section {
            Section::Package => self.parse_package_field(&key, key_offset)?,
            Section::Dependencies => self.parse_dependency(&key, key_offset)?,
            Section::Workspace => self.skip_value()?,
        }
        self.finish_line()
    }

    /// A value of the `[workspace]` table, which the compiler reads past
    /// and does not interpret: a string, a bare word such as a number or
    /// `true`, or an array or inline table of such values.
    fn skip_value(&mut self) -> Result<(), ManifestError> {
        match self.peek() {
            Some(b'"') => self.parse_string().map(|_| ()),
            Some(b'[') => self.skip_array(),
            Some(b'{') => self.skip_inline_table(),
            _ => self.skip_bare_value(),
        }
    }

    /// An array of values, which may span lines.
    fn skip_array(&mut self) -> Result<(), ManifestError> {
        self.pos += 1;
        loop {
            self.skip_array_space();
            if self.peek() == Some(b']') {
                self.pos += 1;
                return Ok(());
            }
            self.skip_value()?;
            self.skip_array_space();
            match self.peek() {
                Some(b',') => self.pos += 1,
                Some(b']') => {}
                _ => return self.fail("expected `,` or `]` in an array"),
            }
        }
    }

    fn skip_inline_table(&mut self) -> Result<(), ManifestError> {
        self.pos += 1;
        self.skip_horizontal_space();
        if self.peek() == Some(b'}') {
            self.pos += 1;
            return Ok(());
        }
        loop {
            self.skip_horizontal_space();
            self.parse_key()?;
            self.skip_horizontal_space();
            self.expect(b'=')?;
            self.skip_horizontal_space();
            self.skip_value()?;
            self.skip_horizontal_space();
            match self.peek() {
                Some(b',') => self.pos += 1,
                Some(b'}') => {
                    self.pos += 1;
                    return Ok(());
                }
                _ => return self.fail("expected `,` or `}` in an inline table"),
            }
        }
    }

    /// A run of bytes up to a space, a line end, a comment or the `,`, `]`
    /// or `}` that ends it in an array or inline table.
    fn skip_bare_value(&mut self) -> Result<(), ManifestError> {
        let start = self.pos;
        while self.peek().is_some_and(|byte| !is_value_end(byte)) {
            self.pos += 1;
        }
        if self.pos == start {
            return self.fail("expected a value");
        }
        Ok(())
    }

    fn parse_package_field(&mut self, key: &str, offset: usize) -> Result<(), ManifestError> {
        match key {
            "name" => self.set_package_string(key, offset),
            "version" => self.set_package_string(key, offset),
            "edition" => self.set_package_string(key, offset),
            "kind" => {
                if self.package.kind.is_some() {
                    return self.fail_at(offset, "duplicate package key `kind`");
                }
                self.package.kind = Some(self.parse_kinds()?);
                Ok(())
            }
            _ => self.fail_at(offset, format!("unsupported [package] key `{key}`")),
        }
    }

    fn set_package_string(&mut self, key: &str, offset: usize) -> Result<(), ManifestError> {
        let seen = match key {
            "name" => self.package.name.is_some(),
            "version" => self.package.version.is_some(),
            _ => self.package.edition.is_some(),
        };
        if seen {
            return self.fail_at(offset, format!("duplicate package key `{key}`"));
        }
        let value = self.parse_string()?;
        if value.is_empty() {
            return self.fail_at(offset, format!("package `{key}` must not be empty"));
        }
        match key {
            "name" => self.package.name = Some(value),
            "version" => self.package.version = Some(value),
            _ => self.package.edition = Some(value),
        }
        Ok(())
    }

    fn parse_kinds(&mut self) -> Result<Vec<PackageKind>, ManifestError> {
        let start = self.pos;
        self.expect(b'[').map_err(|_| {
            self.make_error(start, "unsupported `kind` value; expected an array of `lib`/`bin` strings")
        })?;
        let mut kinds = Vec::new();
        self.skip_array_space();
        if self.peek() == Some(b']') {
            return self.fail("package `kind` must contain at least one target");
        }
        loop {
            let offset = self.pos;
            let value = self.parse_string()?;
            let kind = match value.as_str() {
                "lib" => PackageKind::Library,
                "bin" => PackageKind::Binary,
                _ => return self.fail_at(offset, format!("unsupported package kind `{value}`")),
            };
            if kinds.contains(&kind) {
                return self.fail_at(offset, format!("duplicate package kind `{value}`"));
            }
            kinds.push(kind);
            self.skip_array_space();
            match self.peek() {
                Some(b']') => {
                    self.pos += 1;
                    return Ok(kinds);
                }
                Some(b',') => {
                    self.pos += 1;
                    self.skip_array_space();
                    if self.peek() == Some(b']') {
                        self.pos += 1;
                        return Ok(kinds);
                    }
                }
                _ => return self.fail("expected `,` or `]` in package `kind` array"),
            }
        }
    }

    fn parse_dependency(&mut self, name: &str, offset: usize) -> Result<(), ManifestError> {
        if self.dependencies.iter().any(|dependency| dependency.name == name)
            || self.providers.iter().any(|dependency| dependency.name == name)
        {
            return self.fail_at(offset, format!("duplicate dependency `{name}`"));
        }
        if self.has_provider_key() {
            let provider = self.parse_provider_table(name)?;
            self.providers.push(provider);
            return Ok(());
        }
        let path = self.parse_path_table()?;
        self.dependencies.push(PathDependency { name: name.to_owned(), path });
        Ok(())
    }

    /// Whether the inline table at the cursor has a `provider` key, in any
    /// position; the cursor does not move.
    fn has_provider_key(&mut self) -> bool {
        let start = self.pos;
        let found = self.scan_for_provider_key();
        self.pos = start;
        found
    }

    /// Reads the keys of the inline table at the cursor up to a `provider`
    /// key. It stops at the first thing it cannot read, which the parser
    /// chosen for the table then reports.
    fn scan_for_provider_key(&mut self) -> bool {
        if self.peek() != Some(b'{') {
            return false;
        }
        self.pos += 1;
        loop {
            self.skip_horizontal_space();
            match self.parse_key() {
                Ok(key) if key == "provider" => return true,
                Ok(_) => {}
                Err(_) => return false,
            }
            self.skip_horizontal_space();
            if self.expect(b'=').is_err() {
                return false;
            }
            self.skip_horizontal_space();
            let value = if self.peek() == Some(b'[') {
                self.parse_string_array("").map(|_| ())
            } else {
                self.parse_string().map(|_| ())
            };
            self.skip_horizontal_space();
            if value.is_err() || self.peek() != Some(b',') {
                return false;
            }
            self.pos += 1;
        }
    }

    /// `{ provider = "cargo", path = "..." }` or `{ provider = "cargo",
    /// package = "...", version = "..." }`, optionally with `features` and
    /// `import` arrays of strings (D025).
    fn parse_provider_table(&mut self, name: &str) -> Result<ProviderDependency, ManifestError> {
        let start = self.pos;
        self.expect(b'{')?;
        let mut dependency = ProviderDependency {
            name: name.to_owned(),
            provider: String::new(),
            path: None,
            package: None,
            version: None,
            features: Vec::new(),
            import: Vec::new(),
        };
        let mut seen: Vec<String> = Vec::new();
        loop {
            self.skip_horizontal_space();
            let key_offset = self.pos;
            let key = self.parse_key()?;
            if seen.contains(&key) {
                return self.fail_at(key_offset, format!("duplicate dependency key `{key}`"));
            }
            seen.push(key.clone());
            self.skip_horizontal_space();
            self.expect(b'=')?;
            self.skip_horizontal_space();
            self.parse_provider_value(&mut dependency, &key, key_offset)?;
            self.skip_horizontal_space();
            match self.peek() {
                Some(b',') => self.pos += 1,
                Some(b'}') => {
                    self.pos += 1;
                    break;
                }
                _ => return self.fail("expected `,` or `}` in a dependency table"),
            }
        }
        match (&dependency.path, &dependency.package) {
            (Some(_), Some(_)) => {
                self.fail_at(start, "a provider dependency takes `path` or `package`, not both")
            }
            (None, None) => self.fail_at(start, "a provider dependency needs `path` or `package`"),
            (Some(_), None) if dependency.version.is_some() => {
                self.fail_at(start, "`version` applies to a `package` dependency, not a `path` one")
            }
            // Without one, what is built depends on the day it is built.
            (None, Some(_)) if dependency.version.is_none() => {
                self.fail_at(start, "a `package` provider dependency needs a `version`")
            }
            _ => Ok(dependency),
        }
    }

    /// The value of `key` in a provider dependency table, stored in
    /// `dependency`.
    fn parse_provider_value(
        &mut self,
        dependency: &mut ProviderDependency,
        key: &str,
        key_offset: usize,
    ) -> Result<(), ManifestError> {
        if key == "features" || key == "import" {
            let values = self.parse_string_array(key)?;
            if key == "features" {
                dependency.features = values;
            } else {
                dependency.import = values;
            }
            return Ok(());
        }
        if !matches!(key, "provider" | "path" | "package" | "version") {
            return self.fail_at(
                key_offset,
                format!(
                    "unsupported dependency key `{key}`; a provider dependency takes `provider`, `path`, `package`, `version`, `features` and `import`"
                ),
            );
        }
        let value_offset = self.pos;
        let value = self.parse_string().map_err(|_| {
            self.make_error(value_offset, format!("dependency `{key}` must be a quoted string"))
        })?;
        if value.is_empty() {
            return self.fail_at(value_offset, format!("dependency `{key}` must not be empty"));
        }
        match key {
            "provider" if value != "cargo" => {
                return self.fail_at(
                    value_offset,
                    format!("unsupported provider `{value}`; the only provider is `cargo`"),
                );
            }
            "provider" => dependency.provider = value,
            "path" => dependency.path = Some(value),
            "package" => dependency.package = Some(value),
            _ => dependency.version = Some(value),
        }
        Ok(())
    }

    fn parse_string_array(&mut self, key: &str) -> Result<Vec<String>, ManifestError> {
        let start = self.pos;
        self.expect(b'[')
            .map_err(|_| self.make_error(start, format!("dependency `{key}` must be an array of strings")))?;
        let mut values = Vec::new();
        self.skip_array_space();
        if self.peek() == Some(b']') {
            self.pos += 1;
            return Ok(values);
        }
        loop {
            let offset = self.pos;
            let value = self.parse_string().map_err(|_| {
                self.make_error(offset, format!("dependency `{key}` must be an array of strings"))
            })?;
            values.push(value);
            self.skip_array_space();
            match self.peek() {
                Some(b']') => {
                    self.pos += 1;
                    return Ok(values);
                }
                Some(b',') => {
                    self.pos += 1;
                    self.skip_array_space();
                    if self.peek() == Some(b']') {
                        self.pos += 1;
                        return Ok(values);
                    }
                }
                _ => return self.fail(format!("expected `,` or `]` in dependency `{key}`")),
            }
        }
    }

    fn parse_path_table(&mut self) -> Result<String, ManifestError> {
        let start = self.pos;
        if self.peek() != Some(b'{') {
            return self.fail_at(start, "unsupported dependency form; expected `{ path = \"...\" }`");
        }
        self.pos += 1;
        self.skip_horizontal_space();
        let key_offset = self.pos;
        let key = self.parse_key()?;
        if key == "git" {
            return self.fail_at(key_offset, "git dependencies are not supported by the core profile");
        }
        if key != "path" {
            return self.fail_at(
                key_offset,
                format!("unsupported dependency key `{key}`; core supports `path` only"),
            );
        }
        self.skip_horizontal_space();
        self.expect(b'=')?;
        self.skip_horizontal_space();
        let path_offset = self.pos;
        let path = self
            .parse_string()
            .map_err(|_| self.make_error(path_offset, "dependency `path` must be a quoted string"))?;
        if path.is_empty() {
            return self.fail_at(path_offset, "dependency `path` must not be empty");
        }
        self.skip_horizontal_space();
        if self.peek() == Some(b',') {
            self.pos += 1;
            self.skip_horizontal_space();
            let extra_offset = self.pos;
            let extra = self.parse_key()?;
            if extra == "path" {
                return self.fail_at(extra_offset, "duplicate dependency key `path`");
            }
            if extra == "git" {
                return self.fail_at(extra_offset, "git dependencies are not supported by the core profile");
            }
            return self.fail_at(
                extra_offset,
                format!("unsupported dependency key `{extra}`; core supports `path` only"),
            );
        }
        self.expect(b'}')?;
        Ok(path)
    }

    fn parse_key(&mut self) -> Result<String, ManifestError> {
        let start = self.pos;
        while self.peek().is_some_and(is_key_byte) {
            self.pos += 1;
        }
        if self.pos == start {
            return self.fail("expected a bare key");
        }
        Ok(self.input[start..self.pos].to_owned())
    }

    fn parse_string(&mut self) -> Result<String, ManifestError> {
        let start = self.pos;
        if self.peek() != Some(b'"') {
            return self.fail_at(start, "expected a double-quoted string");
        }
        self.pos += 1;
        let mut result = String::new();
        while let Some(byte) = self.peek() {
            match byte {
                b'"' => {
                    self.pos += 1;
                    return Ok(result);
                }
                b'\\' => {
                    self.pos += 1;
                    self.parse_escape(&mut result)?;
                }
                b'\n' | b'\r' | 0..=0x1f | 0x7f => {
                    return self.fail("control character or newline in basic string")
                }
                _ => {
                    let ch = self.input[self.pos..].chars().next().expect("position is in input");
                    result.push(ch);
                    self.pos += ch.len_utf8();
                }
            }
        }
        self.fail_at(start, "unterminated string")
    }

    fn parse_escape(&mut self, output: &mut String) -> Result<(), ManifestError> {
        let escape = self.peek().ok_or_else(|| self.make_error(self.pos, "incomplete string escape"))?;
        self.pos += 1;
        match escape {
            b'"' => output.push('"'),
            b'\\' => output.push('\\'),
            b'b' => output.push('\u{0008}'),
            b't' => output.push('\t'),
            b'n' => output.push('\n'),
            b'f' => output.push('\u{000c}'),
            b'r' => output.push('\r'),
            b'u' => self.parse_unicode_escape(4, output)?,
            b'U' => self.parse_unicode_escape(8, output)?,
            _ => return self.fail_at(self.pos - 1, "unsupported string escape"),
        }
        Ok(())
    }

    fn parse_unicode_escape(&mut self, digits: usize, output: &mut String) -> Result<(), ManifestError> {
        let start = self.pos;
        let end = start.saturating_add(digits);
        let Some(hex) = self.input.as_bytes().get(start..end) else {
            return self.fail_at(start, "invalid Unicode escape");
        };
        if !hex.iter().all(u8::is_ascii_hexdigit) {
            return self.fail_at(start, "invalid Unicode escape");
        }
        let digits_text = self.input.get(start..end).expect("ASCII hex digits are UTF-8 boundaries");
        let value = u32::from_str_radix(digits_text, 16)
            .map_err(|_| self.make_error(start, "invalid Unicode escape"))?;
        let ch =
            char::from_u32(value).ok_or_else(|| self.make_error(start, "invalid Unicode scalar value"))?;
        output.push(ch);
        self.pos = end;
        Ok(())
    }

    fn skip_empty_lines(&mut self) -> bool {
        loop {
            self.skip_horizontal_space();
            if self.peek() == Some(b'#') {
                self.skip_comment();
            }
            if self.consume_newline() {
                continue;
            }
            return self.pos < self.input.len();
        }
    }

    fn skip_array_space(&mut self) {
        loop {
            match self.peek() {
                Some(b' ' | b'\t' | b'\r' | b'\n') => self.pos += 1,
                Some(b'#') => self.skip_comment(),
                _ => return,
            }
        }
    }

    fn skip_horizontal_space(&mut self) {
        while matches!(self.peek(), Some(b' ' | b'\t')) {
            self.pos += 1;
        }
    }

    fn finish_line(&mut self) -> Result<(), ManifestError> {
        self.skip_horizontal_space();
        if self.peek() == Some(b'#') {
            self.skip_comment();
        }
        if self.pos == self.input.len() || self.consume_newline() {
            Ok(())
        } else {
            self.fail("trailing input after manifest value")
        }
    }

    fn skip_comment(&mut self) {
        while !matches!(self.peek(), None | Some(b'\n' | b'\r')) {
            self.pos += 1;
        }
    }

    fn consume_newline(&mut self) -> bool {
        match self.peek() {
            Some(b'\n') => {
                self.pos += 1;
                true
            }
            Some(b'\r') => {
                self.pos += 1;
                if self.peek() == Some(b'\n') {
                    self.pos += 1;
                }
                true
            }
            _ => false,
        }
    }

    fn expect(&mut self, expected: u8) -> Result<(), ManifestError> {
        if self.peek() == Some(expected) {
            self.pos += 1;
            Ok(())
        } else {
            self.fail_at(self.pos, format!("expected `{}`", char::from(expected)))
        }
    }

    fn peek(&self) -> Option<u8> {
        self.input.as_bytes().get(self.pos).copied()
    }

    fn fail<T>(&self, message: impl Into<String>) -> Result<T, ManifestError> {
        self.fail_at(self.pos, message)
    }

    fn fail_at<T>(&self, offset: usize, message: impl Into<String>) -> Result<T, ManifestError> {
        Err(self.make_error(offset, message))
    }

    fn make_error(&self, offset: usize, message: impl Into<String>) -> ManifestError {
        error_at(self.input, offset, message)
    }
}

fn required_field(input: &str, value: Option<String>, name: &str) -> Result<String, ManifestError> {
    value.ok_or_else(|| error_at(input, 0, format!("missing required `{name}`")))
}

fn error_at(input: &str, offset: usize, message: impl Into<String>) -> ManifestError {
    let prefix = &input[..offset.min(input.len())];
    let line = prefix.bytes().filter(|byte| *byte == b'\n').count() + 1;
    let column = prefix.rsplit('\n').next().map_or(1, |last| last.chars().count() + 1);
    ManifestError { line, column, message: message.into() }
}

fn is_key_byte(byte: u8) -> bool {
    byte.is_ascii_alphanumeric() || matches!(byte, b'_' | b'-')
}

fn is_value_end(byte: u8) -> bool {
    matches!(byte, b' ' | b'\t' | b'\r' | b'\n' | b',' | b']' | b'}' | b'#')
}

#[cfg(test)]
mod tests {
    use super::{parse_manifest, Manifest, PackageKind};

    const EXAMPLE: &str = "[package]\nname = \"jsonfast\"\nversion = \"0.1.0\"\nedition = \"2027\"\nkind = [\"lib\", \"bin\"]\n\n[dependencies]\nutf8tools = { path = \"../tools\" }\n";

    fn error(source: &str) -> String {
        parse_manifest(source).unwrap_err().to_string()
    }

    fn minimal() -> &'static str {
        "[package]\nname = \"sample\"\nversion = \"1.2.3\"\nedition = \"2027\"\n"
    }

    #[test]
    fn parses_documented_package_and_path_dependency() {
        let parsed = parse_manifest(EXAMPLE).unwrap();
        assert_eq!(
            parsed,
            Manifest {
                package: super::PackageMetadata {
                    name: "jsonfast".into(),
                    version: "0.1.0".into(),
                    edition: "2027".into(),
                    kind: Some(vec![PackageKind::Library, PackageKind::Binary]),
                },
                dependencies: vec![super::PathDependency {
                    name: "utf8tools".into(),
                    path: "../tools".into(),
                }],
                providers: Vec::new(),
            }
        );
    }

    #[test]
    fn supports_quoted_delimiters_comments_crlf_and_multiline_kind_arrays() {
        let source = concat!(
            "# a comment with = and [brackets]\r\n",
            "[package] # table comment\r\n",
            "name = \"hash#equals=\" # outside string\r\n",
            "version = \"1=2#3\"\r\n",
            "edition = \"20#27\"\r\n",
            "kind = [\r\n # one kind\r\n \"bin\", \"lib\",\r\n]\r\n",
            "[dependencies]\r\n",
            "dep = { path = \"../dir/#part=1\" } # path comment\r\n",
        );
        let parsed = parse_manifest(source).unwrap();
        assert_eq!(parsed.package.name, "hash#equals=");
        assert_eq!(parsed.package.version, "1=2#3");
        assert_eq!(parsed.dependencies[0].path, "../dir/#part=1");
        assert_eq!(parsed.package.kind, Some(vec![PackageKind::Binary, PackageKind::Library]));
    }

    #[test]
    fn parses_basic_string_escapes_and_unicode() {
        let source =
            concat!("[package]\nname = \"a\\tb\\u0023c\"\n", "version = \"1\\\\2\"\nedition = \"2027\"\n",);
        let parsed = parse_manifest(source).unwrap();
        assert_eq!(parsed.package.name, "a\tb#c");
        assert_eq!(parsed.package.version, "1\\2");
    }

    #[test]
    fn kind_is_optional_and_dependency_table_may_be_empty() {
        let parsed = parse_manifest(&format!("{}\n[dependencies]\n", minimal())).unwrap();
        assert_eq!(parsed.package.kind, None);
        assert!(parsed.dependencies.is_empty());
    }

    #[test]
    fn rejects_unknown_tables_keys_and_git_dependencies() {
        assert!(error(&format!("{}\n[c]\nheaders = []\n", minimal())).contains("unsupported table `[c]`"));
        assert!(error(&format!("{}unknown = 1\n", minimal())).contains("unsupported [package] key `unknown`"));
        assert!(error(&format!(
            "{}\n[dependencies]\nremote = {{ git = \"https://example.test/x\" }}\n",
            minimal()
        ))
        .contains("git dependencies are not supported"));
        assert!(error(&format!("{}\n[dependencies]\nversioned = \"1.0\"\n", minimal()))
            .contains("unsupported dependency form"));
    }

    #[test]
    fn records_provider_dependencies_without_resolving_them() {
        let parsed = parse_manifest(&format!(
            "{}\n[dependencies]\nglue = {{ provider = \"cargo\", path = \"rust/glue\" }}\nsearch = {{ provider = \"cargo\", package = \"memchr\", version = \"2\", features = [\"std\"], import = [\"memchr\"] }}\nlocal = {{ path = \"../local\" }}\n",
            minimal()
        ))
        .unwrap();
        assert_eq!(parsed.dependencies.len(), 1);
        assert_eq!(parsed.providers.len(), 2);
        assert_eq!(parsed.providers[0].path.as_deref(), Some("rust/glue"));
        assert_eq!(parsed.providers[1].package.as_deref(), Some("memchr"));
        assert_eq!(parsed.providers[1].version.as_deref(), Some("2"));
        assert_eq!(parsed.providers[1].features, vec!["std".to_string()]);
        assert_eq!(parsed.providers[1].import, vec!["memchr".to_string()]);
    }

    #[test]
    fn a_provider_key_is_recognised_in_any_position() {
        let parse =
            |entry: &str| parse_manifest(&format!("{}\n[dependencies]\n{entry}\n", minimal())).unwrap();
        let last = parse("x = { path = \"a\", provider = \"cargo\" }");
        assert!(last.dependencies.is_empty());
        assert_eq!(last.providers[0].path.as_deref(), Some("a"));
        let after_arrays =
            parse("x = { features = [\"std\"], import = [], package = \"m\", version = \"1\", provider = \"cargo\" }");
        assert_eq!(after_arrays.providers[0].package.as_deref(), Some("m"));
        assert_eq!(after_arrays.providers[0].features, vec!["std".to_string()]);
        // The word inside a value is not the key.
        let value = parse("x = { path = \"a, provider = b\" }");
        assert!(value.providers.is_empty());
        assert_eq!(value.dependencies[0].path, "a, provider = b");
        // Nor is a longer key that starts with it.
        let deps = |entry: &str| error(&format!("{}\n[dependencies]\n{entry}\n", minimal()));
        assert!(deps("x = { providers = \"cargo\", path = \"a\" }")
            .contains("unsupported dependency key `providers`"));
        assert!(deps("x = { path = \"a\", providers = \"cargo\" }")
            .contains("unsupported dependency key `providers`"));
    }

    #[test]
    fn reads_past_a_workspace_table_and_a_byte_order_mark() {
        let parsed = parse_manifest(&format!(
            "\u{feff}[workspace]\nmembers = [\n    \"a\", # one\n    \"tools/*\",\n]\nresolver = 2\nshared = {{ edition = \"2027\", strict = true }}\n\n{}\n[dependencies]\nlocal = {{ path = \"../local\" }}\n",
            minimal()
        ))
        .unwrap();
        assert_eq!(parsed.package.name, "sample");
        assert_eq!(parsed.dependencies.len(), 1);
        // A workspace table does not make a package.
        assert!(error("[workspace]\nmembers = [\"a\"]\n").contains("missing required [package] table"));
        assert!(error(&format!("{}[workspace]\n[workspace]\n", minimal()))
            .contains("duplicate [workspace] table"));
        assert!(
            error(&format!("{}[workspace]\nmembers = [\"a\"\n", minimal())).contains("expected `,` or `]`")
        );
        assert!(error(&format!("{}[workspace]\nmembers =\n", minimal())).contains("expected a value"));
        // The mark is ignored only at the start.
        assert!(error(&format!("{}\u{feff}\n", minimal())).contains("expected a bare key"));
    }

    #[test]
    fn rejects_malformed_provider_dependencies() {
        let deps = |entry: &str| error(&format!("{}\n[dependencies]\n{entry}\n", minimal()));
        assert!(deps("x = { provider = \"npm\", path = \"a\" }").contains("unsupported provider `npm`"));
        assert!(deps("x = { provider = \"cargo\" }").contains("needs `path` or `package`"));
        assert!(deps("x = { provider = \"cargo\", path = \"a\", package = \"b\" }").contains("not both"));
        assert!(deps("x = { provider = \"cargo\", package = \"b\" }").contains("needs a `version`"));
        assert!(
            deps("x = { provider = \"cargo\", path = \"a\", version = \"1\" }").contains("`version` applies")
        );
        assert!(deps("x = { provider = \"cargo\", path = \"a\", git = \"b\" }")
            .contains("unsupported dependency key `git`"));
        assert!(deps("x = { provider = \"cargo\", path = \"a\", path = \"b\" }")
            .contains("duplicate dependency key `path`"));
        assert!(error(&format!(
            "{}\n[dependencies]\nx = {{ path = \"a\" }}\nx = {{ provider = \"cargo\", path = \"b\" }}\n",
            minimal()
        ))
        .contains("duplicate dependency `x`"));
    }

    #[test]
    fn rejects_duplicate_tables_keys_and_dependencies() {
        assert!(error(&format!("{}[package]\n", minimal())).contains("duplicate [package] table"));
        assert!(error(&format!("{}name = \"again\"\n", minimal())).contains("duplicate package key `name`"));
        assert!(error(&format!(
            "{}\n[dependencies]\none = {{ path = \"a\" }}\none = {{ path = \"b\" }}\n",
            minimal()
        ))
        .contains("duplicate dependency `one`"));
        assert!(error(&format!("{}\n[dependencies]\none = {{ path = \"a\", path = \"b\" }}\n", minimal()))
            .contains("duplicate dependency key `path`"));
    }

    #[test]
    fn rejects_malformed_and_trailing_input() {
        for (source, expected) in [
            ("[package\n", "expected `]`"),
            ("[package]\nname \"x\"\n", "expected `=`"),
            ("[package]\nname = \"x\" extra\n", "trailing input"),
            ("[package]\nname = \"x\" = 2\n", "trailing input"),
            ("[package]\nname = \"x\n", "newline in basic string"),
            ("[package]\nname = \"x\\q\"\n", "unsupported string escape"),
            ("[package]\nname = \"x\"\nversion = [1]\n", "expected a double-quoted string"),
        ] {
            assert!(error(source).contains(expected), "source {source:?}: {}", error(source));
        }
    }

    #[test]
    fn rejects_missing_required_fields_and_bad_kind_values() {
        assert!(error("").contains("missing required [package] table"));
        assert!(error("[package]\nname = \"x\"\n").contains("missing required `package.version`"));
        assert!(error(&format!("{}kind = \"lib\"\n", minimal())).contains("expected an array"));
        assert!(error(&format!("{}kind = [\"dylib\"]\n", minimal())).contains("unsupported package kind"));
        assert!(error(&format!("{}kind = []\n", minimal())).contains("must contain at least one"));
        assert!(
            error(&format!("{}kind = [\"bin\", \"bin\"]\n", minimal())).contains("duplicate package kind")
        );
    }

    #[test]
    fn rejects_invalid_path_tables_and_reports_source_location() {
        for (table, expected) in [
            ("dep = { }", "expected a bare key"),
            ("dep = { path = \"\" }", "path` must not be empty"),
            ("dep = { path = \"x\", other = 1 }", "unsupported dependency key"),
            ("dep = { path = \"x\"", "expected `}`"),
        ] {
            let source = format!("{}\n[dependencies]\n{table}\n", minimal());
            assert!(error(&source).contains(expected), "{}", error(&source));
        }
        let source = "[package]\nname = 7\n";
        let parsed_error = parse_manifest(source).unwrap_err();
        assert_eq!((parsed_error.line, parsed_error.column), (2, 8));
        assert!(parsed_error.message.contains("double-quoted string"));
    }
}
