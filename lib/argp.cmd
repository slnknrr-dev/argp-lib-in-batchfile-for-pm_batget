@rem argp(file, args...): N in env:ERRORLEVEL
@rem   explainArgumentParse(batchFile, arguments)
@rem exit hook: .argp.onexit, a command run before a parse error ends the program
@rem public: .argp.begin .argp.cap.pre .argp.cap.post .argp.step .argp.pop .argp.look .argp.need.err .argp.fail.out .argp.clean .argp.tmp.new
@rem local: .argp.parse .argp.next .argp.stop .argp.take .argp.peek .argp.need .argp.fail .std.err.out
@for %%L in (:.argp.begin :.argp.cap.pre :.argp.cap.post :.argp.step :.argp.pop :.argp.look :.argp.need.err :.argp.fail.out :.argp.clean :.argp.tmp.new) do @if "%~1" == "%%L" (@shift /1&@goto %%L)
@goto argp

@rem argp(file, args...): N in env:ERRORLEVEL
@rem   explainArgumentParse(batchFile, arguments)
:argp
@set ".argp.cli=1"&@set ".argp.src=%~f1"&@set ".argp.name=%~n0"
  @if "%~1" == "" (@echo usage: %~n0 file [args...]&@set "ERRORLEVEL=2"&@goto .std.err.out)
  @if NOT exist "%~f1" (@echo [%~n0] file not found: %~1&@set "ERRORLEVEL=2"&@goto .std.err.out)
@shift /1
@goto .argp.parse.init

@rem argp.begin(): void in env:argc .argp.tmp .argp.decl .argp.err
@rem   resetStateMakeTemporaryFileAndReadDeclarations(fileIn.argp.src)
:.argp.begin
@set ".argp.i=0"
@for /f "delims==" %%V in ('@set argv[ 2^>NUL') do @set "%%V="
@for /f "delims==" %%V in ('@set argk[ 2^>NUL') do @set "%%V="
@for /f "delims==" %%V in ('@set .argp.r 2^>NUL') do @set "%%V="
@set "argc=0"&@set ".argp.rn=0"&@set ".argp.ri=0"
@set ".argp.dash="&@set ".argp.err="&@set ".argp.bnd="&@set ".argp.halt="
  @if NOT defined .argp.ns (@set ".argp.ns=arg")
@set ".argp.ci="
  @if defined .argp.win (@set ".argp.ci=/i")
@call :.argp.tmp.new
@call :.argp.echo.probe
@set ".argp.decl="
@for /f "delims=" %%L in ('@type "%.argp.src%" ^| "%WinDir%\System32\find.exe" ":%.argp.ns%[" ^| "%WinDir%\System32\find.exe" /v "@"') do @set ".argp.l=%%L"&@call :.argp.decl.add
@goto :eof

@rem argp.step(): void in env:.argp.hit .argp.done .argp.err argc argv[] argk[]
@rem   advanceToNextHandlerStoringPositionals()
:.argp.step
@set ".argp.hit="&@set ".argp.done="
  @if defined .argp.bnd (@goto .argp.bundle)
  :.argp.loop
@call :.argp.pop.raw
  @if defined .argp.end (@set ".argp.done=1"&@goto :eof)
@set /a ".argp.i+=1"
  @if defined .argp.dash (@goto .argp.positional)
  @if NOT "%.argp.k%" == "p" (@goto .argp.positional)
  @if "%.argp.w%" == "--" (@set ".argp.dash=1"&@set ".argp.hit=(end of options)"&@if defined .argp.cli (@goto .argp.cli.row) else @goto .argp.loop)
@set ".argp.o=%.argp.w%"&@set ".argp.ow=%.argp.w%"&@set ".argp.bnd="&@set ".argp.wv="
  :.argp.match
@set ".argp.c=%.argp.o:?={w}%"&@set ".argp.hit="
  @if defined .argp.win (@if "%.argp.c:~0,1%" == "-" (@set ".argp.c=/%.argp.c:~1%"))
@for %%P in (%.argp.decl%) do @for /f "tokens=1* delims=#" %%A in ("%%~P") do @if %.argp.ci% "%%A" == "%.argp.c%" @if NOT defined .argp.hit @set ".argp.hit=%%B"
  @if defined .argp.hit (@set ".argp.hit=%.argp.hit:{w}=?%")
  @if defined .argp.hit (@if defined .argp.cli (@goto .argp.cli.row) else @goto :eof)
  @if defined .argp.win (@goto .argp.wopt)
  @if NOT "%.argp.o:~0,1%" == "-" (@goto .argp.positional)
  @if "%.argp.o%" == "-" (@goto .argp.positional)
  @if "%.argp.o:~0,2%" == "--" (@set ".argp.err=unrecognized option '%.argp.o%'"&@goto .argp.bad)
  @if NOT "%.argp.o:~2%" == "" (@set ".argp.bnd=%.argp.o:~2%"&@set ".argp.o=%.argp.o:~0,2%"&@goto .argp.match)
