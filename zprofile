# Homebrew (Apple Silicon)
eval "$(/opt/homebrew/bin/brew shellenv)"

# User-local binaries (claude, etc.)
export PATH="$HOME/.local/bin:$PATH"

# For the PolyMic release automation (ASC_* env vars live in ~/.secrets)
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"

export MULTIMIC_MACBOOK_SSH="arturseimanis@the-precious"   # e.g. macbook-pro
export GIFMAKER_REMOTE_SSH="arturseimanis@the-precious"
export RUN_HOST="arturseimanis@the-precious"

# Load secrets
if [[ -f ~/.secrets ]]; then                                                                                          
  source ~/.secrets                                                                                                   
else                                                                                                                  
  print -P "%F{red}⚠️   ~/.secrets missing%f" >&2
fi                                                                                                                 

# polymic-android toolchain (scripts/setup-mini.sh)
export ANDROID_HOME="/Users/arturs/Library/Android/sdk"
export JAVA_HOME="/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
