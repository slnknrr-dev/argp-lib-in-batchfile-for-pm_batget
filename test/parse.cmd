@echo off
rem argp as a command shows how a file with :arg[...] labels parses its arguments.
setlocal
set "A=%LIB%\argp\argp.cmd"
echo --- options, bundle, positional, quoted
call "%A%" fx.cmd -ab x "c d"
echo --- end of options
call "%A%" fx.cmd -a -- -b --all
echo --- long, unknown, invalid
call "%A%" fx.cmd --all --nope -z
echo --- special characters stay as they are
call "%A%" fx.cmd "a&b" "say ""hi""" "100%%" "x|y" "<in>"
echo --- empty argument
call "%A%" fx.cmd "" -a
echo --- no file
call "%A%" 2>&1
echo exit %errorlevel%
