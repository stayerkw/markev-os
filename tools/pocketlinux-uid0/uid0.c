/* Make the program believe it runs as root (uid/gid 0).
   PocketLinux v1.0.717 maps every file to uid 0 while the session runs as 1000,
   so Claude Code's temp-dir owner check fails. This only affects programs
   started with LD_PRELOAD pointing here. */
unsigned int getuid(void){return 0;}
unsigned int geteuid(void){return 0;}
unsigned int getgid(void){return 0;}
unsigned int getegid(void){return 0;}
