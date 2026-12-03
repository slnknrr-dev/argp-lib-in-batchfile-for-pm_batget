@rem fx: declarations that the argp tests parse against; never run.
:fx
@goto .argp.parse
:arg[-a][--all]
@goto .argp.next
:arg[-b]
@goto .argp.next
:arg[-o][--out]
@goto .argp.take
:arg[-h][--help]
@goto .argp.stop
