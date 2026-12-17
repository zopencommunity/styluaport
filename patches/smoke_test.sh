#!/bin/bash
# stylua smoke test - run with: smoke_test.sh <path-to-stylua-binary>
STYLUA="$1"
[ -x "$STYLUA" ] || { echo "SMOKE_TOTAL=1 FAIL (binary missing)"; exit 1; }
TMP=$(mktemp -d)
cat > "$TMP/in.lua" <<'LUAEOF'
local x   =    {  a=1,   b = 2 }
function foo( a,b ) return a+b end
LUAEOF
cat > "$TMP/expected.lua" <<'LUAEOF'
local x = { a = 1, b = 2 }
function foo(a, b)
    return a + b
end
LUAEOF
LIBPATH="${ZOSLIB_HOME}/lib:${LIBPATH}" "$STYLUA" --indent-type Spaces "$TMP/in.lua" > /dev/null 2>&1 || {
  echo "SMOKE_TOTAL=1 FAIL (stylua exited non-zero)"; rm -rf "$TMP"; exit 1
}
chtag -r "$TMP/in.lua" "$TMP/expected.lua" 2>/dev/null
if cmp -s "$TMP/in.lua" "$TMP/expected.lua"; then
  echo "SMOKE_TOTAL=1 ok"
  rm -rf "$TMP"
  exit 0
else
  echo "SMOKE_TOTAL=1 FAIL (format mismatch)"
  cat "$TMP/in.lua"
  rm -rf "$TMP"
  exit 1
fi
