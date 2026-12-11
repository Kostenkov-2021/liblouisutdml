#!/bin/sh
# Exercise the language-neutral inputTransform hook. LGPL-3.0-or-later.
set -eu
fixtures=$(CDPATH= cd -- "$(dirname -- "$0")/input_transform" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/lbu-transform.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
cp "$fixtures"/* "$tmp/"
cd "$tmp"
printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?><doc><p>a</p></doc>' > input.xml
printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?><doc><p>b</p></doc>' > reference.xml
file2brl -f liblouisutdml.ini input.xml baseline.txt
file2brl -f liblouisutdml.ini reference.xml reference.txt
printf '%s\n' 'inputTransform transform.xsl' > transform.cfg
cat > transform.xsl <<'XSL'
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
 <xsl:template match="/"><doc><p>b</p></doc></xsl:template>
</xsl:stylesheet>
XSL
file2brl -f transform.cfg input.xml actual.txt
cmp actual.txt reference.txt
if cmp -s actual.txt baseline.txt; then
    echo 'The transformation had no effect' >&2
    exit 1
fi

# Compilation errors and failed/empty transformations must be reported, not
# silently replaced by the original input or allowed to crash the process.
for body in malformed empty text multiple terminate read import; do
    case "$body" in
        malformed) template='<xsl:value-of select="["/>' ;;
        empty) template='' ;;
        text) template='<xsl:text>no document element</xsl:text>' ;;
        multiple) template='<doc/><doc/>' ;;
        terminate) template='<xsl:message terminate="yes">stop</xsl:message>' ;;
        read) template='<xsl:copy-of select="document(&quot;reference.xml&quot;)"/>' ;;
        import) template='' ;;
    esac
    printf '%s\n' '<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">' > transform.xsl
    if test "$body" = import; then
        printf '%s\n' '<xsl:import href="missing.xsl"/>' >> transform.xsl
    fi
    printf '%s\n' "<xsl:template match=\"/\">$template</xsl:template></xsl:stylesheet>" >> transform.xsl
    status=0
    file2brl -f transform.cfg input.xml rejected.txt > error.log 2>&1 || status=$?
    test "$status" -eq 1 || {
        echo "Expected a clean failure for $body, got $status" >&2
        cat error.log >&2
        exit 1
    }
done

# The option is local to the configuration; ordinary input remains unchanged.
file2brl -f liblouisutdml.ini input.xml after.txt
cmp after.txt baseline.txt
