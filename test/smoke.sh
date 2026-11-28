#!/usr/bin/env bash
# Tools the pre-commit hooks need, and an offline native-extension build.
set -euxo pipefail
ruby --version
gem --version
uv --version
uvx --version
work=$(mktemp -d)
cd "$work"
cat > smoke.c <<'C'
#include <ruby.h>
static VALUE smoke_ok(VALUE self) { return Qtrue; }
void Init_smoke(void) { rb_define_global_function("smoke_ok", smoke_ok, 0); }
C
echo "require 'mkmf'; create_makefile('smoke')" > extconf.rb
ruby extconf.rb
make
ruby -I. -e 'require "smoke"; exit(smoke_ok ? 0 : 1)'