@set ".argp.err=invalid option -- '%.argp.o:~1%'"
  :.argp.bad
@set ".argp.hit=(%.argp.err%)"
  @if defined .argp.cli (@goto .argp.cli.row)
@goto :eof
  :.argp.wopt
@set ".argp.t="
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @if "%.argp.o:~0,1%%.argp.o:~1,1%" == "-%%C" @set ".argp.t=1"
  @if defined .argp.t (@goto .argp.positional)
  @if "%.argp.c%" == "/{w}" (@goto .argp.whelp)
  @if "%.argp.c%" == "/" (@goto .argp.positional)
  @if NOT "%.argp.c:~0,1%" == "/" (@goto .argp.positional)
  @if defined .argp.wv (@goto .argp.wbad)
@set ".argp.t=%.argp.o::=%"
  @if "%.argp.t%" == "%.argp.o%" (@goto .argp.wbad)
@for /f "tokens=1* delims=:" %%A in ("%.argp.o%") do @set ".argp.o=%%A"&@set ".argp.bnd=%%B"
@set ".argp.wv=1"&@goto .argp.match
  :.argp.wbad
@set ".argp.bnd="&@set ".argp.err=Invalid argument or option - '%.argp.ow%'."&@goto .argp.bad
  :.argp.whelp
@set ".argp.hit=%.argp.ns%.help"
  @if defined .argp.cli (@goto .argp.cli.row)
@goto :eof
  :.argp.bundle
  @if defined .argp.win (@goto .argp.wbad)
@set ".argp.o=-%.argp.bnd:~0,1%"&@set ".argp.bnd=%.argp.bnd:~1%"
@goto .argp.match
  :.argp.positional
@set /a "argc+=1"
@set argv[%argc%]=%.argp.e%
@set "argk[%argc%]=%.argp.k%"&@set ".argp.hit=argv[%argc%]"
  @if defined .argp.cli (@goto .argp.cli.row)
@goto .argp.again
  :.argp.cli.row
@echo(%.argp.i% %.argp.k% %.argp.e% -^> %.argp.hit%
@set ".argp.err="
  :.argp.again
@set ".argp.hit="
  @if defined .argp.bnd (@goto .argp.bundle)
@goto .argp.loop

@rem argp.pop(): void in env:.argp.k .argp.w .argp.e .argp.v .argp.end
@rem   takeNextWordAsValue()
:.argp.pop
  @if defined .argp.bnd (@set ".argp.w=%.argp.bnd%"&@set ".argp.bnd="&@set ".argp.k=p"&@set ".argp.end="&@goto .argp.cap.esc)
  :.argp.pop.raw
@set /a ".argp.ri+=1"
  @if %.argp.ri% GTR %.argp.rn% (@set ".argp.ri=%.argp.rn%"&@set ".argp.end=1"&@set ".argp.w="&@set ".argp.k="&@set ".argp.e="&@set ".argp.v="&@goto :eof)
@set ".argp.end="&@set ".argp.w="
@call set ".argp.k=%%.argp.rk[%.argp.ri%]%%"
  @if defined .argp.rw[%.argp.ri%] (@call set ".argp.w=%%.argp.rw[%.argp.ri%]%%")
@goto .argp.cap.esc

@rem argp.look(): void in env:.argp.k .argp.w .argp.e .argp.v .argp.end
@rem   readNextWordWithoutTakingIt()
:.argp.look
  @if defined .argp.bnd (@set ".argp.w=%.argp.bnd%"&@set ".argp.k=p"&@set ".argp.end="&@goto .argp.cap.esc)
@set /a ".argp.t=%.argp.ri%+1"
  @if %.argp.t% GTR %.argp.rn% (@set ".argp.end=1"&@set ".argp.w="&@set ".argp.k="&@set ".argp.e="&@set ".argp.v="&@goto :eof)
@set ".argp.end="&@set ".argp.w="
@call set ".argp.k=%%.argp.rk[%.argp.t%]%%"
  @if defined .argp.rw[%.argp.t%] (@call set ".argp.w=%%.argp.rw[%.argp.t%]%%")
@goto .argp.cap.esc

@rem argp.needErr(): void in env:.argp.err
@rem   describeMissingValue(optionIn.argp.o)
:.argp.need.err
  @if defined .argp.win (@set ".argp.err=Invalid syntax. Value expected for '%.argp.o%'."&@goto :eof)
  @if "%.argp.o:~0,2%" == "--" (@set ".argp.err=option '%.argp.o%' requires an argument") else (@set ".argp.err=option requires an argument -- '%.argp.o:~1%'")
@goto :eof

@rem argp.failOut(): void in env:ERRORLEVEL
@rem   printErrorAndFreezeExitCode(errorIn.argp.err)
:.argp.fail.out
  @if defined .argp.onexit @call %%.argp.onexit%% >NUL 2>NUL
  @if defined .argp.win (@goto .argp.wfail)
@for /f "delims=" %%E in ("%.argp.err%") do @echo(%.argp.name%: %%E>&2
@echo(Try '%.argp.name% --help' for more information.>&2
  @if NOT defined .argp.code (@set ".argp.code=2")
@set "ERRORLEVEL=%.argp.code%"&@call :.argp.clean all&@goto :eof
  :.argp.wfail
  @if NOT defined .argp.prog (@set ".argp.prog=%.argp.name%")
@for /f "delims=" %%E in ("%.argp.err%") do @echo(ERROR: %%E>&2
@echo(Type "%.argp.prog% /?" for usage.>&2
  @if NOT defined .argp.code (@set ".argp.code=1")
@set "ERRORLEVEL=%.argp.code%"&@call :.argp.clean all&@goto :eof

@rem argp.capPre(): void
@rem   prepareRemCapture()
:.argp.cap.pre
@set ".argp.pr=%PROMPT%"&@set "PROMPT=#"
@goto :eof

@rem argp.capPost(): void in env:.argp.rn .argp.rw[] .argp.rk[] .argp.end
@rem   analyzeAndStoreCapturedArgument()
:.argp.cap.post
  @if defined .argp.eoff (@echo off)
@set "PROMPT=%.argp.pr%"&@set ".argp.pr="&@set ".argp.r="
@for /f "usebackq delims=" %%L in ("%.argp.tmp%") do @set ".argp.r=%%L"
@set ".argp.r=%.argp.r:"={q}%"
@set ".argp.r=%.argp.r:~7,-3%"
@set ".argp.end="&@set ".argp.w="&@set ".argp.k="
  @if NOT defined .argp.r (@set ".argp.end=1"&@goto :eof)
@set ".argp.t=%.argp.r:{q}=%"
  @if "%.argp.t%" == "%.argp.r%" (@set ".argp.k=p"&@set ".argp.w=%.argp.r%"&@goto .argp.cap.store)
@set ".argp.k=j"
  @if NOT "%.argp.r:~0,3%" == "{q}" (@goto .argp.cap.junk)
  @if NOT "%.argp.r:~-3%" == "{q}" (@goto .argp.cap.junk)
  @if "%.argp.r:~5,1%" == "" (@goto .argp.cap.junk)
@set ".argp.w=%.argp.r:~3,-3%"
  @if NOT defined .argp.w (@set ".argp.k=q"&@goto .argp.cap.store)
@set ".argp.t=%.argp.w:{q}{q}=%"
  @if NOT defined .argp.t (@set ".argp.k=e"&@set ".argp.w=%.argp.w:{q}{q}={q}%"&@goto .argp.cap.store)
  @if NOT "%.argp.t:{q}=%" == "%.argp.t%" (@goto .argp.cap.junk)
  @if "%.argp.t%" == "%.argp.w%" (@set ".argp.k=q") else (@set ".argp.k=e"&@set ".argp.w=%.argp.w:{q}{q}={q}%")
@goto .argp.cap.store
  :.argp.cap.junk
@set ".argp.w=%.argp.r:{q}{q}={e}%"
@set ".argp.w=%.argp.w:{q}=%"
  @if defined .argp.w (@set ".argp.w=%.argp.w:{e}={q}%")
  :.argp.cap.store
@set /a ".argp.rn+=1"
@set ".argp.rk[%.argp.rn%]=%.argp.k%"
@set ".argp.rw[%.argp.rn%]=%.argp.w%"
@goto :eof

@rem argp.capEsc(): void in env:.argp.e .argp.v
@rem   escapeWordForOneExpansion(wordIn.argp.w)
:.argp.cap.esc
@set ".argp.e="&@set ".argp.v="
  @if NOT defined .argp.w (@goto :eof)
@set ".argp.t=%.argp.w:^=^^^^%"
@set ".argp.t=%.argp.t:&=^^^&%"
@set ".argp.t=%.argp.t:|=^^^|%"
@set ".argp.t=%.argp.t:<=^^^<%"
@set ".argp.t=%.argp.t:>=^^^>%"
@set .argp.e=%.argp.t:{q}=^^^"%
@set .argp.v=%.argp.e%
@set ".argp.t="
@goto :eof

@rem argp.declAdd(): void in env:.argp.decl .argp.err
@rem   registerOptionDeclaration(lineIn.argp.l)
:.argp.decl.add
@set ".argp.l=%.argp.l:"={q}%"
@for /f "tokens=1" %%T in ("%.argp.l%") do @set ".argp.n=%%T"
@call set ".argp.t=%%.argp.n:*:%.argp.ns%[=%%"
  @if NOT ":%.argp.ns%[%.argp.t%" == "%.argp.n%" (@goto :eof)
@set ".argp.n=%.argp.n:~1%"
@set ".argp.n=%.argp.n:?={w}%"
  @if NOT "%.argp.n:/{w}=%" == "%.argp.n%" (@set ".argp.err=label :%.argp.n:{w}=?% contains /? which goto cannot reach"&@goto :eof)
@set ".argp.t=%.argp.t:~0,-1%"
@set ".argp.t=%.argp.t:?={w}%"
@for %%A in (%.argp.t:][= %) do @call :.argp.decl.pair %%A
@goto :eof
  :.argp.decl.pair
@set ".argp.decl=%.argp.decl% "%~1#%.argp.n%""
@goto :eof

@rem argp.echoProbe(): void in env:.argp.eoff
@rem   switchEchoOnRememberingState()
:.argp.echo.probe
@set ".argp.eoff="&@set ".argp.e0="&@set ".argp.e1="
@>"%.argp.tmp%" echo
@for /f "usebackq delims=" %%S in ("%.argp.tmp%") do @set ".argp.e0=%%S"
@echo on
@>"%.argp.tmp%" echo
@for /f "usebackq delims=" %%S in ("%.argp.tmp%") do @set ".argp.e1=%%S"
  @if NOT "%.argp.e0%" == "%.argp.e1%" (@echo off&@set ".argp.eoff=1")
@set ".argp.e0="&@set ".argp.e1="
@goto :eof

@rem argp.tmpNew(): S in env:.argp.tmp
@rem   makeTemporaryFileName()
:.argp.tmp.new
@set ".argp.tmp=%date%%time%"
@set ".argp.tmp=%.argp.tmp::=%"
@set ".argp.tmp=%.argp.tmp:/=%"
@set ".argp.tmp=%.argp.tmp:\=%"
@set ".argp.tmp=%.argp.tmp:-=%"
@set ".argp.tmp=%.argp.tmp:,=%"
@set ".argp.tmp=%.argp.tmp:.=%"
@set ".argp.tmp=%.argp.tmp:_=%"
@set ".argp.tmp=%.argp.tmp: =%"
@set ".argp.tmp=%TEMP%\argp.%.argp.tmp%%random%.tmp"
  @if exist "%.argp.tmp%" (@goto .argp.tmp.new)
@goto :eof

@rem argp.clean([all]): void
@rem   removeParserStateAndTemporaryFile(alsoResults)
:.argp.clean
  @if defined .argp.tmp (@del "%.argp.tmp%" >NUL 2>NUL)
  @if "%~1" == "all" (@for %%P in (argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V=")
  @if "%~1" == "all" (@set "argc=")
@for /f "delims==" %%V in ('@set .argp. 2^>NUL') do @set "%%V="
@goto :eof

@rem argp.parse(args...): goto main
@rem   parseCommandLineArgumentsInCallerFrame(commandLine)
:.argp.parse
@set ".argp.src=%~f0"&@set ".argp.name=%~n0"&@set ".argp.cli="
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".argp.src=%~f0%%E")
  :.argp.parse.init
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.begin
  @if defined .argp.err (@goto .argp.parse.fail)
  :.argp.parse.cap
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.pre
@(
  @echo on
  @for %%# in (%%#) do rem # %1 #
) >"%.argp.tmp%"
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.post
  @if defined .argp.end (@goto .argp.parse.run)
@shift /1
@goto .argp.parse.cap
  :.argp.parse.run
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.step
  @if defined .argp.err (@goto .argp.parse.fail)
  @if defined .argp.done (@goto .argp.parse.done)
@call :%.argp.hit%
  @if defined .argp.halt (@set ".argp.halt="&@goto .std.err.out)
@goto .argp.parse.run
  :.argp.parse.done
  @if defined .argp.cli (@echo(argc=%argc%&@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean&@set "ERRORLEVEL=0"&@goto .std.err.out)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean
@goto main
  :.argp.parse.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@goto .std.err.out

@rem argp.next(): void
@rem   returnFromHandlerToParser()
:.argp.next
@goto :eof

@rem argp.stop(): void in env:.argp.halt
@rem   endProgramFromHandler()
:.argp.stop
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean all
@set ".argp.halt=1"&@goto :eof

@rem argp.take(): goto .argp.ret
@rem   takeValueForHandler()
:.argp.take
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.pop
@goto %.argp.ret%

@rem argp.peek(): goto .argp.ret
@rem   lookAtNextWordForHandler()
:.argp.peek
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.look
@goto %.argp.ret%

@rem argp.need(): void in env:.argp.halt ERRORLEVEL
@rem   failForMissingValue()
:.argp.need
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.need.err
  :.argp.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@set ".argp.halt=1"&@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
